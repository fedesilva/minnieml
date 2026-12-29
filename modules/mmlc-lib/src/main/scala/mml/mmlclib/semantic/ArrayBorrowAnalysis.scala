package mml.mmlclib.semantic

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.*
import mml.mmlclib.semantic.stdlib.ArrayFunctions

/** Checks element borrows and slot transfers in the module lowered by OwnershipAnalyzer. A write to
  * an array ends the borrows of its elements. Structs without cleanup, which ordinary ownership
  * does not track, have an owner here, so that using one after it moved into a slot is an error.
  * The analysis also checks array initializers and calls to functions borrowed from slots.
  */
private[semantic] object ArrayBorrowAnalysis:

  private type Paths = Set[OwnershipPath]

  /** Module and native storage, and arrays that closures own, that the functions of each type can
    * write to.
    */
  private type WritesByType = Map[ConcreteTypeKey, Paths]

  /** The summary of each function body, and of each call that a caller has to complete. */
  private type Summaries = Map[Summarized, Effect]

  private val nativeStorage = OwnershipPath(OwnerNames.native, Nil)

  /** What an evaluation knows about the names around it, and the summaries found so far.
    *
    * @param function
    *   The function that makes the current calls, or None in the initializer of a module value.
    * @param calls
    *   The numbers of the calls that lead from the evaluated function to `function`. Empty except
    *   while a call is completed.
    * @param highest
    *   The highest number of local storage in the condition or call that is being completed.
    * @param globals
    *   The module values that share storage with something else. While these are being computed,
    *   the ones already known.
    * @param writesByType
    *   What the functions of each type can write. While this is being computed, what is already
    *   found.
    */
  private case class Scope(
    owners:       VisibleOwners,
    summaries:    Summaries                = Map.empty,
    function:     Option[CallableIdentity] = None,
    calls:        List[Int]                = Nil,
    highest:      Int                      = 0,
    bindings:     Environment              = Map.empty,
    globals:      Environment              = Map.empty,
    writesByType: WritesByType             = Map.empty
  ):
    /** The scope after writes, which can end the loans of every bound value. */
    def after(writes: Set[Write]): Scope =
      if writes.isEmpty then this
      else copy(bindings = bindings.view.mapValues(_.after(writes, owners)).toMap)

    def use(term: Term, value: BorrowValue): Effect =
      Effect(value.usedAt(term)).checkUse(term, value)

  type DiscoverReturns =
    (Module, CallableValues) => Map[CallableIdentity, ReturnContract]

  /** Returns the errors found in the lowered module. Lowering has already inserted cleanup, so
    * destructors that write to arrays appear in evaluation order. The lowered lambdas are new
    * instances, so discover their callable targets and return contracts again.
    */
  def check(module: Module, discover: DiscoverReturns): List[SemanticError] =
    val bindings = concrete(module)
    val analysis = Analysis(module, bindings, discover)
    // Analyze a module only if one of its functions can produce or replace a borrowed element.
    // FIXME: a function value from native code can also replace one. A module that reaches array
    // slots only through such a value is skipped, and a use of an ended borrow is accepted.
    // See finding 15 in context/tasks/intrinsic-arrays.md.
    if bindings.exists(analysis.needsLoans) then withoutRepeats(analysis.reports).map(_.toError)
    else Nil

  /** Finds the parameters and new values of a lowered module that can outlive their function. */
  def escapes(module: Module, discover: DiscoverReturns): Escapes =
    Analysis(module, concrete(module), discover).escapes

  private def concrete(module: Module): List[Bnd] =
    module.members.collect {
      case b: Bnd if !DeclarationQueries.isGenericFunction(b) => b
    }

  /** Keeps one error for each problem at a written expression, in source order. The use of a borrow
    * that another use handed over is not reported if that one is an error too. An error that does
    * not depend on a caller is kept before one that a call causes, and the first call before a
    * later one. Generated scopes around the expression can observe the same escape. Their cleanup
    * also ends the element's borrow, which adds an expiry error where the escape already explains
    * the mistake.
    */
  private def withoutRepeats(reports: Set[BorrowReport]): List[BorrowReport] =
    def position(span: SrcSpan): (Int, Int) = (span.start.index, span.end.index)
    val uses = reports.flatMap(_.use)
    val sorted = reports.toList.filterNot(_.handedOverAt.exists(uses)).sortBy { report =>
      (report.source.spanOpt.map(position), report.call.flatMap(_.spanOpt).map(position))
    }
    val escapeSpans =
      sorted.filter(_.error == OwnershipError.ElementEscape).flatMap(_.source.spanOpt).toSet
    sorted
      .distinctBy(report => report.source.spanOpt.map(_ -> report.error).toRight(report))
      .filterNot { report =>
        report.error == OwnershipError.InvalidatedElement &&
        report.source.spanOpt.exists(escapeSpans)
      }

  private final class Analysis(module: Module, bindings: List[Bnd], discover: DiscoverReturns):
    private val index        = module.resolvables
    private lazy val values  = CallableValues.fromModule(module)
    private lazy val returns = discover(module, values)

    private def scalar(tpe: Type): Boolean =
      TypeMemoryQueries.copiesByValue(tpe, index) &&
        !NativeTypeQueries.isPointerLike(tpe, index)

    /** Functions whose bodies need no evaluation because they take, return and reference only
      * scalars and each other. A reference to any other function or to aggregate storage, including
      * a global, excludes a function and its callers. Such a body cannot borrow or write an
      * element, so its calls need no summary.
      */
    private lazy val scalarBodies: Set[CallableIdentity] =
      val candidates = bindings.flatMap { binding =>
        for
          id <- binding.id
          lambda <- ApplicationQueries.lambdaInitializer(binding.value)
          if lambda.captures.isEmpty
          signature <- ApplicationQueries.signature(lambda, index)
          if scalar(signature.returnType) && signature.paramTypes.forall(scalar)
        yield id -> lambda
      }.toMap

      val dependencies = candidates.map { (id, lambda) =>
        // Function types are not scalar, so this includes every function that the body calls.
        val referencedIds = TermTraversal.collect(lambda.body) {
          case ref: Ref if !ref.typeSpec.exists(scalar) => ref.resolvedId
        }
        id -> referencedIds.toSet
      }
      val callers = dependencies.toList
        .flatMap { (id, referencedIds) =>
          referencedIds.flatten.map(_ -> id)
        }
        .groupMap(_._1)(_._2)

      @scala.annotation.tailrec
      def exclude(pending: Set[String], remaining: Set[String]): Set[String] =
        if pending.isEmpty then remaining
        else
          val rest = remaining -- pending
          val next = pending.flatMap(callers.getOrElse(_, Nil)).intersect(rest)
          exclude(next, rest)

      val open = dependencies.collect {
        // An unresolved reference can also reach aggregate storage.
        case (id, referencedIds) if !referencedIds.forall(_.exists(candidates.contains)) => id
      }.toSet
      exclude(open, candidates.keySet).map(id => CallableIdentity(candidates(id)))

    private def array(tpe: Type): Option[TypeArray] =
      TypeQueries.asArray(tpe, index)

    /** True for MML and native structs that require no destructor. */
    private def aggregateWithoutCleanup(tpe: Type): Boolean =
      !TypeMemoryQueries.requiresDestruction(tpe, index) && (
        TypeQueries.declaration(tpe, index).exists(_.isInstanceOf[TypeStruct]) ||
          NativeTypeQueries.resolveNativeType(tpe, index).exists(_.isInstanceOf[NativeStruct])
      )

    /** True when the parameter's type is a struct that requires no destructor. */
    private def passesAggregate(param: FnParam): Boolean =
      parameterType(param).exists(aggregateWithoutCleanup)

    /** Bind arguments to their local names. Only structs without cleanup need more than a root
      * path. A function parameter borrows such a struct unless it consumes it. A let binding or
      * consuming parameter owns a fresh one, so that using it after it moved into a slot is an
      * error.
      */
    private def bind(
      scope:        Scope,
      params:       List[FnParam],
      args:         List[BorrowValue],
      localBinding: Boolean
    ): Scope =
      val incoming = params.zip(args).flatMap { (param, arg) =>
        param.id.map { id =>
          val value   = arg.rooted(id)
          val borrows = !localBinding && !param.consuming
          val bound =
            // A borrowed element keeps its loan, which already prevents a transfer.
            if !passesAggregate(param) || value.has(Fact.BorrowsElement) then value
            else if borrows then value.withFact(Fact.BorrowedStruct, true)
            // Forwarding an aggregate preserves the caller's borrow or owner until the transfer.
            else if value.has(Fact.BorrowedStruct) || value.owners.nonEmpty then value
            else value.copy(owners = value.paths.map(path => Loan(BorrowSource.Element(path))))
          id -> bound
        }
      }
      scope.copy(bindings = scope.bindings ++ incoming)

    /** True for a function that can produce or replace a borrowed element: a concrete array
      * intrinsic with non-scalar slots, except empty construction, length and destruction, or a
      * native function that receives such slots.
      */
    def needsLoans(b: Bnd): Boolean =
      val signature =
        b.typeSpec.flatMap(TypeQueries.canonical(_, index)).collect { case f: TypeFn => f }
      IntrinsicBody.operation(b) match

        case Some(ArrayOp.Empty | ArrayOp.Length | ArrayOp.Destroy) => false

        case Some(_) =>
          signature.exists { f =>
            (f.paramTypes.toList :+ f.returnType).flatMap(array).exists(a => !scalar(a.element))
          }

        case None =>
          ApplicationQueries
            .lambdaInitializer(b.value)
            .exists(_.body.terms.exists(_.isInstanceOf[NativeImpl])) &&
          signature.exists(_.paramTypes.exists(slots(_).nonEmpty))

    /** Retain captured lifetimes and callable targets. A reusable closure borrows a captured
      * aggregate on each invocation, even when that aggregate needs no cleanup.
      */
    private def closure(lambda: Lambda, scope: Scope): BorrowValue =
      val captures = lambda.captures.flatMap { capture =>
        for
          id <- capture.ref.resolvedId
          value <- capturedValue(lambda, capture.ref, scope)
        yield
          val transferred = lambda.meta.exists(_.transferredCaptures.contains(id))
          // A partial application cannot take a borrowed element. Its creation reports the escape.
          if ownsCapture(lambda, id) then id -> value.afterEscapeCheck
          else if !transferred && capture.ref.typeSpec.exists(aggregateWithoutCleanup) then
            id -> value.withFact(Fact.BorrowedStruct, true)
          else id -> value
      }.toMap
      val moved = StorageOnlyDestruction.ownedCaptures(lambda).flatMap(_.ref.resolvedId).toSet ++
        captures.keys.filter(ownsCapture(lambda, _))
      // The earlier names stay, because borrows from before the capture use them.
      val inside = captures.map { (id, value) =>
        val own = Option.when(moved(id))(OwnershipPath(OwnerNames.captured(id), Nil))
        id -> value.copy(paths = value.paths ++ own)
      }
      BorrowValue(
        loans    = captures.valuesIterator.flatMap(_.loans).toSet,
        owners   = captures.valuesIterator.flatMap(_.owners).toSet,
        closures = Map(CallableIdentity(lambda) -> inside),
        contents = moved.flatMap(captures.get).flatMap(_.movesWith) ++ createdBy(lambda)
      ).withSharedNesting

    /** The value behind a capture. A closure inside a recursive function can capture that function,
      * which has no binding there. Its value is then the closure of the enclosing function.
      */
    private def capturedValue(lambda: Lambda, ref: Ref, scope: Scope): Option[BorrowValue] =
      def enclosing: Option[BorrowValue] =
        values
          .lambdas(ref)
          .filter(encloses(_, lambda))
          .map(closure(_, scope))
          .reduceOption(_.union(_))

      ref.resolvedId.flatMap(scope.bindings.get).orElse(enclosing)

    /** True when a partial application takes ownership of what it captures. */
    private def ownsCapture(lambda: Lambda, captureId: String): Boolean =
      lambda.meta.exists(meta => meta.forwardsCall && meta.transferredCaptures.contains(captureId))

    private def encloses(outer: Lambda, inner: Lambda): Boolean =
      nestedLambdas.get(CallableIdentity(outer)).exists(_.contains(CallableIdentity(inner)))

    /** The lambdas at any depth in the body of each function, including those inside its bindings.
      * The scope of a binding is not a function, so it has no entry of its own.
      */
    private lazy val nestedLambdas: Map[CallableIdentity, Set[CallableIdentity]] =
      def lambdas(term: Term): List[Lambda] =
        TermTraversal.collect(term) { case lambda: Lambda => lambda }

      allLambdas
        .filterNot(_.meta.exists(_.isBindingScope))
        .map(outer => CallableIdentity(outer) -> lambdas(outer.body).map(CallableIdentity(_)).toSet)
        .toMap

    /** The effect of every declaration, checked without caller assumptions, and the summaries that
      * they use.
      */
    private lazy val checked: (Effect, Summaries) =
      // The compiler supplies the array functions, so only what a call passes to one can be wrong.
      // Each call checks that.
      val declarations = bindings.filterNot(ArrayFunctions.isLibrary)

      val (scope, effect) = declarations.foldLeft((moduleScope, Effect())) {
        case ((scope, earlier), binding) =>
          val (result, next) = settled(scope)(this.effect(binding, _))
          (next, earlier.followedBy(result))
      }
      (effect, scope.summaries)

    def reports: Set[BorrowReport] = checked._1.reports

    def escapes: Escapes =
      val (effect, summaries) = checked
      val lasting = effect.moves.map(_.into).filter(topLevel.contains) + OwnerNames.outside
      val moved = Move.sources(lasting, effect.moves) ++
        summaries.valuesIterator.flatMap(_.moves).map(_.owner)

      val parameters = summaries.toList.flatMap {
        case (body: SummarizedBody, effect) =>
          val leaving = effect.value.contents ++ effect.moves.map(_.owner)
          body.id.lambda.params.flatMap(_.id).filter(leaving)
        case _ => Nil
      }

      val created = creationNumbers.collect {
        case (term, number) if moved(OwnerNames.expression(number)) => term
      }
      Escapes(parameters.toSet, created.toSet)

    /** The effect of an initializer, or of one call to a function without a known caller. */
    private def effect(binding: Bnd, scope: Scope): Effect =
      ApplicationQueries.lambdaInitializer(binding.value) match

        case Some(lambda)
            if DeclarationQueries.hasNativeOrIntrinsicBody(lambda.body) || isConstructor(lambda) =>
          Effect()

        case Some(lambda) => checkAlone(Closure(CallableIdentity(lambda), Map.empty), scope)

        case None =>
          val result = evaluate(binding.value, scope)
          val kept   = Move.all(result.value.movesWith, Set(OwnerNames.outside))
          result
            .copy(moves = result.moves ++ kept)
            .reject(binding.value, OwnershipError.ElementEscape, result.value, Fact.BorrowsElement)

    /** Checks a function without a caller. Its parameters are separate storage. A parameter of
      * function type is unknown if the module supplies no function for it. Otherwise the calls that
      * supply one check what depends on it.
      */
    private def checkAlone(closure: Closure, scope: Scope): Effect =
      val lambda = closure.id.lambda
      val args = lambda.params.map { param =>
        param.id.fold(BorrowValue()) { id =>
          val value = BorrowValue(paths = Set(OwnershipPath(id, Nil)))
          if !parameterType(param).exists(isFunction) then value
          else if suppliedLambdas(id).isEmpty then value.copy(opaque = true)
          else value.copy(unknowns = Set(OwnerNames.suppliedByCallers))
        }
      }
      call(closure, args, lambda, scope)

    /** The function that a declaration of this module binds. */
    private def declaredLambda(id: String): Option[Lambda] =
      index
        .lookup(id)
        .collect { case binding: Bnd => binding }
        .flatMap(binding => ApplicationQueries.lambdaInitializer(binding.value))

    /** Every lambda in the module, at any depth. */
    private lazy val allLambdas: List[Lambda] =
      bindings.flatMap(binding =>
        TermTraversal.collect(binding.value) { case lambda: Lambda => lambda }
      )

    private def parameterType(param: FnParam): Option[Type] = param.typeSpec.orElse(param.typeAsc)

    /** The functions that calls anywhere in the module pass for a parameter. */
    private def suppliedLambdas(parameterId: String): List[Lambda] =
      values.bindings.getOrElse(parameterId, Nil).flatMap(values.lambdas)

    /** Evaluates with a complete summary of everything that the evaluation calls. Returns the
      * effect, and the scope with these summaries added.
      */
    @scala.annotation.tailrec
    private def settled(scope: Scope)(evaluation: Scope => Effect): (Effect, Scope) =
      val result  = evaluation(scope)
      val missing = result.uses.filterNot(scope.summaries.contains)
      if missing.isEmpty then (result, scope)
      else settled(scope.copy(summaries = summarize(missing, scope)))(evaluation)

    /** Computes summaries and all that they use. In a recursion, a summary starts with no effect. A
      * new result is added to the earlier one, and there is a limit to what a summary can hold, so
      * the rounds end. `cutAt` limits the paths. The names of results and local storage repeat in
      * every round. Closures of one lambda share one entry (`withSharedNesting`).
      */
    private def summarize(needed: Set[Summarized], scope: Scope): Summaries =
      Worklist.complete[Summarized, Effect](needed, scope.summaries)(
        (item, summaries) =>
          val current = scope.copy(summaries = summaries)
          item match
            case body: SummarizedBody => summary(body, current)
            case call: SummarizedCall => summary(call, current)
        ,
        _.uses,
        _.alternative(_)
      )

    /** Evaluates one body with its parameters and captures as unknowns. */
    private def summary(body: SummarizedBody, scope: Scope): Effect =
      val lambda = body.id.lambda
      def input(id: Option[String], tpe: Option[Type], kind: InputKind): BorrowValue =
        id.fold(BorrowValue())(kind.input(_, tpe.forall(isFunction)))

      val (parameterKinds, captureKinds) = body.inputs.splitAt(lambda.params.size)
      val arguments = lambda.params.zip(parameterKinds).map { (param, kind) =>
        input(param.id, parameterType(param), kind)
      }
      val captured = lambda.captures.map(_.ref).zip(captureKinds).flatMap { (ref, kind) =>
        ref.resolvedId.map(_ -> input(ref.resolvedId, ref.typeSpec, kind))
      }

      val owners = VisibleOwners(inputIds(lambda).flatten.toSet, global)
      val entry =
        scope.copy(owners = owners, function = body.id.some, bindings = captured.toMap)
      val local  = bind(entry, lambda.params, arguments, localBinding = false)
      val result = evaluate(lambda.body, local)

      // Report an escape at the innermost body that returns the element.
      val returned =
        if lambda.meta.exists(_.forwardsCall) then result
        else
          result
            .reject(lambda.body, OwnershipError.ElementEscape, result.value, Fact.BorrowsElement)
            .copy(value = result.value.afterEscapeCheck)
      forCaller(returned, lambda, owners.contains)

    /** Completes one call with the functions that its caller supplies. */
    private def summary(call: SummarizedCall, scope: Scope): Effect =
      val owners = VisibleOwners(call.callerInputs, global)
      val inside = scope.copy(
        owners   = owners,
        function = call.body.id.some,
        calls    = call.calls,
        bindings = Map.empty
      )
      val body   = scope.summaries.getOrElse(call.body, Effect())
      val result = complete(body, call.inputs, call.recursive, inside)
      val named = forCaller(
        result,
        call.body.id.lambda,
        name =>
          owners.contains(name) || OwnerNames.isArgument(name) ||
            OwnerNames.isOfAnyCall(name) || OwnerNames.isContents(name)
      )
      named.copy(uses = named.uses + call.body)

    /** The summary that callers use, from the effect of a body or a call. It leaves out the storage
      * that a caller cannot name, and numbers it where a condition or an unknown call depends on
      * it, because two calls create separate storage. A move through that storage becomes a move
      * between the owners at its ends. New storage that leaves the function counts as moved
      * outside, and is not part of the returned value, so that the call creates new storage of its
      * own.
      */
    private def forCaller(result: Effect, lambda: Lambda, isVisible: String => Boolean): Effect =
      val visible = Substitution.ofOwners(name => Option.when(isVisible(name))(name).toSet)

      def behind(owners: Set[String]): Set[String] =
        Move.sources(owners, result.moves).filter { name =>
          OwnerNames.isExpression(name) || (isVisible(name) && !global(name))
        }

      val returned =
        if lambda.body.typeSpec.forall(sharesStorage) then behind(result.value.movesWith)
        else Set.empty
      val (returnedNew, contents) = returned.partition(OwnerNames.isExpression)
      val moves = result.moves.map(_.into).flatMap { into =>
        if into == OwnerNames.outside || global(into) then
          Move.all(behind(Set(into)), Set(OwnerNames.outside))
        else if isVisible(into) then
          val (storedNew, moved) = behind(Set(into)).partition(OwnerNames.isExpression)
          Move.all(moved, Set(into)) ++ Move.all(storedNew, Set(OwnerNames.outside))
        else Set.empty
      }

      val named = result.mapCalls { call =>
        val arguments =
          call.arguments.map(value => value.copy(contents = behind(value.movesWith)))
        UnknownCall(call.result, call.stage, call.function, arguments)
      }
      named
        .copy(
          value = visible.value(result.value).copy(contents = contents),
          moves = moves ++ Move.all(returnedNew, Set(OwnerNames.outside)),
          writes = named.writes.filter {
            case Write.Storage(path) => isVisible(path.ownerId)
            case _: Write.ByCall => true
          }
        )
        .withoutLocalNames(name => !isVisible(name) && !OwnerNames.isOfAnyCall(name))

    /** The IDs of the parameters and then of the captures. An unnamed parameter has none. */
    private def inputIds(lambda: Lambda): List[Option[String]] =
      lambda.params.map(_.id) ++ lambda.captures.map(_.ref.resolvedId)

    /** Numbers for the terms that can call a function or create storage. */
    private lazy val creationNumbers: Map[TermIdentity, Int] =
      bindings
        .flatMap { binding =>
          TermTraversal.collect(binding.value) { case term: (App | Lambda | Destruction) => term }
        }
        .map(TermIdentity(_))
        .distinct
        .zipWithIndex
        .toMap

    /** The number of a call. Calls outside the checked declarations would share one, so that their
      * results count as the same value.
      */
    private def callNumber(call: Term): Int = creationNumbers.getOrElse(TermIdentity(call), -1)

    /** The name of new storage at a call or a lambda, until it has a binding. */
    private def createdBy(term: Term): Option[String] =
      creationNumbers.get(TermIdentity(term)).map(OwnerNames.expression)

    /** Applies the summary of a callee to the arguments and captures of one call. */
    private def call(
      closure: Closure,
      args:    List[BorrowValue],
      site:    Term,
      scope:   Scope
    ): Effect =
      val lambda = closure.id.lambda
      if scalarBodies(closure.id) then Effect()
      else
        val number = creationNumbers.get(TermIdentity(site))

        // An array or a struct without a name still is one owner everywhere in the callee. The ID of
        // the parameter cannot name it: in a recursion, that is the storage of the caller's own
        // parameter.
        val arguments = lambda.params.zipWithIndex.map { (param, position) =>
          val value   = args.lift(position).getOrElse(BorrowValue())
          val storage = parameterType(param).exists(tpe => !scalar(tpe) && !isFunction(tpe))
          number.filter(_ => storage).fold(value) { call =>
            value.rooted(OwnerNames.unnamed(call, position))
          }
        }

        // A closure that was read from a struct or an array has no captured values, except where
        // the captured names are in scope. It owns what it captured, because no other closure can
        // be stored. The module still shows which functions such a capture can be.
        val captured = lambda.captures.map { capture =>
          val id    = capture.ref.resolvedId
          val value = id.flatMap(closure.captures.get).getOrElse(BorrowValue())
          id.map(OwnerNames.captured).foldLeft(callable(capture.ref, value, scope))(_.rooted(_))
        }
        val supplied = (arguments ++ captured).map(_.supplied)
        val inputs = inputIds(lambda)
          .zip(supplied)
          .collect { case (Some(id), value) =>
            id -> value
          }
          .toMap
        val body         = SummarizedBody(closure.id, supplied.map(InputKind.of))
        val forItsValues = !body.inputs.forall(_.isPlain)
        // Without a summary the effect is empty for now. The use of the summary is recorded, so the
        // caller is evaluated again when it exists.
        val summary = scope.summaries.getOrElse(body, Effect())

        // A call that leads to itself through functions passed as arguments is a recursion too.
        val recursive = scope.function.exists(dependOnEachOther(_, closure.id)) ||
          number.exists(scope.calls.contains)

        if summary.unknownCalls.isEmpty then
          complete(summary, inputs, recursive, scope)
            .causedBy(site, forItsValues)
            .copy(uses = Set(body))
        else
          val calls             = if recursive then scope.calls else scope.calls ++ number
          val (named, original) = nameArguments(inputs, scope)
          val ofThisCall        = SummarizedCall(body, named, scope.owners.inputs, recursive, calls)
          scope.summaries
            .getOrElse(ofThisCall, Effect())
            .withoutCreated
            .renamed(original)
            .causedBy(site, forItsValues)
            .copy(uses = Set(body, ofThisCall))

    /** Gives the caller's local storage names that do not depend on the caller, so that the calls
      * of a recursion need a limited number of summaries. Returns the inputs, and the substitution
      * that restores the names. It moves the numbers of the callee's storage above those in use.
      * Whatever moved into an argument has one name too.
      */
    private def nameArguments(inputs: Environment, scope: Scope): (Environment, Substitution) =
      val mentioned = inputs.valuesIterator.flatMap(_.names).toSet

      // When the values mention the storage of any call for some binding, every numbered storage of
      // that binding can be the same, so all of it gets the one name.
      val merged = mentioned.filter(OwnerNames.isOfAnyCall).map(OwnerNames.binding)
      val widened = Substitution.ofOwners { name =>
        val merges = OwnerNames.number(name).nonEmpty && merged(OwnerNames.binding(name))
        Set(if merges then OwnerNames.ofAnyCall(name) else name)
      }
      val values = inputs.map { (id, value) =>
        val moved = if value.contents.isEmpty then Set.empty else Set(OwnerNames.contentsOf(id))
        id -> widened.value(value).copy(contents = moved)
      }

      // Each group of local arrays gets the name of one argument.
      val groups = groupLocalStorage(
        values.toList.flatMap((id, value) => value.occurrences(id)),
        name => !scope.owners.contains(name) && !OwnerNames.isOfAnyCall(name)
      ).zipWithIndex
        .map((names, position) => OwnerNames.argument(position + 1) -> names)
      val renamed = groups.flatMap((argument, names) => names.map(_ -> argument)).toMap
      val naming  = Substitution.ofOwners(name => Set(renamed.getOrElse(name, name)))

      // The way back: from an argument to its group, and from other numbers to unused ones.
      val used       = scope.highest.max(highestNumber(mentioned))
      val byArgument = groups.toMap
      def original(name: String): Set[String] =
        byArgument.getOrElse(
          name,
          Set(OwnerNames.number(name).fold(name)(n => OwnerNames.numbered(name, n + used)))
        )
      val movedInto = inputs.map((id, value) =>
        OwnerNames.contentsOf(id) -> BorrowValue(contents = value.contents)
      )
      val restore = Substitution(
        path => original(path.ownerId).map(name => path.copy(ownerId = name)),
        movedInto.get
      )

      (values.view.mapValues(naming.value).toMap, restore)

    private def highestNumber(names: Set[String]): Int =
      names.flatMap(OwnerNames.number).maxOption.getOrElse(0)

    /** Replaces the inputs of a summary with the values that one call supplies, and makes the calls
      * that waited for them. The result of one such call can be the function or an argument of
      * another, so the results are computed until none changes. Each condition becomes an error, is
      * dropped, or is left to the callers of the current function.
      */
    private def complete(
      summary:   Effect,
      inputs:    Environment,
      recursive: Boolean,
      scope:     Scope
    ): Effect =

      // In a recursion, each round can make a path longer: by the steps of the argument, or by the
      // steps that a function adds which this call runs. So names are replaced with limited paths,
      // and the finished effect is limited again.
      val arguments = inputs.toList.flatMap((id, value) => value.occurrences(id)).map(_._2).toSet
      def limited(path: OwnershipPath): OwnershipPath =
        if recursive then path.cutAt(arguments) else path

      val writing = summary.writes.collect { case Write.ByCall(call) => call }
      val calls   = (summary.unknownCalls ++ writing).toList

      def substitution(results: Environment): Substitution =
        val known = inputs ++ results
        Substitution(
          path =>
            val supplied = known.get(path.ownerId).fold(Set(path))(_.paths.map(_.continuedBy(path)))
            supplied.map(limited)
          ,
          known.get
        )

      @scala.annotation.tailrec
      def settle(results: Environment): (Substitution, Map[UnknownCall, Effect]) =
        val current = substitution(results)
        val effects = calls.map { call =>
          val actual = current.call(call)
          call -> completeCall(actual, highestNumber(actual.names), scope)
        }.toMap
        val returned = effects.toList.flatMap { (call, effect) =>
          call.result.map(name => name -> resultValue(call, name, effect.value, scope))
        }
        // A round adds to the values of the round before. There is a limit to what a value can
        // hold, so the rounds end.
        val next = (results.toList ++ returned).groupMapReduce(_._1)(_._2)(_.union(_))
        if next == results then (current, effects) else settle(next)

      val names              = calls.flatMap(_.result)
      val (current, effects) = settle(names.map(_ -> BorrowValue()).toMap)
      val decided            = summary.conditions.toList.map(decide(_, current, scope))
      val completed          = effects.values.toList ++ decided

      // An error inside a function that the call supplies can name a call of its own.
      val (inCallee, caused) = completed.flatMap(_.reports).partition(_.call.nonEmpty)
      val open               = completed.flatMap(_.conditions)

      val moves = summary.withoutCreated.moves.flatMap { move =>
        Move.all(current.behind(move.owner), current.behind(move.into))
      }

      Effect(
        value = current.value(summary.value),
        writes = summary.storage.flatMap(current.storage).map(Write.Storage(_)) ++
          effects.view.filterKeys(writing).values.flatMap(_.writes),
        reports      = summary.reports ++ inCallee,
        conditions   = (caused.map(Condition(_, Cause.ThisCall)) ++ open).toSet,
        unknownCalls = completed.flatMap(_.unknownCalls).toSet,
        moves        = moves ++ completed.flatMap(_.moves),
        uses         = completed.flatMap(_.uses).toSet
      ).renamed(Substitution(path => Set(limited(path)), _ => None))

    /** Makes a call that waited for the function that it calls or passes on. The local storage that
      * it introduces gets numbers above the highest one in use.
      */
    private def completeCall(call: UnknownCall, highest: Int, scope: Scope): Effect =
      val result = call.result.map(OwnerNames.resultThrough(scope.calls, _))
      invokeStage(call.stage, call.function, call.arguments, scope.copy(highest = highest), result)

    /** What the name of a result stands for. All rounds of a recursion share the name, so the value
      * can refer to local storage of any round. New storage gets an owner of its own.
      */
    private def resultValue(
      call:  UnknownCall,
      name:  String,
      value: BorrowValue,
      scope: Scope
    ): BorrowValue =
      val repeats = call.names.exists(OwnerNames.isResult)
      val shared = Substitution(
        path =>
          val numbered = OwnerNames.number(path.ownerId).nonEmpty
          val owner =
            if numbered && !OwnerNames.isArgument(path.ownerId) then
              OwnerNames.ofAnyCall(path.ownerId)
            else path.ownerId
          val renamed = path.copy(ownerId = owner)
          // A result that is an argument of its own call can lead to a longer path each time.
          Set(if repeats then renamed.withoutRepeatedField else renamed)
        ,
        _ => None
      ).value(value)
      val owner = OwnerNames.newStorage(OwnerNames.resultThrough(scope.calls, name))
      shared.copy(paths = shared.paths + OwnershipPath(owner, Nil))

    /** Decides a condition of a callee with the values that one call supplies. */
    private def decide(condition: Condition, supplied: Substitution, scope: Scope): Effect =
      val report = condition.report
      condition.cause match

        case Cause.ThisCall => Effect(conditions = Set(condition))

        case Cause.Ended(borrow, write) =>
          val sources = supplied.borrow(borrow)
          val written = write match
            case Write.Storage(path) =>
              Effect(writes = supplied.storage(path).map(Write.Storage(_)))
            case Write.ByCall(call) =>
              val actual = supplied.call(call)
              // One number stands for one array in both the borrow and the call, so what the call
              // introduces has to stay above the numbers of both.
              completeCall(actual, highestNumber(actual.names ++ sources.map(_.origin)), scope)
          val loans = sources.map(Loan(_).after(written.writes, scope.owners))
          Effect(uses = written.uses).checkLoans(report, loans)

        case Cause.Holds(name, fact) =>
          supplied.known(name).fold(Effect(conditions = Set(condition))) {
            Effect().rejectWith(report, _, fact)
          }

        case Cause.FromNative(name) =>
          val owners = supplied.storage(OwnershipPath(name, Nil)).map(_.ownerId)
          val open   = owners.filter(scope.owners.isSupplied)

          if owners(OwnerNames.native) then Effect(reports = Set(report))
          else Effect(conditions = open.map(owner => Condition(report, Cause.FromNative(owner))))

        case Cause.Outlives(result, owner) =>
          supplied.known(result).fold(Effect(conditions = Set(condition))) { value =>
            val borrowed = value.loans.map(_.source.origin).exists(OwnerNames.canMatch(_, owner))
            val open = value.undecided(Fact.BorrowsElement).map { name =>
              Condition(report, Cause.Outlives(name, owner))
            }
            if borrowed then Effect(reports = Set(report)) else Effect(conditions = open)
          }

    /** True when each function can lead to the other, so their summaries can need each other. */
    private def dependOnEachOther(a: CallableIdentity, b: CallableIdentity): Boolean =
      reachable.getOrElse(a, Set.empty)(b) && reachable.getOrElse(b, Set.empty)(a)

    /** The lambdas that the body of each lambda can lead to: those that it mentions, and all that
      * these lead to.
      */
    private lazy val reachable: Map[CallableIdentity, Set[CallableIdentity]] =
      val direct = allLambdas
        .map(lambda => CallableIdentity(lambda) -> mentioned(lambda))
        .toMap

      @scala.annotation.tailrec
      def follow(
        pending: Set[CallableIdentity],
        found:   Set[CallableIdentity]
      ): Set[CallableIdentity] =
        if pending.isEmpty then found
        else
          val next = pending.flatMap(direct.getOrElse(_, Set.empty)) -- found
          follow(next, found ++ next)

      direct.keysIterator.map(id => id -> follow(Set(id), Set.empty)).toMap

    /** The lambdas that one body creates or names, and the destructors and Clone members that it
      * runs. Destructors that a closure's environment runs for its captures are left out.
      */
    private def mentioned(lambda: Lambda): Set[CallableIdentity] =
      val terms = TermTraversal.collect(lambda.body) {
        case nested: Lambda => List(nested)
        case ref:    Ref if ref.typeSpec.exists(isFunction) => values.lambdas(ref)
      }
      val targets = TermTraversal.collect(lambda.body) { case release: DestroyClosure =>
        release.targetId
      } ++ IntrinsicBody(lambda).flatMap(_.elementHelper)
      val helpers = targets.flatMap(declaredLambda)
      (terms.flatten ++ helpers).map(CallableIdentity(_)).toSet

    /** The scope of the initializers and functions of the module, once the writes of unknown
      * functions and the borrows of module values are known.
      */
    private lazy val moduleScope: Scope = Scope(
      topLevel,
      globals      = globalValues.view.mapValues(endedByModule).toMap,
      writesByType = writesByType
    )

    /** Outside every function, only module and native storage and the arrays that closures own have
      * a name.
      */
    private lazy val topLevel = VisibleOwners(Set.empty, global)

    /** Module values that share storage with something else, such as another module value, one of
      * its fields, or storage that native code owns. Their names refer to the same storage, so a
      * write through one ends the borrows of the others. Initializers run in source order, so each
      * one sees the earlier values.
      */
    private lazy val globalValues: Environment =
      bindings.foldLeft(Map.empty[String, BorrowValue]) { (known, binding) =>
        val value = for
          id <- binding.id
          tpe <- binding.typeSpec
          if sharesStorage(tpe) && !isFunction(tpe)
          // writesByType is computed from these values, so it is empty here. The writes of a native
          // call could only remove a loan that the initializer uses after it ended, and the check
          // of the declaration reports that use.
          (result, _) = settled(Scope(topLevel, globals = known))(evaluate(binding.value, _))
          initial     = result.value
          // The check of the declaration rejects a value that borrows an element of an MML array.
          loans = if initial.has(Fact.BorrowsElement) then Set.empty[Loan] else initial.loans
          if initial.paths.nonEmpty || loans.nonEmpty
        yield id -> BorrowValue(initial.paths + OwnershipPath(id, Nil), loans)
        known ++ value
      }

    /** Ends the borrows of native storage that a module value holds, if any function in the module
      * can end them. Functions can run in any order, so such a value cannot be used at all.
      */
    private def endedByModule(value: BorrowValue): BorrowValue =
      value.copy(loans = value.loans.map(_.after(moduleWrites.map(Write.Storage(_)), topLevel)))

    /** What the functions of the module write to module and native storage. Empty when no module
      * value holds a borrow, because nothing needs the writes then.
      */
    private lazy val moduleWrites: Paths =
      if globalValues.values.forall(_.loans.isEmpty) then Set.empty
      else
        val start = Scope(topLevel, globals = globalValues, writesByType = writesByType)
        val (_, writes) =
          bindings.filterNot(ArrayFunctions.isLibrary).foldLeft((start, Set.empty[OwnershipPath])) {
            case ((scope, writes), binding) =>
              val (result, next) = settled(scope)(effect(binding, _))
              (next, writes ++ result.storage)
          }
        writes

    private def isFunction(tpe: Type): Boolean =
      TypeQueries.canonical(tpe, index).exists(_.isInstanceOf[TypeFn])

    /** Adds the possible functions of a function value that lists none, from the values that reach
      * the term anywhere in the module. They bring the borrows that they capture along. For a name
      * that is bound here, the module shows every function. Any other term can also be one that the
      * module does not show.
      */
    private def callable(term: Term, value: BorrowValue, scope: Scope): BorrowValue =
      val function = TypeQueries.valueType(term, index).exists(isFunction)
      if !function || !value.hasNoFunction then value
      else
        val closures = values.lambdas(term).map(closure(_, scope))
        val local = term match
          case ref: Ref => ref.qualifier.isEmpty && ref.resolvedId.exists(scope.bindings.contains)
          case _ => false
        val found = BorrowValue(
          loans  = closures.flatMap(_.loans).toSet,
          owners = closures.flatMap(_.owners).toSet,
          opaque = closures.isEmpty || (!local && !values.hasOnlyKnownLambdas(term))
        )
        closures.map(_.functions).foldLeft(value.union(found))(_.union(_))

    /** Reads a binding or a struct field. A name outside the lexical scope belongs to the module
      * and is rooted at its own storage.
      */
    private def reference(ref: Ref, scope: Scope): Effect = ref.qualifier match

      case Some(owner) =>
        val result = evaluate(owner, scope)
        // A copied scalar is independent. A pointer field can still borrow the element's data.
        val field =
          if ref.typeSpec.exists(scalar) then BorrowValue()
          else ref.resolvedId.fold(result.value)(id => result.value.project(Projection.Field(id)))
        val value =
          field.withFact(Fact.BorrowedStruct, ref.typeSpec.exists(aggregateWithoutCleanup))
        result.copy(value = callable(ref, value, scope))

      case None =>
        val value = ref.resolvedId.fold(BorrowValue()) { id =>
          scope.bindings.getOrElse(
            id,
            scope.globals
              .getOrElse(id, BorrowValue())
              .withFact(Fact.BorrowedStruct, ref.typeSpec.exists(aggregateWithoutCleanup))
              .rooted(id)
          )
        }
        scope.use(ref, callable(ref, value, scope))

    /** Evaluates an initializer, then a body whose parameters are bound to its result. The body
      * cannot return a borrowed element of storage that these parameters own. An initializer that
      * uses an ended borrow reports it, so uses of the bound result do not repeat the error.
      *
      * @param ownsSome
      *   True when the initializer can produce either a value that the binding owns or a borrowed
      *   one. Native storage never expires with a binding, so a value that can be native storage
      *   also gets a path of its own here, for the alternative that is released.
      */
    private def binding(
      initializer:  Expr,
      parameters:   List[FnParam],
      body:         Expr,
      scope:        Scope,
      localBinding: Boolean,
      ownsSome:     Boolean = false
    ): Effect =
      val locals = parameters.flatMap(_.id).toSet
      val init   = evaluate(initializer, scope)
      val native = init.value.paths.exists(_.ownerId == OwnerNames.native)
      val own    = if ownsSome && native then locals.map(OwnershipPath(_, Nil)) else Set.empty
      val value  = init.value.handedOver.copy(paths = init.value.paths ++ own)
      val named  = value.copy(contents = Set.empty)
      val bound  = bind(scope.after(init.writes), parameters, List(named), localBinding)
      val into   = locals.flatMap(named.rooted(_).movesWith)
      val result = evaluate(body, bound)
      val escaped = result.value.loans.filter { loan =>
        loan.source match
          case BorrowSource.Element(path) => locals.contains(path.ownerId)
          case _: BorrowSource.HeldBy => false
      }
      val held = result.value.copy(loans = result.value.loans -- escaped)
      // The enclosing scopes check the remaining loans. The escape is reported here.
      val remaining = if escaped.nonEmpty && held.loans.isEmpty then held.withoutElement else held

      // The result of an unknown call can borrow from storage that some unknown call received.
      val report = BorrowReport(body, OwnershipError.ElementEscape)
      val lent   = locals.filter(local => result.unknownCalls.exists(_.names.contains(local)))
      val open = for
        name <- result.value.undecided(Fact.BorrowsElement)
        local <- lent
      yield Condition(report, Cause.Outlives(name, local))

      init.followedBy(
        result
          .copy(
            value      = remaining,
            conditions = result.conditions ++ open,
            moves      = result.moves ++ Move.all(value.contents, into)
          )
          .reject(body, OwnershipError.ElementEscape, escaped.nonEmpty)
      )

    /** Combines effects in evaluation order. A sequence keeps its last value. Both branches start
      * after the condition's writes and contribute their possible values and effects.
      */
    private def evaluate(term: Term, scope: Scope): Effect = term match
      case expr: Expr =>
        expr.terms.foldLeft(Effect()) { (acc, next) =>
          acc.followedBy(evaluate(next, scope.after(acc.writes)))
        }

      case ref:   Ref => reference(ref, scope)
      case group: TermGroup => evaluate(group.inner, scope)

      case cond: Cond =>
        val test   = evaluate(cond.cond, scope)
        val branch = scope.after(test.writes)
        test.followedBy(evaluate(cond.ifTrue, branch).alternative(evaluate(cond.ifFalse, branch)))

      case app: App =>
        app.fn match
          case lambda: Lambda =>
            binding(app.arg, lambda.params, lambda.body, scope, !lambda.borrowsArgument)
          case _ => application(app, scope)

      case bound: BindOwnership =>
        val params = List(bound.valueParam)
        binding(bound.initializer, params, bound.body, scope, localBinding = true, ownsSome = true)

      case yielded: YieldOwnership =>
        val result  = evaluate(yielded.value, scope)
        val witness = evaluate(yielded.owns, scope.after(result.writes))
        result.followedBy(witness).copy(value = result.value)

      case lambda: Lambda =>
        val created  = closure(lambda, scope)
        val forwards = lambda.meta.exists(_.forwardsCall)
        // A closure that moves can hold no borrowed element.
        val moves = lambda.isMove && !forwards
        val owned = lambda.captures.map(_.ref).flatMap { ref =>
          ref.resolvedId.filter(ownsCapture(lambda, _)).flatMap { _ =>
            capturedValue(lambda, ref, scope)
          }
        }
        // A partial application can own no borrowed element either.
        val leaving = if moves then created :: owned else owned
        val creation = leaving.foldLeft(scope.use(lambda, created)) {
          _.reject(lambda, OwnershipError.ElementEscape, _, Fact.BorrowsElement)
        }
        val value = if moves then created.afterEscapeCheck else created

        // A local function must obey the return rules even if it is never called. It finds its
        // captures in the bindings around it. Creating it runs nothing, so its writes do not count.
        val deferred =
          if forwards then Effect()
          else checkAlone(Closure(CallableIdentity(lambda), scope.bindings), scope)

        // A struct without cleanup is copied into the environment and stays usable outside it.
        val moved = StorageOnlyDestruction
          .ownedCaptures(lambda)
          .map(_.ref)
          .filterNot(_.typeSpec.exists(aggregateWithoutCleanup))
          .flatMap(_.resolvedId)
          .flatMap(scope.bindings.get)
        creation.followedBy(deferred).copy(value = value, writes = movedPaths(moved))

      case destruction: Destruction => release(destruction, scope)

      case _ => Effect()

    /** The module's move closures, keyed by environment layout ID. */
    private lazy val environments: Map[String, Lambda] =
      allLambdas
        .filter(_.isMove)
        .flatMap(lambda => lambda.meta.flatMap(_.envLayoutId).map(_ -> lambda))
        .toMap

    /** Applies the writes made by destructors while a closure is released. Each environment
      * destroys the values it owns. Its generated destructor lists them only after ownership
      * analysis, so find them on the lambda. A closure of unknown origin can have any environment
      * in the module.
      */
    private def release(destruction: Destruction, scope: Scope): Effect =

      def run(targetId: String): Effect =
        declaredLambda(targetId).fold(Effect()) { destructor =>
          val target = Closure(CallableIdentity(destructor), Map.empty)
          // Check the destructor's own body at its declaration. Only its writes apply here.
          invoke(target, List(BorrowValue()), destruction, scope)
            .copy(value = BorrowValue(), reports = Set.empty, conditions = Set.empty)
        }

      def releaseCaptures(lambda: Lambda): Effect =
        StorageOnlyDestruction
          .ownedCaptures(lambda)
          .flatMap {
            case _: Capture.BorrowedRef => none
            case Capture.OwnedClosure(_, targetId) => targetId.some
            case capture @ (_: Capture.CapturedRef | _: Capture.CapturedLiteral |
                _: Capture.CapturedConditional) =>
              capture.ref.typeSpec.flatMap(DestructionTargets.forType(_, index))
          }
          .map(run)
          .foldLeft(Effect())(_.followedBy(_))

      destruction match
        case closure:     DestroyClosure => run(closure.targetId)
        case destruction: DestroyClosureEnvironment =>
          environments.get(destruction.layoutId).fold(Effect())(releaseCaptures)
        case _: DispatchClosureDestructor =>
          environments.values.map(releaseCaptures).foldLeft(Effect())(_.alternative(_))
        // The payload has already left the environment. This only replaces the environment's
        // destructor, and destroys nothing.
        case _: DisarmClosureEnvironment => Effect()

    /** Evaluates the operands of every stage in source order, then the first callee, then each
      * call. The result of a stage is the callee of the next one, and the last result is the value
      * of the application. An operand must survive the operands and calls that run before its own
      * call. Scope.after expires only bound values, so check operands directly.
      */
    private def application(app: App, scope: Scope): Effect =
      val stages = values.stages(app)
      val (caller, argumentsLastFirst) =
        stages.flatMap(_.arguments).foldLeft((scope, List.empty[(Expr, Effect)])) {
          case ((current, operands), expr) =>
            val result = evaluate(expr, current)
            (current.after(result.writes), (expr, result) :: operands)
        }

      val arguments = argumentsLastFirst.foldLeft(Effect()) { case (later, (expr, result)) =>
        result
          .followedBy(later)
          .checkUse(expr, result.value.handedOver.after(later.writes, scope.owners))
      }

      val function = stages.headOption.fold(Effect())(stage => evaluate(stage.callee, caller))
      val pending  = argumentsLastFirst.reverse.map((expr, result) => expr -> result.value)
      val (calls, _) = stages.foldLeft((function, pending)) { case ((prior, remaining), stage) =>
        val (supplied, rest) = remaining.splitAt(stage.applications.size)
        val checked = supplied.foldLeft(prior) { case (result, (expr, value)) =>
          result.checkUse(expr, value.handedOver.after(prior.writes, scope.owners))
        }
        val args    = supplied.map(_._2)
        val current = caller.after(prior.writes)
        val callee  = callable(stage.callee, prior.value, current)
        val name    = OwnerNames.result(callNumber(stage.result))
        (checked.followedBy(invokeStage(stage, callee, args, current, name.some)), rest)
      }
      val result = arguments.followedBy(calls)
      result.copy(value = callable(app, result.value, scope))

    /** Invokes the possible functions of one stage as alternatives. An opaque callee adds unknown
      * effects, and a function that a caller supplies adds a call for the caller to complete. A
      * function borrowed from an array slot must have a known, reusable contract.
      *
      * @param result
      *   Names what the call returns if a caller supplies the function.
      */
    private def invokeStage(
      stage:  CallStages.Stage,
      fn:     BorrowValue,
      args:   List[BorrowValue],
      caller: Scope,
      result: Option[String]
    ): Effect =
      val inputs  = stage.arguments.map(_.typeSpec).zip(args)
      val callees = fn.callees

      // An MML function cannot return a value that it borrows. A function that native code supplied
      // can return part of an argument.
      val native = fn.paths.exists(_.ownerId == OwnerNames.native)
      val returned =
        if native then nativeValue(inputs, stage.result.typeSpec) else BorrowValue()
      val external = Option.when(fn.canBeUnlisted) {
        uninspected(inputs, stage.result, caller).copy(value = returned)
      }

      val invoked = (callees.map(invoke(_, args, stage.result, caller)) ++ external ++
        waitForCaller(stage, fn, args, result)).reduceOption(_.alternative(_)).getOrElse(Effect())

      // The callee would own or store an element that these operands borrow.
      val checked = stage.arguments.zip(args).zipWithIndex.foldLeft(invoked) {
        case (effect, ((operand, value), position)) =>
          if callees.exists(keepsArgument(_, position)) then
            effect.reject(operand, OwnershipError.ElementEscape, value, Fact.BorrowsElement)
          else effect
      }
      val contracts = List(
        OwnershipError.ParameterOwnershipMismatch -> fn.canBeUnlisted,
        OwnershipError.CallRequiresOwnership -> callees
          .exists(_.id.lambda.meta.exists(_.transferredCaptures.nonEmpty))
      )
      val called = contracts.foldLeft(checked) { case (effect, (error, applies)) =>
        if applies then effect.reject(stage.callee, error, fn, Fact.FromSlot) else effect
      }

      // Replacing the slot of a closure destroys what it captured, so the slot must outlast the
      // call. A function that only a caller knows counts as one with captures.
      val fromSlot = fn.has(Fact.FromSlot) || fn.undecided(Fact.FromSlot).nonEmpty
      val captures = callees.exists(_.id.lambda.captures.nonEmpty) || fn.unknowns.nonEmpty
      if fromSlot && captures then
        called.checkUse(stage.callee, fn.handedOver.after(invoked.writes, caller.owners))
      else called

    /** The part of a call that depends on functions that only a caller knows: the callee, or a
      * function that a callee without an MML body receives.
      */
    private def waitForCaller(
      stage:  CallStages.Stage,
      fn:     BorrowValue,
      args:   List[BorrowValue],
      result: Option[String]
    ): Option[Effect] =
      def awaits(names: Set[String]): Boolean = (names - OwnerNames.suppliedByCallers).nonEmpty

      val called    = fn.unknowns - OwnerNames.suppliedByCallers
      val passesOne = args.exists(value => awaits(value.unknowns))
      // Code without an MML body can call the functions that it receives. What their closures
      // captured is known already. An array initializer also depends on captured functions, because
      // each slot needs an independent value.
      val waiting = fn.closures.filter { (id, _) =>
        id.lambda.body.terms match
          case IntrinsicBody(i) =>
            i.operation == ArrayOp.Init && args.exists(v => awaits(v.awaited))
          case List(_: NativeImpl) => passesOne
          case _ => false
      }
      val external = passesOne && fn.canBeUnlisted

      Option.when(called.nonEmpty || waiting.nonEmpty || external) {
        val function = fn.supplied.copy(
          loans    = Set.empty,
          owners   = Set.empty,
          contents = Set.empty,
          closures = waiting,
          nested   = NestedClosures(),
          unknowns = called,
          opaque   = external
        )
        // Calls that differ only in scalar arguments are the same.
        val arguments = stage.arguments.zip(args).map { (operand, value) =>
          if operand.typeSpec.exists(scalar) then BorrowValue() else value.supplied
        }
        val tpe   = stage.result.typeSpec
        val name  = result.filter(_ => called.nonEmpty && !tpe.exists(scalar))
        val call  = UnknownCall(name, stage, function, arguments)
        val value = name.fold(BorrowValue())(unknownResult(_, tpe))
        Effect(value, Set(Write.ByCall(call)), unknownCalls = Set(call))
      }

    /** The value of a call to a function that only a caller knows. */
    private def unknownResult(name: String, tpe: Option[Type]): BorrowValue =
      val struct = Option.when(tpe.exists(aggregateWithoutCleanup))(Fact.BorrowedStruct)
      BorrowValue(
        paths    = Set(OwnershipPath(name, Nil)),
        loans    = Set(Loan(BorrowSource.HeldBy(name, HeldPart.Unknown))),
        unknowns = Option.when(tpe.forall(isFunction))(name).toSet,
        open     = (struct.toSet + Fact.FromSlot).map(_ -> name)
      )

    /** True when the callee takes ownership of an argument, or stores it in a new struct. */
    private def keepsArgument(callee: Closure, position: Int): Boolean =
      val lambda = callee.id.lambda
      lambda.params.lift(position).exists(_.consuming) || isConstructor(lambda)

    private def isConstructor(lambda: Lambda): Boolean =
      lambda.body.terms.exists(_.isInstanceOf[DataConstructor])

    /** Paths to the slots of an array, or of the outermost arrays in a struct's fields, with their
      * element types. Scalar slots are left out, because replacing one releases nothing.
      */
    private def slots(tpe: Type, seen: Set[String] = Set.empty): List[(List[Projection], Type)] =
      array(tpe) match

        case Some(found) =>
          Option.unless(scalar(found.element))(List(Projection.Element) -> found.element).toList

        case None =>
          TypeQueries.declaration(tpe, index).toList.flatMap {
            case struct: TypeStruct if !struct.id.exists(seen.contains) =>
              for
                field <- struct.fields.toList
                id <- field.id.toList
                (rest, element) <- slots(field.typeSpec, seen ++ struct.id)
              yield (Projection.Field(id) :: rest) -> element

            case _ => Nil
          }

    /** The slots that a call can reach through its arguments, with their element types. */
    private def suppliedSlots(
      args: List[(Option[Type], BorrowValue)]
    ): List[(OwnershipPath, Type)] =
      for
        (tpe, value) <- args
        (steps, element) <- tpe.toList.flatMap(slots(_))
        path <- value.paths
      yield steps.foldLeft(path)(_.project(_)) -> element

    /** Effects of a call whose body cannot be inspected, because the target is unknown or native.
      * It can replace any slot in its array arguments and call every function in them. A function
      * argument with known targets runs those, with writes to their captures and parameters. All
      * other functions are found by type: one in a struct field or an array slot, or a function
      * argument that can be an unlisted one. Of those, only writes to module and native storage and
      * to arrays that closures own apply. A function that only a caller knows is left to
      * `waitForCaller`. The effect has no value.
      */
    private def uninspected(
      args:  List[(Option[Type], BorrowValue)],
      site:  Term,
      scope: Scope
    ): Effect =
      val callbacks = args.flatMap((_, value) => value.callees).map { target =>
        val effect = invokeUninspected(target, args, site, scope)
        // The callback's own body is checked where the closure is created. Only this call shows
        // which storage the parameters share with its captures.
        def isEndedBorrow(report: BorrowReport): Boolean =
          report.error == OwnershipError.InvalidatedElement

        effect.copy(
          reports    = effect.reports.filter(isEndedBorrow),
          conditions = effect.conditions.filter(condition => isEndedBorrow(condition.report))
        )
      }

      val held     = args.flatMap(heldFunctionTypes(_, _)).distinct
      val stored   = held.flatMap(scope.writesByType.getOrElse(_, Nil))
      val replaced = suppliedSlots(args).map((path, _) => path)
      val writes   = (replaced ++ stored).map(Write.Storage(_)).toSet[Write]
      callbacks.foldLeft(Effect(writes = writes))(_.followedBy(_))

    /** One call that uninspected code makes to a function, with storage from its own arguments. The
      * function can receive the functions that the module passes for its parameters, and others
      * that the module does not show.
      */
    private def invokeUninspected(
      target: Closure,
      args:   List[(Option[Type], BorrowValue)],
      site:   Term,
      scope:  Scope
    ): Effect =
      val inputs = target.id.lambda.params.map { param =>
        // The caller hands over what a consuming parameter receives.
        val value    = if param.consuming then BorrowValue() else nativeValue(args, param.typeSpec)
        val function = parameterType(param).exists(isFunction)
        param.id
          .filter(_ => function)
          .fold(Nil)(suppliedLambdas)
          .map(closure(_, scope))
          .foldLeft(value.copy(opaque = function))(_.union(_))
      }
      invoke(target, inputs, site, scope).copy(value = BorrowValue())

    /** Types of the functions that an argument can hold without naming them as its targets. */
    private def heldFunctionTypes(
      tpe:   Option[Type],
      value: BorrowValue
    ): List[ConcreteTypeKey] =
      tpe.toList
        .filterNot(isFunction(_) && !value.canBeUnlisted)
        .flatMap(TypeQueries.parts(_, index))
        .filter(isFunction)
        .flatMap(ConcreteTypeKey.from(_, index).toOption)

    /** The storage that a call can write to when it runs functions of a type that it holds. Such a
      * function can make a call of the same kind, so repeat until no type gains a write. A write to
      * an argument of the call is within the slots that `uninspected` replaces.
      */
    private lazy val writesByType: WritesByType =
      val functions = for
        (key, lambdas) <- functionsByType.toList
        lambda <- lambdas
      yield key -> Closure(CallableIdentity(lambda), Map.empty)

      @scala.annotation.tailrec
      def complete(known: WritesByType): WritesByType =
        val start = Scope(topLevel, globals = globalValues, writesByType = known)
        // One round uses each summary for all functions. The next one knows more writes.
        val (_, next) = functions.foldLeft((start, Map.empty: WritesByType)) {
          case ((scope, found), (key, target)) =>
            val (effect, after) =
              settled(scope)(invokeUninspected(target, Nil, target.id.lambda, _))
            val writes = effect.storage.filter(path => topLevel.contains(path.ownerId))
            (after, found.updated(key, found.getOrElse(key, Set.empty) ++ writes))
        }
        if next.forall((key, paths) => paths.subsetOf(known.getOrElse(key, Set.empty))) then known
        else complete(next)

      complete(Map.empty)

    /** The functions that the module uses as a value, by type. A function that is only called is
      * left out: a lambda applied where it is written, such as the scope of a binding, and the
      * function behind a name that occurs only as a callee or in a release.
      */
    private lazy val functionsByType: Map[ConcreteTypeKey, List[Lambda]] =

      def collect[A](query: PartialFunction[Term, A]): List[A] =
        bindings.flatMap(binding => TermTraversal.collect(binding.value)(query))

      def occurrences(refs: List[Ref]): Map[String, Int] =
        refs.flatMap(_.resolvedId).groupMapReduce(identity)(_ => 1)(_ + _)

      val callees  = collect { case app: App => app.fn }
      val releases = collect { case release: Destruction => release.operand }
      // A closure that is released is not used as a value for that reason.
      val calls = occurrences(
        (callees ++ releases.flatMap(_.terms)).collect { case ref: Ref => ref }
      )
      val references = occurrences(collect { case ref: Ref => ref })
      val localValues = collect { case App(fn = Lambda(params = List(param)), arg = value) =>
        param.id -> value
      }
      val initializers = bindings.map(binding => binding.id -> binding.value) ++ localValues

      // Every reference is a call or a release when the counts agree.
      val calledByName = for
        (name, value) <- initializers
        id <- name
        if references.getOrElse(id, 0) == calls.getOrElse(id, 0)
        lambda <- ApplicationQueries.lambdaInitializer(value)
      yield lambda
      val calledInPlace = callees.collect { case lambda: Lambda => lambda }
      val onlyCalled    = (calledByName ++ calledInPlace).map(CallableIdentity(_)).toSet

      val functions = for
        lambda <- allLambdas
        if !onlyCalled.contains(CallableIdentity(lambda))
        key <- lambda.typeSpec.flatMap(ConcreteTypeKey.from(_, index).toOption)
      yield key -> lambda
      functions.groupMap(_._1)(_._2)

    /** True when copying a value leaves both copies using the same storage. A raw pointer does not
      * count, because native code is responsible for the storage behind it.
      */
    private def sharesStorage(tpe: Type): Boolean =
      TypeQueries.parts(tpe, index).exists(TypeMemoryQueries.requiresDestruction(_, index))

    /** True when a value has a part that can lead into an array element. A string or a function can
      * lead into any element. An array can be inside one only if `contains` allows it.
      */
    private def leadsIntoElement(
      held:     Type,
      contains: TypeArray => Boolean,
      seen:     Set[String] = Set.empty
    ): Boolean =
      array(held) match
        case Some(inner) => contains(inner)

        case None =>
          TypeQueries.declaration(held, index) match
            case Some(struct: TypeStruct) =>
              !struct.id.exists(seen.contains) && struct.fields.exists { field =>
                leadsIntoElement(field.typeSpec, contains, seen ++ struct.id)
              }
            case _ => sharesStorage(held)

    /** True when the type of an element has an array with the same element type as the given one.
      */
    private def containsArray(element: Type, inner: TypeArray): Boolean =
      def key(tpe: Type): Option[ConcreteTypeKey] = ConcreteTypeKey.from(tpe, index).toOption
      TypeQueries.arrayElements(element, index).exists(key(_) == key(inner.element))

    /** A value that uninspected code can return or pass to a callback: its own storage, or storage
      * that it reaches through an argument. The value can also be part of an array element, so
      * replacing that element ends its use. A value that shares no storage is independent.
      */
    private def nativeValue(
      args: List[(Option[Type], BorrowValue)],
      tpe:  Option[Type]
    ): BorrowValue =
      tpe
        .filter(sharesStorage)
        .fold(BorrowValue()) { held =>
          val shared = args.filter((arg, _) => arg.forall(sharesStorage))
          val paths  = nativeStorage :: shared.flatMap((_, value) => value.paths.toList)
          val elements = suppliedSlots(args).collect {
            case (path, element)
                if TypeMemoryQueries.requiresDestruction(element, index) &&
                  leadsIntoElement(held, containsArray(element, _)) =>
              path
          }
          // The types of arrays in native storage are unknown. A returned array counts as one of
          // them, and not as part of an element.
          val native = Option.when(leadsIntoElement(held, _ => false))(nativeStorage)
          val loans =
            (elements ++ native).map(path => Loan(BorrowSource.Element(path.reachable)))
          val result = BorrowValue(
            paths = paths.map(_.reachable).toSet,
            loans = args.flatMap((_, value) => value.loans).toSet ++ loans,
            facts = Option.when(elements.nonEmpty)(Fact.FromSlot).toSet
          )
          shared.map((_, value) => value.only(Fact.FromSlot)).foldLeft(result)(_.union(_))
        }

    /** Check transfers at a call, then apply the callee's effects in its captured environment. */
    private def invoke(
      target: Closure,
      args:   List[BorrowValue],
      site:   Term,
      scope:  Scope
    ): Effect =

      val lambda = target.id.lambda
      val fillsSlots = IntrinsicBody.operation(lambda).exists { operation =>
        operation == ArrayOp.Literal || operation.writesElement
      }
      val consumed = lambda.params.zip(args).filter((param, _) => param.consuming)
      // A struct without cleanup keeps value semantics in ordinary calls. Its lifetime ends at the
      // slot transfer, including a transfer inside a function reached through this call. Storing a
      // borrowed one is an error, and moves nothing.
      val moved = consumed.collect {
        case (param, value)
            if !passesAggregate(param) || (fillsSlots && !value.has(Fact.BorrowedStruct)) =>
          value
      }
      val stored = if fillsSlots then consumed.map((_, value) => value) else Nil
      val taken = lambda.params
        .zip(args)
        .filter { (param, _) =>
          (param.consuming || isConstructor(lambda)) && parameterType(param).forall(sharesStorage)
        }
        .flatMap((_, value) => value.movesWith)
        .toSet
      val transfers = stored
        .foldLeft(storesOnce(stored, site, scope)) {
          _.reject(site, OwnershipError.BorrowedSink, _, Fact.BorrowedStruct)
        }
        .copy(writes = movedPaths(moved), moves = Move.all(taken, destinations(target, args)))

      // The call reports a borrowed element at its operand. Its cleanup inside the callee would
      // repeat the same mistake at an expression that is correct by itself.
      val consuming = lambda.params.map(_.consuming).padTo(args.size, false)
      val received = args.zip(consuming).map { (value, moves) =>
        if moves then value.withoutElement else value
      }
      val owned = returns.get(target.id).flatMap(_.ownedType).isDefined
      val result = lambda.body.terms match

        case IntrinsicBody(i) =>
          intrinsic(i, ArrayMemory.receiverElement(lambda, index), args, site, scope)

        case List(_: DataConstructor) => Effect()

        case List(_: NativeImpl) =>
          val inputs = lambda.params.map(_.typeSpec).zip(args)
          val value  = if owned then BorrowValue() else nativeValue(inputs, site.typeSpec)
          uninspected(inputs, site, scope).copy(value = value)

        case _ =>
          call(target, received, site, scope).atCall(site, lambda)

      val value =
        // Returning a struct without cleanup copies it. The copy keeps any element loans. A
        // borrowed struct stays an alias of its source, so moving the source also ends the result.
        if site.typeSpec.exists(aggregateWithoutCleanup) &&
          !result.value.has(Fact.BorrowedStruct) &&
          result.value.undecided(Fact.BorrowedStruct).isEmpty
        then result.value.copy(paths = Set.empty, owners = Set.empty)
        // Owned storage starts a fresh lifetime in the caller. Two calls to one factory can
        // return distinct values from the same local binding.
        else if owned then result.value.copy(paths = Set.empty, contents = result.value.movesWith)
        else result.value
      val contents =
        if !site.typeSpec.forall(sharesStorage) then Set.empty
        else
          val created = if value.paths.isEmpty then createdBy(site).toSet else Set.empty
          value.contents ++ created ++ (if storesInResult(lambda) then taken else Set.empty)
      transfers.followedBy(result.copy(value = value.copy(contents = contents)))

    /** True for an array literal or a struct constructor, whose arguments move into the new value.
      */
    private def storesInResult(lambda: Lambda): Boolean =
      isConstructor(lambda) || IntrinsicBody.operation(lambda).contains(ArrayOp.Literal)

    /** The owners that receive what a function without an MML body consumes, except its result. A
      * destructor keeps nothing.
      */
    private def destinations(target: Closure, args: List[BorrowValue]): Set[String] =
      val lambda = target.id.lambda
      lambda.body.terms match

        case IntrinsicBody(i) if i.operation.writesElement =>
          args.headOption.toSet.flatMap(_.movesWith)

        case List(_: NativeImpl) if !isDestructor(target) => Set(OwnerNames.outside)

        case _ => Set.empty

    /** True for the function that releases values of its parameter's type. */
    private def isDestructor(target: Closure): Boolean =
      target.id.lambda.params match
        case List(param) =>
          parameterType(param)
            .flatMap(DestructionTargets.forType(_, index))
            .flatMap(declaredLambda)
            .exists(CallableIdentity(_) == target.id)
        case _ => false

    /** True when every function that an initializer returns has no captures, so slots can share it,
      * or comes from a captured callable that passes the same check, such as a by-name operand. A
      * captured callable without a known target is accepted, because an MML function cannot return
      * a closure that it borrows, and each call checks the callable it supplies. False for a known
      * closure with captures: each slot needs its own.
      *
      * Closures that share their captures can supply each other. A callable that is already being
      * checked adds no function of its own, so it passes, and the others decide.
      *
      * @param active
      *   The callables being checked.
      */
    private def suppliesFunction(
      target: Closure,
      active: Set[CallableIdentity] = Set.empty
    ): Boolean =
      val body    = target.id.lambda.body
      val current = active + target.id

      val supplier = for
        app <- body.terms.collectFirst { case app: App => app }
        callee <- ApplicationQueries.applicationNodes(app)._1.some.collect { case ref: Ref => ref }
        id <- callee.resolvedId
        captured <- target.captures.get(id)
      yield captured.callees

      values.provenLambdas(body) match

        case Some(lambdas) => lambdas.forall(_.captures.isEmpty)

        case None =>
          supplier.exists(_.forall(next => current(next.id) || suppliesFunction(next, current)))

    /** Storage that a move ends. The path of a native result can name any native storage, so moving
      * one leaves the others usable.
      */
    private def movedPaths(values: List[BorrowValue]): Set[Write] =
      values
        .flatMap(_.paths)
        .filterNot(_.ownerId == OwnerNames.native)
        .map(Write.Storage(_))
        .toSet

    /** Module storage and native storage, which a function can reach without an argument. */
    private def global(ownerId: String): Boolean =
      ownerId == OwnerNames.native || index.lookup(ownerId).exists(_.isInstanceOf[Bnd])

    /** Checks that no struct fills two slots of one array. Each value moves before the next one. */
    private def storesOnce(stored: List[BorrowValue], site: Term, scope: Scope): Effect =
      val (result, _) = stored.foldLeft((Effect(), Set.empty[Loan])) {
        case ((checked, earlier), value) =>
          val moved = value.owners.map(_.source).collect[Write] { case BorrowSource.Element(path) =>
            Write.Storage(path)
          }
          val ended = BorrowValue(owners = earlier).after(moved, scope.owners)
          (checked.checkUse(site, ended), earlier ++ value.handedOver.owners)
      }
      result

    /** Effects of an array operation on its receiver, the first argument. Reading a non-scalar
      * element starts a loan. An update writes the slot, then destroys the old element. Replacing a
      * scalar releases nothing, so it has no effect here. Clone and destruction run the element's
      * own operation. Init checks that its second argument supplies an independent value for each
      * slot.
      */
    private def intrinsic(
      i:       IntrinsicImpl,
      element: Option[Type],
      args:    List[BorrowValue],
      site:    Term,
      scope:   Scope
    ): Effect =
      val receiver = args.headOption.getOrElse(BorrowValue())
      val slot     = receiver.project(Projection.Element)

      i.operation match

        case ArrayOp.Get | ArrayOp.UnsafeGet if !site.typeSpec.exists(scalar) =>
          val loans = slot.paths.map(path => Loan(BorrowSource.Element(path)))
          Effect(slot.copy(loans = slot.loans ++ loans).withFact(Fact.FromSlot, true))

        case ArrayOp.Set | ArrayOp.UnsafeSet if element.exists(scalar) => Effect()

        case ArrayOp.Set | ArrayOp.UnsafeSet =>
          Effect(writes = slot.paths.map(Write.Storage(_)))
            .followedBy(elementEffect(i, slot, site, scope))

        case ArrayOp.Clone | ArrayOp.Destroy => elementEffect(i, slot, site, scope)

        case ArrayOp.Init =>
          // The initializer must remain callable after each invocation. Except for functions
          // without captures, every non-scalar slot needs an independent owned result, including
          // structs that require no cleanup.
          val callback = args.lift(1).getOrElse(BorrowValue())
          val element  = site.typeSpec.flatMap(array).map(_.element)
          val targets  = callback.callees
          // A function without captures has no environment to release, so slots can share it.
          val sharesFunction = targets.nonEmpty && !callback.opaque &&
            targets.forall(suppliesFunction(_)) && element
              .flatMap(TypeQueries.canonical(_, index))
              .exists(_.isInstanceOf[TypeFn])
          val invalidContract = targets.exists { target =>
            target.id.lambda.meta.exists(_.transferredCaptures.nonEmpty) ||
            (!sharesFunction &&
              element.exists(TypeMemoryQueries.requiresDestruction(_, index)) &&
              returns.get(target.id).flatMap(_.ownedType).isEmpty)
          }

          val invocation = targets
            .map(invoke(_, List(BorrowValue()), site, scope))
            .reduceOption(_.alternative(_))
            .getOrElse(Effect())

          val capturedPaths = targets.flatMap(_.captures.values.flatMap(_.paths)).toSet
          val result        = invocation.value
          val reused = result.has(Fact.BorrowedStruct) || result.paths.exists { path =>
            capturedPaths.exists(path.atOrBelow) ||
            index.lookup(path.ownerId).exists(_.isInstanceOf[Bnd])
          }
          val captured   = callback.handedOver.after(invocation.writes, scope.owners)
          val changes    = BorrowReport(site, OwnershipError.InvalidArrayInitializer)
          val needsOwner = element.exists(!scalar(_))

          // Keep the callback's effects. The expression returns the new array, so the
          // element's paths and loans stop here.
          val effects = invocation.copy(value = BorrowValue())
          // A callback that uses a function of the caller is checked when the caller supplies it.
          if callback.awaited.nonEmpty then effects
          else
            effects
              .checkLoans(changes, captured.loans ++ captured.owners)
              .reject(
                site,
                OwnershipError.InvalidArrayInitializer,
                invalidContract || result.has(Fact.BorrowsElement) ||
                  (needsOwner && !sharesFunction && (targets.isEmpty || callback.opaque || reused))
              )

        // Scalar elements are copied. A literal's transfers are checked at its call.
        case ArrayOp.Get | ArrayOp.UnsafeGet | ArrayOp.Length | ArrayOp.Empty | ArrayOp.Literal =>
          Effect()

    /** Applies the element's Clone member or destructor and discards its result. Clone borrows the
      * source element for the call. Destruction consumes a displaced or released value, so it
      * starts no loan on the slot.
      */
    private def elementEffect(
      i:     IntrinsicImpl,
      slot:  BorrowValue,
      site:  Term,
      scope: Scope
    ): Effect =
      i.elementHelper.flatMap(declaredLambda).fold(Effect()) { lambda =>
        val loans =
          if i.operation == ArrayOp.Clone then
            slot.paths.map(path => Loan(BorrowSource.Element(path)))
          else Set.empty[Loan]
        invoke(
          Closure(CallableIdentity(lambda), Map.empty),
          List(slot.copy(loans = loans)),
          site,
          scope
        ).copy(value = BorrowValue())
      }
