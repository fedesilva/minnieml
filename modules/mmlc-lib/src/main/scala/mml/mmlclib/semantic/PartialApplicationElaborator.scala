package mml.mmlclib.semantic

import cats.data.State
import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{
  ApplicationQueries,
  IntrinsicBody,
  NativeTypeQueries,
  TypeMemoryQueries,
  TypeQueries
}
import mml.mmlclib.compiler.CompilerState

import BindingIds.Allocation

/** Evaluates supplied arguments before creating a partial application's lambda. Local bindings keep
  * temporary arrays and records alive through uses of their borrowed elements and fields.
  */
object PartialApplicationElaborator:

  /** Lower typed partial applications and bare executable function values, stabilizing captures. */
  def rewriteModule(state: CompilerState): CompilerState =
    stabilizeCaptures(state)

  private case class PayloadBinding(local: LocalBindings.Local, value: Expr)

  private case class PreparedValue[+T <: Term](value: T, bindings: List[PayloadBinding] = Nil):

    def expression: Expr = value match
      case expr: Expr => expr
      case _ => Expr(value.source, List(value), typeSpec = value.typeSpec)

    def materialize: Term = bindings.foldRight[Term](value) { (binding, result) =>
      val body = Expr(result.source, List(result), typeSpec = result.typeSpec)
      LocalBindings.bind(binding.local.param, binding.value, body, result.source)
    }

  /** Generated PAPs can themselves be partially applied. Refresh their value flow and captures
    * until each enclosing PAP knows whether invoking its captured callee transfers ownership.
    */
  @scala.annotation.tailrec
  private def stabilizeCaptures(state: CompilerState): CompilerState =
    val values = CallableValues.fromModule(state.module)
    val allocation = state.module.members.traverse {
      case binding: Bnd =>
        val owner = BindingOwner.binding(state.module.name, binding.name)
        rewriteExpr(binding.value, owner, state.module.resolvables, values)
          .map(value => binding.copy(value = value): Member)
      case other => other.pure[Allocation]
    }
    val (supply, members) = allocation.run(state.bindingIds.include(state.module)).value
    val captured = CaptureAnalyzer.rewriteModule(
      state.copy(bindingIds = supply).withModule(state.module.copy(members = members))
    )
    val next = ResolvablesIndexer.rewriteModule(captured)
    if next.module.members == state.module.members then next
    else stabilizeCaptures(next)

  private def rewriteExpr(
    expr:   Expr,
    owner:  BindingOwner,
    index:  ResolvablesIndex,
    values: CallableValues
  ): Allocation[Expr] =
    expr.terms
      .traverse(rewriteTerm(_, owner, index, values))
      .map(terms => expr.copy(terms = terms.map(_.materialize)))

  private def prepareExpr(
    expr:   Expr,
    owner:  BindingOwner,
    index:  ResolvablesIndex,
    values: CallableValues
  ): Allocation[PreparedValue[Term]] =
    expr.terms match
      case List(term) => rewriteTerm(term, owner, index, values)
      case _ => rewriteExpr(expr, owner, index, values).map(PreparedValue(_))

  private def rewriteLambdaBody(
    lambda: Lambda,
    owner:  BindingOwner,
    index:  ResolvablesIndex,
    values: CallableValues
  ): Allocation[Lambda] =

    for
      nested <- BindingIds.within(lambda.params, owner)
      body <- rewriteExpr(lambda.body, nested, index, values)
    yield lambda.copy(body = body)

  private def rewriteTerm(
    term:   Term,
    owner:  BindingOwner,
    index:  ResolvablesIndex,
    values: CallableValues
  ): Allocation[PreparedValue[Term]] = term match
    case app: App =>
      val stages = values.stages(app)
      val staged = for
        first <- stages.headOption.filter(_.complete)
        resultType <- first.resultType
        if stages.lastOption.exists(_.isPartial) && values.recovery.isAvailable(app)
      yield rewriteStagedApplication(app, first, stages.drop(1), resultType, owner, index, values)

      staged.getOrElse(rewriteApplication(app, owner, index, values))
    case lambda: Lambda =>
      val ownedCaptureIds = lambda.captures
        .map(_.ref)
        .filter { ref =>
          values.recovery.isAvailable(ref) &&
          ref.typeSpec.exists(TypeMemoryQueries.requiresDestruction(_, index))
        }
        .flatMap(_.resolvedId)
        .toSet
      val bodyTransfers = CaptureTransfers.consumedByBody(lambda, values).intersect(ownedCaptureIds)
      val meta = lambda.meta.orElse(Option.when(bodyTransfers.nonEmpty)(LambdaMeta())).map { meta =>
        val sourceBorrows =
          if lambda.isMove then Set.empty[String]
          else ownedCaptureIds -- meta.transferredCaptures
        val transferredCallees = lambda.captures
          .map(_.ref)
          .filter { ref =>
            ref.resolvedId.exists(meta.borrowedCaptures.contains) && values.consumesOnCall(ref) &&
            !values.isFieldBorrow(ref)
          }
          .flatMap(_.resolvedId)
          .toSet
        meta.copy(
          transferredCaptures = meta.transferredCaptures.intersect(ownedCaptureIds) ++
            transferredCallees ++ bodyTransfers,
          borrowedCaptures = (meta.borrowedCaptures.intersect(ownedCaptureIds) ++ sourceBorrows) --
            transferredCallees
        )
      }
      rewriteLambdaBody(lambda, owner, index, values)
        .map { rewritten =>
          PreparedValue(
            rewritten.copy(
              meta = meta,
              isMove = lambda.isMove || meta.exists(m =>
                m.isPartialApplication && (m.transferredCaptures.nonEmpty || m.borrowedCaptures.isEmpty)
              )
            )
          )
        }
    case invalid: InvalidExpression =>
      rewriteFailedExpr(invalid.originalExpr, owner, index, values)
        .map(original => PreparedValue(invalid.copy(originalExpr = original)))
    case expr:  Expr => prepareExpr(expr, owner, index, values)
    case group: TermGroup =>
      prepareExpr(group.inner, owner, index, values).map { inner =>
        inner.copy(value = group.copy(inner = inner.expression))
      }
    case cond: Cond =>
      for
        predicate <- rewriteExpr(cond.cond, owner, index, values)
        yes <- rewriteExpr(cond.ifTrue, owner, index, values)
        no <- rewriteExpr(cond.ifFalse, owner, index, values)
      yield PreparedValue(cond.copy(cond = predicate, ifTrue = yes, ifFalse = no))
    case tuple: Tuple =>
      tuple.elements
        .traverse(rewriteExpr(_, owner, index, values))
        .map(elements => PreparedValue(tuple.copy(elements = elements)))
    case ref: Ref => rewriteFunctionValue(ref, owner, index, values)
    case other => PreparedValue(other).pure[Allocation]

  /** Preserved operands are elaborated independently; the failed result supplies no PAP value. */
  private def rewriteFailedExpr(
    expr:   Expr,
    owner:  BindingOwner,
    index:  ResolvablesIndex,
    values: CallableValues
  ): Allocation[Expr] = expr.terms match
    case List(term) =>
      rewriteFailedResult(term, owner, index, values)
        .map(result => expr.copy(terms = List(result.materialize)))
    case _ => rewriteExpr(expr, owner, index, values)

  private def rewriteFailedResult(
    term:   Term,
    owner:  BindingOwner,
    index:  ResolvablesIndex,
    values: CallableValues
  ): Allocation[PreparedValue[Term]] = term match
    case app:    App => rewriteApplication(app, owner, index, values, allowPartialResult = false)
    case ref:    Ref => rewriteRef(ref, owner, index, values).map[PreparedValue[Term]](identity)
    case lambda: Lambda =>
      rewriteLambdaBody(lambda, owner, index, values).map(PreparedValue(_))
    case expr:  Expr => rewriteFailedExpr(expr, owner, index, values).map(PreparedValue(_))
    case group: TermGroup =>
      rewriteFailedExpr(group.inner, owner, index, values)
        .map(inner => PreparedValue(group.copy(inner = inner)))
    case other => rewriteTerm(other, owner, index, values)

  /** Binds one completed stage's returned callee, recursively elaborating the remaining stages. */
  private def rewriteStagedApplication(
    app:        App,
    first:      CallStages.Stage,
    rest:       List[CallStages.Stage],
    resultType: Type,
    owner:      BindingOwner,
    index:      ResolvablesIndex,
    values:     CallableValues
  ): Allocation[PreparedValue[Term]] =
    val laterApplications = rest.flatMap(_.applications)
    for
      initial <- rewriteApplication(first.result, owner, index, values, forceArguments = true)
      local <- fresh(owner, resultType, source = first.result.source)
      // Callable flow retains the original call's origin across argument materialization.
      callableOrigin = Expr(first.result.source, List(first.result), typeSpec = resultType.some)
      localValues    = values.withBindings(List(local.param -> callableOrigin))
      continuation = laterApplications.foldLeft[Callee](
        local.ref
      ) { case (callee, application) =>
        application.copy(fn = callee)
      }
      rewritten <- rewriteTerm(continuation, owner, localValues.index, localValues)
    yield
      val value = rewritten.value match
        case lambda: Lambda if lambda.meta.exists(_.isPartialApplication) =>
          // The temporary callee must survive in the PAP. Ownership analysis decides whether
          // retaining its binding transfers an environment or preserves a borrow.
          val transferredCallee =
            if localValues.consumesOnCall(local.ref) then local.param.id.toSet
            else Set.empty[String]
          lambda.copy(
            isMove = true,
            meta = lambda.meta.map(meta =>
              meta.copy(
                transferredCaptures = meta.transferredCaptures ++ transferredCallee,
                borrowedCaptures    = meta.borrowedCaptures -- local.param.id,
                retainedCaptures    = meta.retainedCaptures ++ local.param.id
              )
            )
          )
        case other => other
      val body = rewritten.copy(value = value).expression
      PreparedValue(
        LocalBindings.bind(local.param, initial.expression, body, app.source),
        initial.bindings ++ rewritten.bindings
      )

  private def rewriteApplication(
    app:                App,
    owner:              BindingOwner,
    index:              ResolvablesIndex,
    values:             CallableValues,
    forceArguments:     Boolean = false,
    allowPartialResult: Boolean = true
  ): Allocation[PreparedValue[Term]] =
    app.fn match
      case scope: Lambda =>
        for
          function <- rewriteLambdaBody(scope, owner, index, values)
          arg <- prepareExpr(app.arg, owner, index, values)
          prepared <-
            if forceArguments then prepareTypedArgument(arg, owner, index)
            else arg.pure[Allocation]
        yield PreparedValue(
          app.copy(fn = function, arg = prepared.expression),
          prepared.bindings
        )
      case _ =>
        val (callee, args) = ApplicationQueries.application(app)
        val preparedCallee = callee match
          case ref:    Ref => rewriteRef(ref, owner, index, values)
          case lambda: Lambda =>
            rewriteLambdaBody(lambda, owner, index, values).map(PreparedValue(_))
        for
          rewrittenArgs <- args.traverse(prepareExpr(_, owner, index, values))
          function <- preparedCallee
          result <- callee.typeSpec.flatMap(TypeQueries.canonical(_, index)).collect {
            case signature: TypeFn => signature
          } match
            // Fresh qualifier bindings need indexed callable origins before PAP capture analysis.
            case Some(signature)
                if allowPartialResult && values.recovery.isAvailable(
                  app
                ) && function.bindings.isEmpty &&
                  rewrittenArgs.size < signature.paramTypes.length =>
              elaborate(app, function.value, rewrittenArgs, signature, owner, index, values)
            case _ =>
              // A borrowed result must retain a temporary receiver through its consumer.
              val borrowsElement = app.typeSpec.exists(
                !TypeMemoryQueries.copiesByValue(_, index)
              ) &&
                values
                  .invokedLambdas(app)
                  .exists(lambda => IntrinsicBody.operation(lambda).exists(_.readsElement))
              val prepared =
                if forceArguments || borrowsElement || function.bindings.nonEmpty ||
                  rewrittenArgs.exists(_.bindings.nonEmpty)
                then rewrittenArgs.traverse(prepareTypedArgument(_, owner, index))
                else rewrittenArgs.pure[Allocation]
              prepared.map { args =>
                PreparedValue(
                  rebuild(app, function.value, args.map(_.expression)),
                  args.flatMap(_.bindings) ++ function.bindings
                )
              }
        yield result

  private def prepareTypedArgument(
    arg:   PreparedValue[Term],
    owner: BindingOwner,
    index: ResolvablesIndex
  ): Allocation[PreparedValue[Term]] =
    arg.value.typeSpec.fold(arg.pure[Allocation])(prepareArgument(arg, _, owner, index))

  /** A concrete function used as a value is a partial application with no supplied arguments. */
  private def rewriteFunctionValue(
    ref:    Ref,
    owner:  BindingOwner,
    index:  ResolvablesIndex,
    values: CallableValues
  ): Allocation[PreparedValue[Term]] =

    val signature = for
      binding <- ref.resolvedId.flatMap(index.lookup).collect { case binding: Bnd => binding }
      if ref.qualifier.isEmpty && values.recovery.isAvailable(ref)
      if binding.value.terms match
        case (lambda: Lambda) :: Nil => lambda.params.nonEmpty
        case _ => false
      callable <- ref.typeSpec.flatMap(TypeQueries.canonical(_, index)).collect {
        case signature: TypeFn => signature
      }
    yield callable

    signature match
      case Some(callable) => elaborate(ref, ref, Nil, callable, owner, index, values)
      case None => rewriteRef(ref, owner, index, values).map[PreparedValue[Term]](identity)

  /** A field borrow keeps its qualifier binding around the enclosing consumer. */
  private def rewriteRef(
    ref:    Ref,
    owner:  BindingOwner,
    index:  ResolvablesIndex,
    values: CallableValues
  ): Allocation[PreparedValue[Ref]] =
    ref.qualifier.traverse(rewriteTerm(_, owner, index, values)).flatMap {

      case Some(qualifier) =>
        val prepared = qualifier.value.typeSpec
          .filter(TypeMemoryQueries.requiresDestruction(_, index))
          .fold(qualifier.pure[Allocation])(prepareArgument(qualifier, _, owner, index))
        prepared.map { result =>
          PreparedValue(ref.copy(qualifier = result.value.some), result.bindings)
        }

      case None => PreparedValue(ref).pure[Allocation]
    }

  private def appliedType(signature: TypeFn, count: Int): Type =
    signature.residual(count).getOrElse(signature.returnType)

  private def rebuild(app: App, callee: Ref | Lambda, args: List[Expr]): App =
    val originals = ApplicationQueries.applicationNodes(app)._2
    originals.zip(args).foldLeft[Callee](callee) { case (fn, (original, arg)) =>
      original.copy(fn = fn, arg = arg)
    } match
      case result: App => result
      case _ => app

  private def fresh(
    owner:      BindingOwner,
    tpe:        Type,
    consuming:  Boolean      = false,
    source:     SourceOrigin = SourceOrigin.Synth,
    evaluation: Evaluation   = Evaluation.Eager
  ): Allocation[LocalBindings.Local] =
    State
      .get[BindingIdSupply]
      .flatMap: supply =>
        LocalBindings.local(
          owner,
          s"$$pap_${supply.next}",
          typeSpec   = tpe.some,
          consuming  = consuming,
          purpose    = "pap",
          source     = source,
          evaluation = evaluation
        )

  private def prepareArgument(
    arg:          PreparedValue[Term],
    tpe:          Type,
    owner:        BindingOwner,
    index:        ResolvablesIndex,
    forceBinding: Boolean = false
  ): Allocation[PreparedValue[Term]] =
    arg.value match
      case ref: Ref if ref.qualifier.isEmpty => arg.pure[Allocation]
      case _:   LiteralValue if !forceBinding => arg.pure[Allocation]
      case _ =>
        fresh(owner, tpe, source = arg.value.source).map { local =>
          val value: Term =
            if NativeTypeQueries.resolveNativeType(tpe, index).exists {
                case NativePrimitive(_, "void", _, _) => true
                case _ => false
              }
            then LiteralUnit(arg.value.source, tpe.some)
            else local.ref
          PreparedValue(value, arg.bindings :+ PayloadBinding(local, arg.expression))
        }

  /** Builds a forwarding lambda for a partial application and records the IDs of borrowed and
    * transferred captures. Each remaining parameter gets its type and evaluation mode from the
    * signature. Only a known callee parameter can specify consumption. Otherwise the new parameter
    * borrows.
    */
  private def elaborate(
    term:      Term,
    callee:    Ref | Lambda,
    args:      List[PreparedValue[Term]],
    signature: TypeFn,
    owner:     BindingOwner,
    index:     ResolvablesIndex,
    values:    CallableValues
  ): Allocation[PreparedValue[Term]] =
    val params = values.parameters(callee)
    val remaining =
      signature.parameters.toList.zipWithIndex
        .drop(args.size)
        .traverse: (input, position) =>
          fresh(
            owner,
            input.tpe,
            consuming  = params.lift(position).exists(_.consuming),
            evaluation = input.evaluation
          )
    val supplied =
      args.zip(signature.paramTypes.toList).zipWithIndex.traverse { case ((arg, tpe), position) =>
        val consumes =
          params.lift(position).exists(_.consuming) && TypeMemoryQueries.requiresDestruction(
            tpe,
            index
          )
        prepareArgument(arg, tpe, owner, index, forceBinding = consumes)
      }
    for
      remaining <- remaining
      supplied <- supplied
    yield
      val allArgs = supplied.map(_.expression) ++ remaining.map { local =>
        Expr(term.source, List(local.ref), typeSpec = local.param.typeSpec)
      }
      val originals = term match
        case app: App => ApplicationQueries.applicationNodes(app)._2
        case _ => Nil
      val fullApp = allArgs.zipWithIndex.foldLeft[Callee](callee) { case (fn, (arg, position)) =>
        val resultType = appliedType(signature, position + 1).some
        originals.lift(position) match
          case Some(original) => original.copy(fn = fn, arg = arg, typeSpec = resultType)
          case None => App(term.source, fn, arg, typeSpec = resultType)
      }
      val payloads = supplied.zip(signature.paramTypes.toList).zipWithIndex.collect {
        case ((prepared, tpe), position) if TypeMemoryQueries.requiresDestruction(tpe, index) =>
          (prepared.value, params.lift(position).exists(_.consuming))
      }
      val consumesCallee = values.consumesOnCall(callee)
      val borrowsField   = values.isFieldBorrow(callee)
      val transferredCallee = callee match
        case ref: Ref if consumesCallee && !borrowsField => ref.resolvedId.toSet
        case _ => Set.empty[String]
      val transferred =
        payloads.collect { case (ref: Ref, true) => ref.resolvedId }.flatten.toSet ++
          transferredCallee
      val borrowed    = payloads.collect { case (ref: Ref, false) => ref.resolvedId }.flatten.toSet
      val borrowsHeap = borrowed.nonEmpty
      val calleeLambdas = values.lambdas(callee)
      val borrowsCallee = callee match
        case ref: Ref =>
          borrowsField ||
          (!ref.resolvedId.flatMap(index.lookup).exists(_.isInstanceOf[Bnd]) &&
            (calleeLambdas.isEmpty || calleeLambdas.exists(_.captures.nonEmpty)))
        case _: Lambda => true
      val borrowedCallee = callee match
        case ref: Ref if ref.qualifier.isDefined =>
          ref.qualifier.toList.flatMap { qualifier =>
            TermTraversal
              .collect(qualifier) {
                case owner: Ref if owner.qualifier.isEmpty => owner
              }
              .flatMap(_.resolvedId)
          }.toSet
        case ref: Ref if borrowsField || (borrowsCallee && !consumesCallee) => ref.resolvedId.toSet
        case _ => Set.empty[String]
      val lambda = Lambda(
        term.source,
        remaining.map(_.param),
        Expr(term.source, List(fullApp), typeSpec = signature.returnType.some),
        Nil,
        typeSpec = term.typeSpec,
        isMove   = transferred.nonEmpty || (!borrowsHeap && !borrowsCallee),
        meta = LambdaMeta(
          forwardsCall         = true,
          isPartialApplication = args.nonEmpty,
          transferredCaptures  = transferred,
          borrowedCaptures     = borrowed ++ borrowedCallee
        ).some
      )
      PreparedValue(lambda, supplied.flatMap(_.bindings))
