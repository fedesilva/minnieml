package mml.mmlclib.semantic

import cats.data.{NonEmptyList, State}
import cats.implicits.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{ApplicationQueries, DeclarationQueries, IntrinsicBody, TypeQueries}
import mml.mmlclib.compiler.CompilerState
import mml.mmlclib.errors.{CompilationError, DiagnosticId, DiagnosticRelation, DiagnosticStore}
import mml.mmlclib.semantic.stdlib.{standardIntNegationId, stdlibTypeId}

import scala.annotation.tailrec

object TypeChecker:

  /** Check definitions in dependency order while retaining diagnostics in emission order. */
  def rewriteModule(state: CompilerState): CompilerState =
    val checking = for
      _ <- nativeOrIntrinsicParameterErrors(state.module).traverse_(error => report(error))
      signatures <- state.module.members.traverse(lowerSignature)
      members           = signatures.map(_._1)
      parameterFailures = signatures.flatMap(_._2).toMap
      module = state.module.copy(
        members = members,
        resolvables = members.foldLeft(state.module.resolvables) {
          case (index, binding: Bnd) => index.updated(binding)
          case (index, _) => index
        }
      )
      topLevelIds = members.collect { case binding: Bnd => binding.id }.flatten.toSet
      dependencies = members.collect {
        case binding: Bnd if binding.id.isDefined =>
          binding.id.get -> collectMemberDeps(
            binding,
            topLevelIds,
            state.protocols,
            module.resolvables
          )
      }.toMap
      ordered = topologicalOrder(members, dependencies, topLevelIds)
      initial = ModuleCheckingState(
        module,
        Set.empty,
        DiagnosticCauses.fromModule(module),
        ValueAvailability.fromModule(module.copy(members = Nil))
      )
      checked <- ordered.foldM(initial) { (current, member) =>
        member match
          case binding: Bnd =>
            val context = CheckContext(
              current.module,
              state.protocols,
              Map.empty,
              current.causes,
              current.availability,
              DeclarationQueries.sourceName(binding)
            )
            checkBinding(binding, context, parameterFailures).map(current.withChecked)
          case _ => current.pure[Check]
      }
    yield checked.module

    val (diagnostics, module) = checking.run(state.diagnostics).value
    val checked               = state.copy(diagnostics = diagnostics).withModule(module)
    validateIntegerRanges(validateResolvedReferences(checked))

  private val phaseName          = "mml.mmlclib.semantic.TypeChecker"
  private val statementParamName = "__stmt"
  private type Check[A] = State[DiagnosticStore, A]

  /** Callee failures are wrapped only where the enclosing syntax accepts an arbitrary term. */
  private case class Checked[+A](value: A, roots: Vector[DiagnosticId] = Vector.empty)

  /** The lexical checking environment. Parameters and local templates use binding IDs so a
    * shadowing declaration cannot hide the inferred type of a resolved outer reference.
    */
  private case class CheckContext(
    module:            Module,
    protocols:         ProtocolRegistry,
    params:            Map[String, FnParam],
    causes:            DiagnosticCauses,
    availability:      ValueAvailability,
    bindingName:       String,
    recursiveBinding:  Option[Bnd]                   = None,
    enclosingFailure:  Vector[DiagnosticId]          = Vector.empty,
    requirements:      List[TypeVariableConstraints] = Nil,
    functionTemplates: Map[String, Lambda]           = Map.empty
  ):

    def knownRootsOf(term: Term): Vector[DiagnosticId] = causes.knownRootsOf(term)

    def provenRootsOf(term: Term): Vector[DiagnosticId] = causes.provenRootsOf(term)

    def independent: CheckContext = copy(enclosingFailure = Vector.empty)

    def parameter(ref: Ref): Option[FnParam] = ref.resolvedId.flatMap(params.get)

    def withParameters(inputs: List[FnParam]): CheckContext =
      copy(params = params ++ inputs.flatMap(p => p.id.map(_ -> p)))

    def withBinding(param: FnParam, value: Expr): CheckContext =
      withParameters(List(param)).copy(
        causes       = causes.withBinding(param, value),
        availability = availability.withBinding(param, value)
      )

  private case class ModuleCheckingState(
    module:       Module,
    checkedIds:   Set[String],
    causes:       DiagnosticCauses,
    availability: ValueAvailability
  ):

    def withChecked(binding: Bnd): ModuleCheckingState =
      val updated = module.copy(
        members = module.members.map {
          case original: Bnd if original.id == binding.id => binding
          case other => other
        },
        resolvables = module.resolvables.updated(binding)
      )
      val ids = checkedIds ++ binding.id
      val checkedModule = updated.copy(members = updated.members.filter {
        case member: Bnd => member.id.exists(ids)
        case _ => false
      })
      copy(
        module       = updated,
        checkedIds   = ids,
        causes       = causes.updatedModule(updated, binding),
        availability = availability.updatedModule(checkedModule, binding)
      )

  private def report(
    error: TypeError,
    roots: Vector[DiagnosticId] = Vector.empty
  ): Check[Vector[DiagnosticId]] =
    DiagnosticStore.report(SemanticError.TypeCheckingError(error), roots)

  private def reportAll(errors: List[TypeError]): Check[Vector[DiagnosticId]] =
    errors.traverse(report(_)).map(_.flatten.toVector.distinct)

  /** The diagnostic payload stays intact while the failed result cannot supply a value. */
  private def invalidResult(term: Term, roots: Vector[DiagnosticId]): Term =
    if roots.isEmpty then term
    else
      term match
        case invalid: InvalidExpression =>
          invalid.copy(causes = (invalid.causes ++ roots).distinct)
        case other =>
          InvalidExpression(
            source       = other.source,
            originalExpr = Expr(other.source, List(other), typeSpec = other.typeSpec),
            typeSpec     = other.typeSpec,
            typeAsc      = other.typeAsc,
            causes       = roots.distinct
          )

  private def invalidExpr(expr: Expr, roots: Vector[DiagnosticId]): Expr =
    if roots.isEmpty then expr
    else
      expr.terms match
        case List(invalid: InvalidExpression) =>
          expr.copy(terms = List(invalidResult(invalid, roots)))
        case _ =>
          expr.copy(terms =
            List(
              InvalidExpression(
                expr.source,
                expr,
                typeSpec = expr.typeSpec,
                typeAsc  = expr.typeAsc,
                causes   = roots.distinct
              )
            )
          )

  private def failedType(tpe: Type, context: CheckContext): Boolean =
    context.causes.knownRootsOfType(tpe).nonEmpty ||
      context.availability.containsInvalidType(tpe)

  /** Structural facts for the checked prefix of a call. Each additional argument extends them once,
    * except that a directly applied lambda replaces its callee's evidence. Rewalking all prior
    * calls also revisits every remaining function signature, which makes an n-element literal take
    * cubic time to check.
    */
  private case class ApplicationPrefix(
    checked:   Checked[Callee],
    available: Boolean,
    evidence:  CauseEvidence
  ):
    def roots: Vector[DiagnosticId] =
      if checked.roots.nonEmpty then checked.roots else evidence.provenRoots

    def append(app: Checked[App], context: CheckContext): ApplicationPrefix =
      ApplicationPrefix(
        app,
        context.availability.applicationAvailable(app.value, available),
        context.causes.applicationEvidence(app.value, evidence)
      )

  private def startApplication(root: Checked[Callee], context: CheckContext): ApplicationPrefix =
    ApplicationPrefix(
      root,
      context.availability.isAvailable(root.value),
      context.causes.evidenceOf(root.value)
    )

  /** Constraints and lexical aliases are keyed by resolved binding identity. */
  private case class LambdaInferenceState(
    inferred:   Map[String, Type],
    aliases:    Map[String, String],
    conflicted: Set[String],
    errors:     Vector[TypeError]
  )

  private case class LambdaInferenceResult(
    inferred: Map[String, Type],
    errors:   Vector[TypeError]
  )

  private def normalizeBindingName(name: String): String =
    if name == statementParamName then "statement" else name

  @tailrec
  private def resolveAlias(id: String, aliases: Map[String, String]): String =
    aliases.get(id) match
      case Some(next) if next != id => resolveAlias(next, aliases)
      case _ => id

  private def bareRef(expr: Expr): Option[Ref] =
    singleCallee(expr).collect { case ref: Ref => ref }

  @tailrec
  private def singleCallee(expr: Expr): Option[Callee] =
    expr.terms match
      case List(callee: Callee) => callee.some
      case List(group: TermGroup) => singleCallee(group.inner)
      case List(inner: Expr) => singleCallee(inner)
      case _ => None

  private def trackedParamId(
    ref:        Ref,
    aliases:    Map[String, String],
    trackedIds: Set[String]
  ): Option[String] =
    ref.resolvedId.map(resolveAlias(_, aliases)).filter(trackedIds.contains)

  private def recordLambdaParamInference(
    paramId:      String,
    inferredType: Type,
    state:        LambdaInferenceState,
    tracked:      Map[String, FnParam],
    module:       Module
  ): LambdaInferenceState =
    if state.conflicted.contains(paramId) then state
    else
      state.inferred.get(paramId) match
        case None =>
          state.copy(inferred = state.inferred + (paramId -> inferredType))
        case Some(existingType) if areTypesCompatible(existingType, inferredType, module) =>
          state
        case Some(existingType) =>
          val error =
            TypeError.ConflictingLambdaParamInference(
              tracked(paramId),
              existingType,
              inferredType,
              phaseName
            )
          state.copy(
            conflicted = state.conflicted + paramId,
            errors     = state.errors :+ error
          )

  private def recordInferenceFromExpr(
    expr:    Expr,
    argType: Type,
    state:   LambdaInferenceState,
    tracked: Map[String, FnParam],
    module:  Module
  ): LambdaInferenceState =
    bareRef(expr)
      .flatMap(trackedParamId(_, state.aliases, tracked.keySet))
      .map(recordLambdaParamInference(_, argType, state, tracked, module))
      .getOrElse(state)

  private def isSimpleLetBinding(lambda: Lambda, app: App): Boolean =
    lambda.source == app.source &&
      (lambda.params match
        case List(param) =>
          param.name != statementParamName &&
          param.typeAsc.isEmpty &&
          param.typeSpec.isEmpty
        case _ => false)

  private def inferParamTypesFromBody(
    params:  List[FnParam],
    body:    Expr,
    context: CheckContext
  ): LambdaInferenceResult =
    val module  = context.module
    val tracked = params.flatMap(param => param.id.map(_ -> param)).toMap

    def referenceType(ref: Ref, state: LambdaInferenceState): Option[Type] =
      trackedParamId(ref, state.aliases, tracked.keySet)
        .flatMap(state.inferred.get)
        .orElse(
          context
            .parameter(ref)
            .flatMap(param => param.typeSpec.orElse(param.typeAsc))
        )
        .orElse(resolveRefType(ref, module))
        .orElse(ref.typeSpec)

    def argumentType(argument: Expr, state: LambdaInferenceState): Option[Type] =
      val direct = argument.typeAsc.orElse(argument.typeSpec).orElse {
        argument.terms match
          case List(lambda: Lambda) => lambda.typeSpec
          case List(term) => term.typeAsc.orElse(term.typeSpec)
          case _ => None
      }
      bareRef(argument)
        .flatMap(referenceType(_, state))
        .orElse(direct)
        .filterNot(failedType(_, context))

    // Each viable declaration contributes parameter types in the order of the written operands.
    // Drop constructor operands supplied by its type-prefix reading so an occurrence of a lambda
    // parameter has the same position in every list. An unresolved candidate prevents inference.
    def parameterLists(
      ref:          Ref,
      applications: List[App],
      state:        LambdaInferenceState,
      template:     Option[Lambda]
    ): List[List[Type]] =
      if !needsProtocolSelection(ref, module.resolvables) then
        referenceType(ref, state).flatMap(extractTypeFn(_, module)).toList.flatMap { signature =>
          val inputs = signature.paramTypes.toList
          ref.explicitTypeArgs match

            case None => List(inputs)

            case Some(types) =>
              // A complete type prefix can determine the input before the operand has a type.
              val resolved = for
                lambda <- template
                if !types.exists(failedType(_, context))
                subst <- GenericInference
                  .infer(signature, lambda.typeParams, Nil, None, Some(types), module.resolvables)
                  .toOption
              yield inputs.map(TypeSubstitution(_, subst))
              resolved.toList
        }
      else
        val viable = eligibleCandidates(ref, context).toOption
          .flatMap { candidates =>
            callableReadings(ref, candidates).traverse { reading =>
              val apps  = reading.constructors ++ applications
              val known = apps.map(app => argumentType(app.arg, state))
              val evidence = ProtocolSelection.matchSignatures(
                reading.choices,
                apps.zip(known).map { (app, tpe) =>
                  ProtocolSelection.ApplicationEvidence(
                    tpe,
                    calleeAscriptions(app).filterNot(failedType(_, context)),
                    app.arg.source
                  )
                },
                None,
                module.resolvables,
                explicitTypes = reading.ref.explicitTypeArgs
              )
              Option.unless(
                evidence.exists(_.evidence == ProtocolSelection.SignatureEvidence.Unknown)
              ) {
                val ordinary = reading.choices.declarationIds ++ evidence
                  .filter(_.memberCall.isEmpty)
                  .flatMap(_.implementationIds)
                val declarations = ordinary.distinct.flatMap { id =>
                  module.resolvables
                    .lookup(id)
                    .collect { case value: Typeable => value }
                    .flatMap(value => value.typeSpec.orElse(value.typeAsc))
                    .flatMap(extractTypeFn(_, module))
                }
                val members = evidence
                  .filter(_.implementationIds.nonEmpty)
                  .flatMap(_.memberCall.map(_.callable))
                (declarations ++ members).map(_.paramTypes.toList).collect {
                  case inputs if known.zip(inputs).forall { (actual, expected) =>
                        actual.forall(areTypesCompatible(expected, _, module))
                      } =>
                    inputs.drop(reading.constructors.size)
                }
              }
            }
          }
        viable.fold(List.empty[List[Type]])(_.flatten)

    def walkAppFn(
      fn:    Callee,
      state: LambdaInferenceState
    ): LambdaInferenceState =
      fn match
        case _:   Ref => state
        case app: App => walkApp(app, state)
        case _:   Lambda => state

    def walkExpr(expr: Expr, state: LambdaInferenceState): LambdaInferenceState =
      expr.terms.foldLeft(state)(walkTerm)

    def walkTerm(state: LambdaInferenceState, term: Term): LambdaInferenceState =
      term match
        case app:  App => walkApp(app, state)
        case cond: Cond =>
          walkExpr(cond.ifFalse, walkExpr(cond.ifTrue, walkExpr(cond.cond, state)))
        case group: TermGroup =>
          walkExpr(group.inner, state)
        case tuple: Tuple =>
          tuple.elements.toList.foldLeft(state) { (acc, elem) =>
            walkExpr(elem, acc)
          }
        case ref: Ref =>
          ref.qualifier match
            case Some(qualifier) => walkTerm(state, qualifier)
            case None => state
        case _: Lambda =>
          state
        case nested: Expr =>
          walkExpr(nested, state)
        case invalid: InvalidExpression =>
          walkExpr(invalid.originalExpr, state)
        case _ =>
          state

    def walkApp(app: App, state: LambdaInferenceState): LambdaInferenceState =
      ApplicationQueries.applicationNodes(app) match

        case (ref: Ref, applications) =>
          val template = functionTemplate(ref, context)
          if template.flatMap(IntrinsicBody.operation).contains(ArrayOp.Literal) then
            // The constructor's own element variable cannot determine a parameter type. Walk
            // each element once for evidence from nested calls, without revisiting prefixes.
            applications.foldLeft(state)((current, item) => walkExpr(item.arg, current))
          else
            val signatures = parameterLists(ref, applications, state, template)
            val binders    = template.toList.flatMap(_.typeParams.flatMap(_.resolvedId)).toSet
            val inferred = applications.zipWithIndex.foldLeft(state) {
              case (current, (application, position)) =>
                val possible = signatures.flatMap(_.lift(position))
                possible.headOption
                  .filter { expected =>
                    possible.size == signatures.size && solved(expected, binders) &&
                    possible.forall(areTypesCompatible(expected, _, module))
                  }
                  .fold(current) { expected =>
                    recordInferenceFromExpr(application.arg, expected, current, tracked, module)
                  }
            }
            walkOperands(app, inferred)

        case _ => walkOperands(app, state)

    def walkOperands(app: App, state: LambdaInferenceState): LambdaInferenceState =
      app.fn match
        case lambda: Lambda if isSimpleLetBinding(lambda, app) =>
          val afterArg = walkExpr(app.arg, state)
          val alias = for
            bindingId <- lambda.params.head.id
            targetId <- bareRef(app.arg)
              .flatMap(trackedParamId(_, afterArg.aliases, tracked.keySet))
          yield bindingId -> targetId

          val afterBody = walkExpr(lambda.body, afterArg.copy(aliases = afterArg.aliases ++ alias))
          afterBody.copy(aliases = afterArg.aliases)

        case _ =>
          walkExpr(app.arg, walkAppFn(app.fn, state))

    val initialState = LambdaInferenceState(Map.empty, Map.empty, Set.empty, Vector.empty)
    val finalState   = walkExpr(body, initialState)
    val missingErrors =
      params
        .filterNot { param =>
          param.id.exists { id =>
            finalState.inferred.contains(id) || finalState.conflicted.contains(id)
          }
        }
        .toVector
        .map(param => TypeError.UninferrableLambdaParam(param, phaseName))

    LambdaInferenceResult(
      finalState.inferred,
      finalState.errors ++ missingErrors
    )

  /** Include references retained inside failed payloads in dependency ordering. */
  private def collectMemberDeps(
    member:      Member,
    topLevelIds: Set[String],
    protocols:   ProtocolRegistry,
    index:       ResolvablesIndex
  ): Set[String] =
    member match
      case binding: Bnd =>
        val referenced = TermTraversal
          .collect(binding.value) { case ref: Ref =>
            val ids = (ref.resolvedId.toList ++ ref.candidateIds).distinct
            ids.flatMap { id =>
              index.lookup(id) match
                case Some(_: ProtocolSignature) =>
                  protocols
                    .signatureCandidates(id, index)
                    .toOption
                    .toList
                    .flatMap(_.implementations.flatMap(_.binding.id))
                case _ => List(id)
            }
          }
          .flatten
          .toSet
        (referenced intersect topLevelIds) -- binding.id
      case _ => Set.empty

  /** Check callees before callers; unresolved cycles retain their source order. */
  private def topologicalOrder(
    members:      List[Member],
    deps:         Map[String, Set[String]],
    needsReorder: Set[String]
  ): List[Member] =
    val ids = members.collect {
      case binding: Bnd if binding.id.exists(needsReorder) => binding.id.get
    }
    val allDependencies =
      ids.map(id => id -> deps.getOrElse(id, Set.empty).intersect(needsReorder)).toMap
    val annotated = members
      .collect {
        case binding: Bnd if binding.typeSpec.isDefined => binding.id
      }
      .flatten
      .toSet

    def reaches(from: String, target: String): Boolean =
      @tailrec
      def visit(pending: List[String], visited: Set[String]): Boolean = pending match
        case Nil => false
        case id :: _ if id == target => true
        case id :: rest if visited.contains(id) => visit(rest, visited)
        case id :: rest =>
          visit(allDependencies.getOrElse(id, Set.empty).toList ++ rest, visited + id)
      visit(List(from), Set.empty)

    // A declared callable signature breaks an inference cycle, but not an acyclic dependency.
    val dependencies = allDependencies.map { (id, targets) =>
      id -> targets.filterNot(target => annotated.contains(target) && reaches(target, id))
    }
    val dependants = ids.foldLeft(Map.empty[String, List[String]]) { (current, id) =>
      dependencies(id).foldLeft(current) { (index, dependency) =>
        index.updated(dependency, index.getOrElse(dependency, Nil) :+ id)
      }
    }
    val initialCounts = dependencies.view.mapValues(_.size).toMap

    @tailrec
    def order(
      ready:  List[String],
      counts: Map[String, Int],
      sorted: Vector[String]
    ): Vector[String] = ready match
      case Nil => sorted
      case id :: rest =>
        val (remaining, newlyReady) = dependants
          .getOrElse(id, Nil)
          .foldLeft(
            (counts, List.empty[String])
          ) { case ((current, next), dependant) =>
            val count = current(dependant) - 1
            (current.updated(dependant, count), if count == 0 then next :+ dependant else next)
          }
        order(rest ++ newlyReady, remaining, sorted :+ id)

    val sorted = order(ids.filter(initialCounts(_) == 0), initialCounts, Vector.empty)
    val allIds = sorted.toList ++ ids.filterNot(sorted.toSet)
    val byId   = members.collect { case binding: Bnd => binding.id.map(_ -> binding) }.flatten.toMap
    members
      .foldLeft((allIds, List.empty[Member])) { case ((remaining, result), member) =>
        member match
          case binding: Bnd if binding.id.exists(needsReorder) =>
            remaining match
              case id :: rest => (rest, result :+ byId(id))
              case Nil => (Nil, result :+ member)
          case _ => (remaining, result :+ member)
      }
      ._2

  /** Successful executable definitions contain only concrete selections before callable lowering.
    */
  private def validateResolvedReferences(state: CompilerState): CompilerState =
    if state.hasErrors then state
    else
      val index = state.module.resolvables
      val unresolved =
        state.module.members.collect { case binding: Bnd => binding }.flatMap { binding =>
          TermTraversal.collect(binding.value) {
            case ref: Ref if needsProtocolSelection(ref, index) && ref.protocolType.isEmpty =>
              SemanticError.ProtocolErrorFound(
                ProtocolError.InsufficientTypeInformation(ref),
                phaseName
              )
          }
        }
      state.addErrors(unresolved)

  /** The parser retains MinInt's positive magnitude until the concrete negation is selected. */
  private def finalizeIntegerLiteral(checked: Checked[Callee]): Term =
    @tailrec
    def magnitude(term: Term): Option[LiteralInt] = term match
      case literal:    LiteralInt if literal.value == 2147483648L => literal.some
      case expression: Expr =>
        expression.terms match
          case List(inner) => magnitude(inner)
          case _ => None
      case _ => None

    checked.value match
      case application: App if checked.roots.isEmpty =>
        application.fn match
          case ref: Ref if ref.resolvedId.contains(standardIntNegationId) =>
            magnitude(application.arg).fold[Term](application) { literal =>
              literal.copy(
                source   = application.source,
                value    = Int.MinValue.toLong,
                typeSpec = application.typeSpec,
                typeAsc  = application.typeAsc.orElse(literal.typeAsc)
              )
            }
          case _ => application
      case other => other

  /** Every remaining magnitude must fit Int32, including operands retained in failed expressions.
    */
  private def validateIntegerRanges(state: CompilerState): CompilerState =
    val errors = state.module.members.collect { case binding: Bnd => binding }.flatMap { binding =>
      TermTraversal.collect(binding.value) {
        case literal: LiteralInt if literal.value < Int.MinValue || literal.value > Int.MaxValue =>
          SemanticError.InvalidExpression(
            Expr(literal.source, List(literal)),
            ExpressionProblem.IntegerOutOfRange,
            phaseName
          )
      }
    }
    state.addErrors(errors)

  private def lowerSignature(
    member: Member
  ): Check[(Member, List[(String, Vector[DiagnosticId])])] = member match
    case binding: Bnd if binding.meta.isDefined =>
      val errors = validateMandatoryAscriptions(binding)
      for failures <- errors.traverse { error =>
          report(error).map { roots =>
            val parameter = error match
              case TypeError.MissingParameterType(param, _, _) => param.id
              case TypeError.MissingOperatorParameterType(param, _, _) => param.id
              case _ => None
            parameter.map(_ -> roots)
          }
        }
      yield
        val lowered = binding.value.terms match
          case (lambda: Lambda) :: rest =>
            val params     = lambda.params.map(param => param.copy(typeSpec = param.typeAsc))
            val returnType = lambda.typeAsc.orElse(binding.typeAsc)
            val signature = returnType
              .flatMap(buildFunctionTypeSpec(binding.source, params, _))
              .map(quantify(lambda, _))
            binding.copy(
              value = binding.value
                .copy(terms = lambda.copy(params = params, typeSpec = signature) :: rest),
              typeSpec = signature
            )
          case _ => binding
        (lowered, failures.flatten)
    case other => (other, Nil).pure[Check]

  private def withParameterFailure(
    context:   CheckContext,
    parameter: FnParam,
    roots:     Vector[DiagnosticId]
  ): CheckContext =
    val payload = Expr(parameter.source, Nil, typeSpec = parameter.typeSpec)
    context.withBinding(parameter, invalidExpr(payload, roots))

  private def checkBinding(
    binding:           Bnd,
    context:           CheckContext,
    parameterFailures: Map[String, Vector[DiagnosticId]]
  ): Check[Bnd] =
    binding.value.terms match
      case (lambda: Lambda) :: rest if binding.meta.isDefined =>
        val declaredReturn = lambda.typeAsc.orElse(binding.typeAsc)
        val parameterContext = context
          .withParameters(lambda.params)
          .copy(
            recursiveBinding = Option.when(declaredReturn.isEmpty)(binding),
            requirements     = context.requirements ++ lambda.constraints
          )
        val bodyContext = lambda.params.foldLeft(parameterContext) { (current, param) =>
          param.id.flatMap(parameterFailures.get) match
            case Some(roots) => withParameterFailure(current, param, roots)
            case None => current
        }
        for
          body <- checkExpr(lambda.body, bodyContext, declaredReturn)
          checkedBody <-
            if DeclarationQueries.hasNativeOrIntrinsicBody(lambda.body) then body.pure[Check]
            else
              validateExpectedResult(
                body,
                declaredReturn,
                binding,
                bodyContext,
                context.bindingName.some
              )
        yield
          val returnType = declaredReturn.orElse(checkedBody.typeSpec)
          val signature = returnType
            .flatMap(
              buildFunctionTypeSpec(binding.source, lambda.params, _)
            )
            .map(quantify(lambda, _))
          val updatedLambda = lambda.copy(body = checkedBody, typeSpec = signature)
          binding.copy(
            value    = binding.value.copy(terms = updatedLambda :: rest),
            typeSpec = signature
          )
      case _ =>
        for
          value <- checkExpr(binding.value, context, binding.typeAsc)
          checked <- validateExpectedResult(value, binding.typeAsc, binding, context)
        yield binding.copy(value = checked, typeSpec = checked.typeSpec)

  /** Ascriptions consume a usable result; retained partial types cannot prove a mismatch. */
  private def validateExpectedResult(
    value:    Expr,
    expected: Option[Type],
    owner:    Typeable,
    context:  CheckContext,
    label:    Option[String] = None
  ): Check[Expr] =
    if !context.availability.isAvailable(value) &&
      !DeclarationQueries.hasNativeOrIntrinsicBody(value)
    then
      report(TypeError.UnresolvableType(owner, None, phaseName), context.provenRootsOf(value))
        .map(invalidExpr(value, _))
    else
      (expected, value.typeSpec) match
        case (Some(wanted), Some(actual))
            if !failedType(wanted, context) &&
              !areTypesCompatible(wanted, actual, context.module) =>
          report(
            TypeError.TypeMismatch(owner, wanted, actual, phaseName, label)
          ).map(invalidExpr(value, _))
        case (Some(wanted), _) if failedType(wanted, context) =>
          report(
            TypeError.UnresolvableType(owner, None, phaseName),
            context.causes.provenRootsOfType(wanted)
          ).map(invalidExpr(value, _))
        case _ => value.pure[Check]

  /** Retain typed operands and the local wrappers that identify failed results. */
  private def checkExpr(
    expr:         Expr,
    context:      CheckContext,
    expectedType: Option[Type],
    localUses:    => List[ProtocolSelection.UseEvidence] = Nil
  ): Check[Expr] =
    // An expression with an undefined name keeps its terms side by side. A generic function among
    // them is not applied, and the undefined name is the reason that its type is unknown.
    val failures =
      if expr.terms.size > 1 then expr.terms.flatMap(context.knownRootsOf).distinct.toVector
      else Vector.empty
    def unapplied(term: Term): Boolean = term match
      case ref: Ref =>
        failures.nonEmpty && ref.explicitTypeArgs.isEmpty && functionTemplate(ref, context)
          .exists(_.typeParams.nonEmpty)
      case _ => false

    expr.terms.zipWithIndex
      .traverse { (term, index) =>
        val expected =
          if index == expr.terms.size - 1 then expr.typeAsc.orElse(expectedType) else None
        for
          checked <-
            if unapplied(term) then invalidResult(term, failures).pure[Check]
            else checkTerm(term, context, expected, localUses)
          validated <- validateTermAscription(checked, context)
        yield validated
      }
      .map { terms =>
        expr.copy(terms = terms, typeSpec = terms.lastOption.flatMap(_.typeSpec))
      }

  private def validateTermAscription(term: Term, context: CheckContext): Check[Term] =
    term.typeAsc match
      case None => term.pure[Check]
      case Some(ascribed) if failedType(ascribed, context) =>
        report(
          TypeError.UnresolvableType(term, None, phaseName),
          context.causes.provenRootsOfType(ascribed)
        ).map(invalidResult(term, _))
      case Some(_) if !context.availability.isAvailable(term) => term.pure[Check]
      case Some(_) =>
        reportAll(validateTypeAscription(term, context.module)).map(invalidResult(term, _))

  private def checkTerm(
    term:         Term,
    context:      CheckContext,
    expectedType: Option[Type],
    localUses:    => List[ProtocolSelection.UseEvidence] = Nil
  ): Check[Term] = term match

    case callee: Callee =>
      val expected = callee match
        case _: Lambda => expectedType
        case _ => callee.typeAsc.orElse(expectedType)
      checkCallee(callee, context, expected, localUses)
        .map(checked => invalidResult(finalizeIntegerLiteral(checked), checked.roots))

    case cond: Cond => checkConditional(cond, context, expectedType)

    case group: TermGroup =>
      checkExpr(group.inner, context, expectedType, localUses).map(inner =>
        group.copy(inner = inner)
      )

    case nested: Expr => checkExpr(nested, context, expectedType, localUses).widen

    case tuple: Tuple =>
      val expectedElements = expectedType
        .flatMap(TypeQueries.canonical(_, context.module.resolvables))
        .collect { case expected: TypeTuple => expected.elements }
        .getOrElse(Nil)
      tuple.elements.zipWithIndex
        .traverse { (element, index) =>
          checkExpr(element, context.independent, expectedElements.lift(index))
        }
        .map { elements =>
          val updated = tuple.copy(
            elements = elements,
            typeSpec = elements.toList.traverse(_.typeSpec).map(TypeTuple(tuple.source, _))
          )
          invalidResult(updated, context.provenRootsOf(updated))
        }

    case invalid: InvalidExpression =>
      for
        payload <- checkExpr(
          invalid.originalExpr,
          context.copy(enclosingFailure = invalid.causes),
          expectedType
        )
        roots <-
          if invalid.causes.nonEmpty then invalid.causes.pure[Check]
          else report(TypeError.UnresolvableType(invalid, None, phaseName))
      yield invalid.copy(
        originalExpr = payload,
        typeSpec     = invalid.typeSpec.orElse(payload.typeSpec),
        causes       = (roots ++ context.knownRootsOf(payload)).distinct
      )

    case hole: Hole =>
      hole.typeAsc.orElse(expectedType) match
        case Some(tpe) => hole.copy(typeSpec = tpe.some).pure[Check]
        case None =>
          val error = hole.spanOpt match
            case Some(span) =>
              TypeError.UntypedHoleInBinding(
                normalizeBindingName(context.bindingName),
                span,
                phaseName
              )
            case None => TypeError.UnresolvableType(hole, None, phaseName)
          report(error).map(invalidResult(hole, _))

    case other => other.pure[Check]

  private def checkCallee(
    callee:       Callee,
    context:      CheckContext,
    expectedType: Option[Type],
    localUses:    => List[ProtocolSelection.UseEvidence] = Nil
  ): Check[Checked[Callee]] = callee match

    case ref: Ref if ref.qualifier.isDefined => checkSelection(ref, context).widen

    case ref: Ref if needsProtocolSelection(ref, context.module.resolvables) =>
      selectCallable(ref, Nil, context, expectedType, localUses)

    case ref: Ref if functionTemplate(ref, context).isDefined || ref.explicitTypeArgs.isDefined =>
      checkGenericInstantiation(ref, Nil, context, expectedType)

    case ref: Ref => checkRef(ref, context).widen

    case app: App =>
      val (root, applications) = ApplicationQueries.applicationNodes(app)
      root match

        case ref: Ref if needsProtocolSelection(ref, context.module.resolvables) =>
          selectCallable(ref, applications, context, expectedType, localUses)

        case ref: Ref
            if functionTemplate(ref, context).isDefined || ref.explicitTypeArgs.isDefined =>
          checkGenericInstantiation(ref, applications, context, expectedType)

        case lambda: Lambda
            if lambda.params.nonEmpty && applications.head.calleeAscriptions.nonEmpty =>
          checkAscribedLambdaApplication(lambda, applications, context)

        case _ =>
          app.fn match
            case lambda: Lambda if lambda.params.nonEmpty =>
              checkImmediateApplication(app, lambda, context, expectedType).widen
            case _ => checkNormalApplication(app, context, expectedType).widen

    case lambda: Lambda => checkLambda(lambda, context, expectedType).widen

  /** Generic declarations retain their binders until a use supplies a complete substitution. */
  private def quantify(lambda: Lambda, signature: Type): Type =
    if lambda.typeParams.isEmpty then signature
    else TypeScheme(lambda.source, lambda.typeParams, signature)

  private def needsGenericChecking(lambda: Lambda): Boolean =
    lambda.typeParams.nonEmpty || lambda.constraints.nonEmpty

  /** Finds a resolved function whose uses must infer type arguments or discharge declared
    * requirements. A local function can require an enclosing type variable without binding its own.
    */
  private def functionTemplate(ref: Ref, context: CheckContext): Option[Lambda] =
    ref.resolvedId
      .flatMap { id =>
        context.functionTemplates.get(id).orElse {
          context.module.resolvables
            .lookup(id)
            .collect { case binding: Bnd => binding }
            .flatMap(_.value.terms.collectFirst { case lambda: Lambda => lambda })
        }
      }
      .filter(needsGenericChecking)

  /** Returns the proven causes of missing element type information from the receiver, replacement
    * or literal elements. Index errors are independent of the element type.
    */
  private def arrayElementCauses(
    operation:    ArrayOp,
    applications: List[App],
    context:      CheckContext
  ): Vector[DiagnosticId] =

    val inputs = (operation, applications) match
      case (ArrayOp.Literal, elements) => elements
      case (op, receiver :: _) if op.readsElement => List(receiver)
      case (op, receiver :: _ :: replacement :: _) if op.writesElement =>
        List(receiver, replacement)
      case _ => Nil

    inputs
      .foldLeft(CauseEvidence.empty)((acc, app) => acc.combine(context.causes.evidenceOf(app.arg)))
      .provenRoots

  /** Checks a generic reference as a function value or the root of a complete application chain.
    * Explicit type arguments, value arguments, and the expected type determine its substitution.
    * Verifies declared protocol requirements and checks values against the instantiated signature.
    */
  private def checkGenericInstantiation(
    ref:          Ref,
    applications: List[App],
    context:      CheckContext,
    expectedType: Option[Type]
  ): Check[Checked[Callee]] =
    val definition = functionTemplate(ref, context)
    val signature = context
      .parameter(ref)
      .flatMap(_.typeSpec)
      .orElse(resolveRefType(ref, context.module))
      .flatMap(extractTypeFn(_, context.module))
    (definition, signature) match
      case (Some(lambda), Some(callable)) =>
        for
          checkpoint <- State.get[DiagnosticStore]
          probes = applications.map(app => probeArgument(app.arg, context, checkpoint))
          inferred = inferGenericArguments(
            callable,
            lambda,
            applications,
            probes,
            expectedType.filterNot(failedType(_, context)),
            ref.explicitTypeArgs,
            context,
            checkpoint
          )
          checked <- inferred match

            case Left(failure) =>
              val needsContext =
                applications.isEmpty && ref.explicitTypeArgs.isEmpty && expectedType.isEmpty
              val operation = IntrinsicBody.operation(lambda)
              val missing = failure match
                case GenericInference.Failure.MissingArguments(parameters) => parameters
                case _ => Nil
              val untypedEmpty = missing.nonEmpty && operation.contains(ArrayOp.Empty)

              val causes =
                if missing.isEmpty then Vector.empty
                else if needsContext then context.enclosingFailure
                else if ref.source.isFromSource then Vector.empty
                else operation.toVector.flatMap(arrayElementCauses(_, applications, context))

              // The callee generated for brackets has no written name. Attribute its failure to
              // the projection or literal so it covers fallback errors on that expression. Calling
              // the result is an error of the whole application.
              val site = failure match
                case _: GenericInference.Failure.NotCallable => applications.lastOption
                case _ => applications.headOption
              // Without an element type, `[]` and a written `array_empty ()` both ask for an
              // annotation.
              def inferenceError(failure: GenericInference.Failure): TypeError =
                val arrayError = for
                  op <- operation if untypedEmpty || !ref.source.isFromSource
                  site <- site
                yield TypeError.ArrayInferenceFailed(site, op, failure, phaseName)
                arrayError.getOrElse(TypeError.GenericInferenceFailed(ref, failure, phaseName))

              // Empty arrays rely entirely on their expected type. If that type has already
              // failed, its error is the cause and no annotation is requested.
              val expectedRoots =
                if untypedEmpty then expectedType.toVector.flatMap(context.causes.provenRootsOfType)
                else Vector.empty

              // A failed argument can be the reason that a type parameter of its input is missing.
              // Its error then explains that parameter. Parameters that no failed argument could
              // supply keep the inference error.
              val unsolved = lambda.typeParams.flatMap(_.resolvedId).toSet
              val inputs   = callable.paramTypes.toList.map(_.some).padTo(probes.size, none)
              def supplies(input: Type, parameter: TypeVariable): Boolean =
                !solved(input, parameter.resolvedId.toSet)

              val failedArguments = probes.zip(inputs).map { (probe, input) =>
                input
                  .filter(tpe => probe.hasOwnError && missing.exists(supplies(tpe, _)))
                  .map { tpe =>
                    seedCallbackParameters(probe.original, tpe, unsolved, context)
                      .getOrElse(probe.original)
                  }
              }

              for
                arguments <- failedArguments.traverse(
                  _.traverse(checkExpr(_, context.independent, None))
                )
                explained = arguments.zip(inputs).flatMap { (argument, input) =>
                  argument.map(context.provenRootsOf).filter(_.nonEmpty).product(input)
                }
                unexplained = missing.filterNot(p => explained.exists((_, tpe) => supplies(tpe, p)))
                knownRoots  = (expectedRoots ++ explained.flatMap((roots, _) => roots)).distinct
                roots <-
                  if explained.isEmpty then
                    if knownRoots.nonEmpty then knownRoots.pure[Check]
                    else report(inferenceError(failure), causes)
                  else if unexplained.isEmpty then knownRoots.pure[Check]
                  else
                    val rest = GenericInference.Failure.MissingArguments(unexplained)
                    report(inferenceError(rest), causes).map(knownRoots ++ _)
                result <- checkApplicationChain(
                  Checked[Callee](ref, roots),
                  applications,
                  context,
                  arguments,
                  unsolved
                )
              yield result

            case Right(substitution) =>
              val selected = ref.copy(
                typeSpec = TypeSubstitution(callable, substitution).some,
                typeArgs = lambda.typeParams.flatMap(_.resolvedId.flatMap(substitution.get))
              )
              for
                failures <- checkRequirements(ref, lambda.constraints, substitution, context)
                result <- checkApplicationChain(
                  Checked[Callee](selected, failures),
                  applications,
                  context,
                  probes.map(probe => Option.when(probe.reusable)(probe.value))
                )
              yield result
        yield checked
      case (None, _) if ref.explicitTypeArgs.isDefined =>
        report(
          TypeError.GenericInferenceFailed(
            ref,
            GenericInference.Failure.TypeArgumentCount(0, ref.explicitTypeArgs.toList.flatten.size),
            phaseName
          )
        ).map(roots => Checked[Callee](ref, roots))
      case _ =>
        checkRef(ref, context).flatMap { checked =>
          checkApplicationChain(
            Checked[Callee](checked.value, checked.roots),
            applications,
            context
          )
        }

  /** Returns each unsatisfied protocol paired with its substituted type. A concrete type needs a
    * usable instance. If the type is a caller variable, a constraint declared on that variable must
    * name the required protocol or one that requires it directly or transitively. An array
    * satisfies Clone through its element type.
    */
  private def missingRequirements(
    requirements: List[TypeVariableConstraints],
    substitution: Map[String, Type],
    context:      CheckContext
  ): List[(ProtocolRef, Type)] =
    requirements.flatMap { requirement =>
      val tpe = TypeSubstitution(requirement.variable, substitution)
      requirement.constraints.collect {
        case protocol
            if !protocol.resolvedId.exists(
              ProtocolSelection.satisfiesRequirement(
                _,
                tpe,
                context.requirements,
                context.protocols,
                context.module.resolvables
              )
            ) =>
          protocol -> tpe
      }
    }

  /** Verify every written requirement at the use of a generic callable. */
  private def checkRequirements(
    ref:          Ref,
    requirements: List[TypeVariableConstraints],
    substitution: Map[String, Type],
    context:      CheckContext
  ): Check[Vector[DiagnosticId]] =
    missingRequirements(requirements, substitution, context)
      .traverse { (protocol, tpe) =>
        report(TypeError.MissingGenericRequirement(ref, protocol, tpe, phaseName))
      }
      .map(_.flatten.toVector)

  /** Infers a call's type arguments, using each partial solution to check unresolved callbacks.
    * Every retry supplies at least one previously unknown argument type, bounding the process by
    * the argument count. Probes share the diagnostic checkpoint and never commit inferred trees.
    */
  private def inferGenericArguments(
    callable:      TypeFn,
    lambda:        Lambda,
    applications:  List[App],
    probes:        List[ArgumentProbe],
    expectedType:  Option[Type],
    explicitTypes: Option[List[Type]],
    context:       CheckContext,
    checkpoint:    DiagnosticStore
  ): Either[GenericInference.Failure, Map[String, Type]] =

    val parameters = lambda.typeParams
    val arguments =
      probes.map(probe => probe.knownType.orElse(genericArgumentScheme(probe, context)))
    // A read or write always takes an Int index. It cannot constrain the element type.
    // Check it at its written operand, independently of the receiver and replacement.
    val indexed  = IntrinsicBody.operation(lambda).exists(op => op.readsElement || op.writesElement)
    val evidence = if indexed && arguments.size > 1 then arguments.updated(1, None) else arguments
    val call = GenericInference.Call(
      evidence,
      expectedType,
      applications.map(app => calleeAscriptions(app).filterNot(failedType(_, context)))
    )
    GenericInference.inferCallable(
      callable,
      parameters,
      call,
      Nil,
      explicitTypes,
      parameters,
      context.module.resolvables,
      refineCallbacks(applications, context, checkpoint)
    )

  private def refineCallbacks(
    applications: List[App],
    context:      CheckContext,
    checkpoint:   DiagnosticStore
  ): GenericInference.RefineArguments =
    (callable, evidence, missing) =>
      contextualCallbackEvidence(callable, applications.zip(evidence), missing, context, checkpoint)

  /** Collects an operand's source, known type or generic scheme, and valid callee annotations for
    * protocol selection. Direct calls and later uses of a partial share this evidence.
    */
  private def applicationEvidence(
    application: App,
    probe:       ArgumentProbe,
    context:     CheckContext
  ): ProtocolSelection.ApplicationEvidence =
    ProtocolSelection.ApplicationEvidence(
      probe.knownType,
      calleeAscriptions(application).filterNot(failedType(_, context)),
      application.arg.source,
      Option.when(probe.knownType.isEmpty)(genericArgumentScheme(probe, context)).flatten
    )

  private def genericArgumentScheme(probe: ArgumentProbe, context: CheckContext): Option[Type] =
    singleCallee(probe.original)
      .collect {
        case argument: Ref if argument.explicitTypeArgs.isEmpty => argument
      }
      .filter(functionTemplate(_, context).isDefined)
      .flatMap { argument =>
        context
          .parameter(argument)
          .flatMap(_.typeSpec)
          .orElse(resolveRefType(argument, context.module))
      }

  /** Collects callback types from known parameter types at each application boundary. Unknown
    * callee variables cannot seed a lambda parameter or constrain its result: the body supplies
    * that result as new evidence. Final checking uses the original argument and complete type.
    */
  private def contextualCallbackEvidence(
    callable:   Type,
    arguments:  List[(App, Option[Type])],
    missing:    Set[String],
    context:    CheckContext,
    checkpoint: DiagnosticStore
  ): List[Option[Type]] =
    arguments match

      case Nil => Nil

      case (application, evidence) :: rest =>
        extractTypeFn(callable, context.module) match
          case Some(function) =>
            val contextual = evidence.orElse(
              seedCallbackParameters(application.arg, function.paramTypes.head, missing, context)
                .flatMap(probeArgument(_, context, checkpoint).knownType)
            )
            contextual :: contextualCallbackEvidence(
              remainingCallableType(function, function.source),
              rest,
              missing,
              context,
              checkpoint
            )
          case None => arguments.map(_._2)

  /** Only unresolved variables bound by this callee prevent contextual inference. A variable from
    * an enclosing generic function is a known type in that function's body.
    */
  private def solved(tpe: Type, missing: Set[String]): Boolean =
    missing.isEmpty || !TypeTraversal.exists(tpe) {
      case variable: TypeVariable => variable.resolvedId.exists(missing.contains)
      case _ => false
    }

  /** Copies a callback expression with fully solved expected inputs on its untyped parameters.
    * Parentheses and written annotations remain part of the probe; its return type stays inferred
    * from the body rather than receiving unresolved variables from the callee's signature.
    */
  private def seedCallbackParameters(
    expression: Expr,
    expected:   Type,
    missing:    Set[String],
    context:    CheckContext
  ): Option[Expr] =

    expression.terms match
      case List(lambda: Lambda) =>
        extractTypeFn(expected, context.module).flatMap { function =>
          val parameters = lambda.params.zipWithIndex.map { (parameter, index) =>
            parameter.copy(typeSpec =
              parameter.typeSpec
                .orElse(parameter.typeAsc)
                .orElse(function.paramTypes.toList.lift(index).filter(solved(_, missing)))
            )
          }
          Option.when(parameters != lambda.params)(
            expression.copy(terms = List(lambda.copy(params = parameters)))
          )
        }
      case List(group: TermGroup) =>
        seedCallbackParameters(group.inner, expected, missing, context)
          .map(inner => expression.copy(terms = List(group.copy(inner = inner))))
      case List(inner: Expr) =>
        seedCallbackParameters(inner, expected, missing, context)
          .map(typed => expression.copy(terms = List(typed)))
      case _ => None

  private def needsProtocolSelection(ref: Ref, index: ResolvablesIndex): Boolean =
    val selected = ref.resolvedId.flatMap(index.lookup).exists(_.isInstanceOf[Bnd])
    !selected && (ref.candidateIds ++ ref.resolvedId).exists { id =>
      index.lookup(id).exists(_.isInstanceOf[ProtocolSignature])
    }

  /** @param untypedArrays
    *   Errors for empty arrays without an element type. A candidate can still supply that type.
    */
  private case class ArgumentProbe(
    original:          Expr,
    value:             Expr,
    independentErrors: List[CompilationError],
    untypedArrays:     List[CompilationError],
    knownType:         Option[Type],
    reusable:          Boolean
  ):
    def hasOwnError: Boolean = independentErrors.nonEmpty || untypedArrays.nonEmpty

  private case class SelectionTrial(
    bindingId:   String,
    checked:     Checked[Callee],
    diagnostics: DiagnosticStore,
    applicable:  Boolean
  )

  private def hasPrimarySince(diagnostics: DiagnosticStore, checkpoint: DiagnosticStore): Boolean =
    diagnostics.records
      .drop(checkpoint.records.size)
      .exists(_.relation == DiagnosticRelation.Primary)

  /** A probe supplies evidence when the argument checks without an expected type, or when an array
    * read or literal keeps a known type despite a failed operand. Its diagnostics and inferred
    * lambda parameters remain local until a final choice is made. A concrete result with no emitted
    * diagnostics can be reused by every candidate: its type still constrains each candidate, while
    * contextual lambdas and holes are checked afresh. Reuse also requires a compatible expected
    * type; selection with unknown alternatives fails before a probe can become reusable.
    * Independent errors, such as the mixed operands in `1.0 + 2`, rule out every enclosing
    * candidate. Retaining those errors avoids checking that failed subtree again.
    */
  private def probeArgument(
    argument:   Expr,
    context:    CheckContext,
    checkpoint: DiagnosticStore
  ): ArgumentProbe =
    val (diagnostics, value) = checkExpr(argument, context.independent, None).run(checkpoint).value
    val hasNewFailure        = hasPrimarySince(diagnostics, checkpoint)
    val (independentErrors, provisionalErrors) = diagnostics.records
      .drop(checkpoint.records.size)
      .collect { case record if record.relation == DiagnosticRelation.Primary => record.error }
      .toList
      .partition(independentProbeError)
    val untypedArrays = provisionalErrors.collect {
      case error @ SemanticError.TypeCheckingError(
            TypeError.ArrayInferenceFailed(_, ArrayOp.Empty, _, _)
          ) =>
        error
    }
    val known =
      if !hasNewFailure && context.availability.isAvailable(value) then value.typeSpec
      else arrayOperationType(value, context)
    val reusable = known.isDefined && diagnostics.records.size == checkpoint.records.size
    ArgumentProbe(argument, value, independentErrors, untypedArrays, known, reusable)

  /** The type of a checked array read or literal whose operands contain an error. The receiver
    * alone fixes the type of a read, and any typed element fixes the type of a literal. An
    * enclosing operation can use that type while the operand keeps its own error.
    */
  private def arrayOperationType(value: Expr, context: CheckContext): Option[Type] =

    def known(operand: App): Option[Type] =
      if context.availability.isAvailable(operand.arg) then operand.arg.typeSpec
      else arrayOperationType(operand.arg, context)

    value.terms match
      case List(inner: Expr) => arrayOperationType(inner, context)
      case List(group: TermGroup) => arrayOperationType(group.inner, context)
      case List(invalid: InvalidExpression) => arrayOperationType(invalid.originalExpr, context)

      case List(app: App) =>
        ApplicationQueries.applicationNodes(app) match
          case (ref: Ref, operands) =>
            functionTemplate(ref, context).flatMap(IntrinsicBody.operation).flatMap { operation =>
              val solved = ref.typeArgs.headOption
              operation match
                case ArrayOp.Literal =>
                  solved.orElse(operands.collectFirstSome(known)).map(TypeArray(app.source, _))
                case op if op.readsElement && operands.size == 2 =>
                  solved.orElse(
                    known(operands.head)
                      .flatMap(TypeQueries.asArray(_, context.module.resolvables))
                      .map(_.element)
                  )
                case _ => None
            }

          case _ => None

      case _ => None

  private def calleeAscriptions(application: App): List[Type] =
    val own = application.fn match
      case _: Lambda => Nil
      case other => other.typeAsc.toList
    own ++ application.calleeAscriptions

  /** Every written constraint is checked; an inner annotation cannot be replaced by an outer one.
    * After failed inference a callee type can still contain unsolved variables. The inference error
    * covers that type, so it is not compared with the annotation.
    */
  private def validateCalleeAscriptions(
    checked:     Checked[Callee],
    annotations: List[Type],
    context:     CheckContext,
    unsolved:    Set[String]
  ): Check[Checked[Callee]] =
    annotations
      .traverse { expected =>
        if failedType(expected, context) then
          report(
            TypeError.UnresolvableType(checked.value, None, phaseName),
            context.causes.provenRootsOfType(expected)
          )
        else
          checked.value.typeSpec match
            case Some(actual)
                if !failedType(actual, context) && solved(actual, unsolved) &&
                  !areTypesCompatible(expected, actual, context.module) =>
              report(TypeError.TypeMismatch(checked.value, expected, actual, phaseName, None))
            case _ => Vector.empty[DiagnosticId].pure[Check]
      }
      .map(roots => checked.copy(roots = (checked.roots ++ roots.flatten).distinct))

  /** Check the source lambda's complete signature before lowering its parameter scopes. */
  private def checkAscribedLambdaApplication(
    lambda:       Lambda,
    applications: List[App],
    context:      CheckContext
  ): Check[Checked[Callee]] =
    val expected = calleeAscriptions(applications.head).find(tpe => !failedType(tpe, context))
    for
      function <- checkLambda(lambda, context, expected)
      checked <- checkApplicationChain(
        Checked[Callee](function.value, function.roots),
        applications,
        context
      )
    yield checked.value match
      case application: App =>
        val (invocation, later) =
          ApplicationQueries.applicationNodes(application)._2.splitAt(lambda.params.size)
        val lowered = DirectLambdaApplication.lower(
          function.value,
          invocation.map(_.arg),
          applications.head.source
        )
        val result = later.foldLeft(lowered) { (callee, original) => original.copy(fn = callee) }
        Checked(result, checked.roots)
      case _ => checked

  /** Checks the operand against its expected parameter type when one is available. A bare generic
    * callback that lost this context inherits the failed callee's diagnostic causes. Independently
    * invalid operands retain their own diagnostics.
    */
  private def checkOperand(
    operand:  Expr,
    callee:   ApplicationPrefix,
    expected: Option[Type],
    context:  CheckContext
  ): Check[Expr] =
    val roots = if expected.isEmpty then callee.roots else Vector.empty
    val argumentContext =
      if roots.nonEmpty && bareRef(operand).exists(functionTemplate(_, context).isDefined) then
        context.copy(enclosingFailure = roots)
      else context.independent
    checkExpr(operand, argumentContext, expected)

  /** Check every supplied argument before deciding whether a concrete signature applies. A returned
    * callable starts another invocation naturally when validateApplication consumes the previous
    * signature's last parameter.
    */
  private def checkApplicationChain(
    root:             Checked[Callee],
    applications:     List[App],
    context:          CheckContext,
    checkedArguments: List[Option[Expr]] = Nil,
    unsolved:         Set[String]        = Set.empty
  ): Check[Checked[Callee]] =
    val arguments = checkedArguments.padTo(applications.length, None)
    applications
      .zip(arguments)
      .foldLeftM(startApplication(root, context)) { case (prefix, (app, argument)) =>
        checkArgument(app, prefix, context, argument, unsolved).map(prefix.append(_, context))
      }
      .map(_.checked)

  /** An inferred argument can be reused only when the selected parameter agrees with it. After
    * failed inference an unbound parameter supplies no expected type, but an independent concrete
    * parameter still constrains its operand. The solved inputs of a callback parameter still type
    * the parameters of a lambda operand.
    */
  private def checkArgument(
    app:      App,
    prefix:   ApplicationPrefix,
    context:  CheckContext,
    reusable: Option[Expr] = None,
    unsolved: Set[String]  = Set.empty
  ): Check[Checked[App]] =
    val parameter = expectedArgumentType(prefix.checked.value, context.module)
    val expected  = parameter.filter(solved(_, unsolved))
    val operand =
      if expected.isDefined then app.arg
      else
        parameter
          .flatMap(seedCallbackParameters(app.arg, _, unsolved, context))
          .getOrElse(app.arg)
    for
      fn <- validateCalleeAscriptions(prefix.checked, calleeAscriptions(app), context, unsolved)
      callee = prefix.copy(checked = fn)
      arg <- reusable
        .filter { value =>
          expected.forall(tpe => value.typeSpec.exists(areTypesCompatible(tpe, _, context.module)))
        }
        .fold(checkOperand(operand, callee, expected, context))(_.pure[Check])
      result <- validateApplication(
        app.copy(fn = fn.value, arg = arg),
        callee,
        expected,
        context,
        inferenceFailed = unsolved.nonEmpty
      )
    yield result

  private def trySelection(
    ref:          Ref,
    bindingId:    String,
    applications: List[App],
    probes:       List[ArgumentProbe],
    context:      CheckContext,
    expectedType: Option[Type],
    checkpoint:   DiagnosticStore
  ): SelectionTrial =
    val selected =
      ref.copy(resolvedId = bindingId.some, candidateIds = List(bindingId), typeSpec = None)
    if functionTemplate(selected, context).nonEmpty then
      selectionTrial(
        bindingId,
        checkGenericInstantiation(selected, applications, context, expectedType),
        context,
        expectedType,
        checkpoint
      )
    else
      checkSelectionTrial(
        bindingId,
        checkRef(selected, context).widen,
        applications,
        probes,
        context,
        expectedType,
        checkpoint
      )

  /** Checks one candidate from an isolated diagnostic checkpoint. Concrete declarations and
    * declared abstract operations supply their own root; argument reuse and applicability share
    * this transaction. Selection decides whether to commit the trial's diagnostics.
    */
  private def checkSelectionTrial(
    bindingId:    String,
    candidate:    Check[Checked[Callee]],
    applications: List[App],
    probes:       List[ArgumentProbe],
    context:      CheckContext,
    expectedType: Option[Type],
    checkpoint:   DiagnosticStore
  ): SelectionTrial =
    val checking = for
      root <- candidate
      result <- checkApplicationChain(
        root,
        applications,
        context,
        probes.map(probe => Option.when(probe.reusable)(probe.value))
      )
    yield result
    selectionTrial(bindingId, checking, context, expectedType, checkpoint)

  private def selectionTrial(
    bindingId:    String,
    checking:     Check[Checked[Callee]],
    context:      CheckContext,
    expectedType: Option[Type],
    checkpoint:   DiagnosticStore
  ): SelectionTrial =
    val (diagnostics, checked) = checking.run(checkpoint).value
    val newFailure             = hasPrimarySince(diagnostics, checkpoint)
    val expectedMatches = expectedType.forall { expected =>
      checked.value.typeSpec.exists(areTypesCompatible(expected, _, context.module))
    }
    // A failed implementation still has a signature. Consequences of its recorded body error
    // cannot favor another implementation with the same signature.
    SelectionTrial(bindingId, checked, diagnostics, !newFailure && expectedMatches)

  /** Explicit type arguments restrict both preliminary inference and final selection to generics.
    */
  private def eligibleCandidates(
    ref:     Ref,
    context: CheckContext
  ): Either[ProtocolLookupError, ProtocolSelection.CandidateSet] =
    ProtocolSelection.candidates(ref, context.protocols, context.module.resolvables).map {
      choices =>
        if ref.explicitTypeArgs.isEmpty then choices
        else
          choices.copy(
            declarationIds = choices.declarationIds.filter(id =>
              functionTemplate(ref.copy(resolvedId = id.some), context)
                .exists(_.typeParams.nonEmpty)
            ),
            signatures = choices.signatures.filter(_.signature.typeParams.nonEmpty)
          )
    }

  /** A possible split between types and operands. Constructors between this prefix and the longest
    * viable prefix are additional operands. Any later operands are shared by all readings.
    */
  private case class CallableReading(
    ref:          Ref,
    constructors: List[App],
    choices:      ProtocolSelection.CandidateSet
  )

  /** Builds a callee for each possible explicit type prefix, together with the declarations
    * accepting that prefix and the constructor operands needed before the shared arguments.
    */
  private def callableReadings(
    ref:     Ref,
    choices: ProtocolSelection.CandidateSet
  ): List[CallableReading] =
    ref.argumentPrefixes match
      case Nil => List(CallableReading(ref, Nil, choices))
      case prefixes =>
        prefixes.map { prefix =>
          val root = ref.copy(
            explicitTypeArgs = ref.explicitTypeArgs.map(_.take(prefix.size)),
            candidateIds     = prefix.candidateIds,
            argumentPrefixes = Nil
          )
          val candidates = choices.copy(
            declarationIds = choices.declarationIds.filter(prefix.candidateIds.contains),
            signatures =
              choices.signatures.filter(_.signature.id.exists(prefix.candidateIds.contains))
          )
          val constructors = prefix.constructors.map { value =>
            val source = root.spanOpt
              .zip(value.spanOpt)
              .map { (start, end) => SourceOrigin.Loc(SrcSpan(start.start, end.end)) }
              .getOrElse(value.source)
            App(source, root, Expr(value.source, List(value)))
          }
          CallableReading(root, constructors, candidates)
        }

  /** Argument evidence for one reading. Each probe describes the application at the same position,
    * including operands contributed by that reading's constructor prefix.
    */
  private case class CallableInput(
    ref:          Ref,
    applications: List[App],
    probes:       List[ArgumentProbe],
    supplied:     List[ProtocolSelection.ApplicationEvidence],
    choices:      ProtocolSelection.CandidateSet
  ):
    def signatureUses(
      uses: List[ProtocolSelection.UseEvidence]
    ): List[ProtocolSelection.UseEvidence] =
      uses.map(use => use.copy(applications = supplied ++ use.applications))

  private def callableInputs(
    ref:          Ref,
    applications: List[App],
    probes:       List[ArgumentProbe],
    choices:      ProtocolSelection.CandidateSet,
    context:      CheckContext,
    checkpoint:   DiagnosticStore
  ): List[CallableInput] =
    callableReadings(ref, choices).map { reading =>
      val apps      = reading.constructors ++ applications
      val extra     = reading.constructors.map(app => probeArgument(app.arg, context, checkpoint))
      val arguments = extra ++ probes
      val supplied =
        apps.zip(arguments).map { (app, probe) => applicationEvidence(app, probe, context) }
      CallableInput(reading.ref, apps, arguments, supplied, reading.choices)
    }

  /** Selects a callable from its operands, expected type, and any required later uses. A caller's
    * declared constraint can select a protocol signature before its receiver becomes concrete.
    */
  private def selectCallable(
    ref:          Ref,
    applications: List[App],
    context:      CheckContext,
    expectedType: Option[Type],
    localUses:    => List[ProtocolSelection.UseEvidence]
  ): Check[Checked[Callee]] =
    import ProtocolSelection.SignatureEvidence

    State.get[DiagnosticStore].flatMap { checkpoint =>
      // Failed annotations supply no type evidence; independently known arguments remain usable.
      val selectionExpected = expectedType.filterNot(failedType(_, context))
      val probes            = applications.map(app => probeArgument(app.arg, context, checkpoint))
      eligibleCandidates(ref, context) match
        case Left(error) =>
          failedSelection(
            ref,
            applications,
            probes,
            ProtocolError.RegistryFailure(ref, error),
            expectedType,
            context
          )

        case Right(choices) =>
          val inputs = callableInputs(ref, applications, probes, choices, context, checkpoint)

          def matchUses(uses: List[ProtocolSelection.UseEvidence]) = inputs.map { input =>
            input -> ProtocolSelection.matchSignatures(
              input.choices,
              input.supplied,
              selectionExpected,
              context.module.resolvables,
              input.signatureUses(uses),
              selectionExpected.fold(ref.source)(_.source),
              input.ref.explicitTypeArgs,
              refineCallbacks(input.applications, context, checkpoint)
            )
          }

          val initial          = matchUses(Nil)
          val suppliedEvidence = initial.flatMap(_._2)
          val suppliedCandidates = choices.declarationIds ++
            suppliedEvidence.flatMap(_.implementationIds)

          // A call with one concrete choice needs no continuation scan. Ordinary checking
          // validates its uses; unresolved choices need their constraints before selection.
          val uses =
            if applications.isEmpty ||
              suppliedEvidence.exists(_.evidence == SignatureEvidence.Unknown) ||
              suppliedCandidates.distinct.size > 1
            then localUses
            else Nil

          // Later uses constrain the initializer's result. Signature matching needs the supplied
          // prefix as well, while concrete candidate checks start at the remaining type.
          val readings = if uses.isEmpty then initial else matchUses(uses)
          val evidence = readings.flatMap(_._2)

          def memberTrial(
            input:   CallableInput,
            id:      String,
            matched: ProtocolSelection.SignatureMatch,
            root:    Ref
          ): SelectionTrial =
            val selected = matched.memberCall match
              case Some(call) =>
                val typed = root.copy(typeSpec = call.callable.some, typeArgs = call.arguments)
                checkRequirements(
                  ref,
                  matched.registered.signature.constraints,
                  call.substitution,
                  context
                )
                  .map(roots => Checked[Callee](typed, roots))
              case None if root.protocolType.nonEmpty => Checked[Callee](root).pure[Check]
              case None => checkRef(root, context).widen[Checked[Callee]]

            checkSelectionTrial(
              id,
              selected,
              input.applications,
              input.probes,
              context,
              selectionExpected,
              checkpoint
            )

          val trials = readings.flatMap { (input, matches) =>
            if input.probes.exists(_.independentErrors.nonEmpty) then Nil
            else
              val ordinary = input.choices.declarationIds.map { id =>
                trySelection(
                  input.ref,
                  id,
                  input.applications,
                  input.probes,
                  context,
                  selectionExpected,
                  checkpoint
                )
              }
              ordinary ++ matches.flatMap { matched =>
                matched.implementationIds.map { id =>
                  memberTrial(
                    input,
                    id,
                    matched,
                    input.ref.copy(resolvedId = id.some, candidateIds = List(id), typeSpec = None)
                  )
                }
              }
          }

          val abstractReadings = readings.map { (input, matches) =>
            input -> ProtocolSelection.constrainedCandidates(
              matches,
              context.requirements,
              context.protocols,
              context.module.resolvables
            )
          }
          val abstractCandidates = abstractReadings.flatMap(_._2)
          val constrained = abstractReadings.flatMap { (input, candidates) =>
            candidates.flatMap { candidate =>
              candidate.signature.id.map { id =>
                memberTrial(
                  input,
                  id,
                  candidate.matched,
                  input.ref.copy(
                    resolvedId   = id.some,
                    candidateIds = List(id),
                    typeSpec     = candidate.callableType.some,
                    protocolType = candidate.protocolType.some
                  )
                )
              }
            }
          }

          val applicable = (trials ++ constrained).filter { trial =>
            trial.applicable && trial.checked.value.typeSpec.exists { tpe =>
              ProtocolSelection.matchesUses(tpe, uses, context.module.resolvables)
            }
          }
          val needsEvidence = evidence.exists(_.evidence == SignatureEvidence.Unknown)
          applicable match
            case winner :: Nil if !needsEvidence => State.set(winner.diagnostics).as(winner.checked)

            case _ =>
              val missing = evidence.collectFirst {
                case ProtocolSelection.SignatureMatch(
                      registered,
                      SignatureEvidence.Concrete(tpe, _),
                      Nil,
                      _
                    ) =>
                  ProtocolError.MissingInstance(ref, registered.protocol, tpe)
              }
              val alternatives =
                if probes.exists(_.independentErrors.nonEmpty) ||
                  (!needsEvidence && applicable.size <= 1)
                then Nil
                else
                  val ids =
                    if applicable.size > 1 then applicable.map(_.bindingId)
                    else
                      applicable.map(_.bindingId) ++ evidence.flatMap { result =>
                        result.evidence match
                          case SignatureEvidence.Unknown =>
                            result.registered.implementations.flatMap(_.binding.id)
                          case _ => Nil
                      }
                  readings.flatMap { (input, matches) =>
                    selectionAlternatives(
                      matches,
                      input.choices.declarationIds.toSet,
                      ids,
                      ProtocolSelection.UseEvidence(input.supplied, selectionExpected) :: input
                        .signatureUses(uses),
                      abstractCandidates,
                      context
                    )
                  }
              val error =
                if applicable.size > 1 then ProtocolError.AmbiguousSelection(ref, alternatives)
                else if needsEvidence then
                  ProtocolError.InsufficientTypeInformation(ref, alternatives)
                else
                  val conflict = Option
                    .when(uses.nonEmpty)(
                      conflictingProtocolUses(ref, context, evidence, uses)
                    )
                    .flatten
                  conflict.orElse(missing).getOrElse(ProtocolError.IncompatibleArguments(ref))
              val undeclared = evidence.collectFirst {
                case matched @ ProtocolSelection.SignatureMatch(
                      _,
                      SignatureEvidence.Concrete(variable: TypeVariable, _),
                      Nil,
                      _
                    ) if constrained.isEmpty =>
                  val protocol = matched.registered.protocol
                  TypeError.MissingGenericRequirement(
                    ref,
                    ProtocolRef(ref.source, protocol.nameNode, protocol.id),
                    variable,
                    phaseName
                  )
              }
              val genericFailure = evidence match
                case matched :: Nil
                    if choices.declarationIds.isEmpty &&
                      !matched.evidence.isInstanceOf[SignatureEvidence.Conflicting] =>
                  matched.inference
                    .flatMap(_.left.toOption)
                    .map(TypeError.GenericInferenceFailed(ref, _, phaseName))
                case Nil if choices.declarationIds.isEmpty && ref.explicitTypeArgs.nonEmpty =>
                  Some(
                    TypeError.GenericInferenceFailed(
                      ref,
                      GenericInference.Failure
                        .TypeArgumentCount(0, ref.explicitTypeArgs.toList.flatten.size),
                      phaseName
                    )
                  )
                case _ => None
              val uniqueGenericTrial = (trials ++ constrained) match
                case trial :: Nil
                    if evidence.exists(_.memberCall.nonEmpty) && !trial.applicable &&
                      hasPrimarySince(trial.diagnostics, checkpoint) =>
                  Some(trial)
                case _ => None
              (undeclared.orElse(genericFailure), uniqueGenericTrial) match
                case (_, Some(trial)) => State.set(trial.diagnostics).as(trial.checked)
                case (Some(failure), _) if probes.forall(_.independentErrors.isEmpty) =>
                  report(failure).map { roots =>
                    val result = applications.zip(probes).foldLeft[Callee](ref) {
                      case (function, (original, probe)) =>
                        original.copy(fn = function, arg = probe.value, typeSpec = None)
                    }
                    Checked(result, roots)
                  }
                case _ =>
                  failedSelection(ref, applications, probes, error, expectedType, context)
    }

  /** Explain incompatible local requirements at their initializer. Requirements retain their
    * evidence locations, and missing implementations retain the enclosing calls that require them.
    */
  private def conflictingProtocolUses(
    ref:      Ref,
    context:  CheckContext,
    evidence: List[ProtocolSelection.SignatureMatch],
    uses:     List[ProtocolSelection.UseEvidence]
  ): Option[ProtocolError] =

    val index = context.module.resolvables

    // A requirement inside nested calls belongs to its innermost use.
    def useSource(requirement: ProtocolTypeRequirement): SourceOrigin =
      uses
        .filter { use =>
          use.source.spanOpt.exists { outer =>
            requirement.spanOpt.exists { inner =>
              outer.start.index <= inner.start.index && inner.end.index <= outer.end.index
            }
          }
        }
        .minByOption(_.source.spanOpt.map(span => span.end.index - span.start.index))
        .fold(requirement.source)(_.source)

    def solvedLocalsSatisfyRequirements(
      matched: ProtocolSelection.SignatureMatch,
      locals:  Map[String, Type]
    ) =
      val known = matched.registered.signature.constraints
        .filter(_.variable.resolvedId.exists(locals.contains))
      missingRequirements(known, locals, context).isEmpty

    val conflicts = evidence.flatMap { matched =>
      matched.evidence match

        case ProtocolSelection.SignatureEvidence.Conflicting(requirements, locals)
            if solvedLocalsSatisfyRequirements(matched, locals) =>
          NonEmptyList.fromList(requirements).map { required =>
            val available = matched.registered.implementations.map(_.typeKey).toSet
            val missing = requirements
              .flatMap { requirement =>
                ProtocolRegistry
                  .typeKey(requirement.concreteType, index)
                  .toOption
                  .map(_ -> requirement.copy(source = useSource(requirement)))
              }
              .distinctBy { (key, requirement) => (key, requirement.source) }
              .collect { case (key, requirement) if !available.contains(key) => requirement }
            ProtocolUseConflict(matched.registered.protocol, required, missing)
          }

        case _ => Nil
    }

    NonEmptyList.fromList(conflicts).map { groups =>
      ProtocolError.ConflictingUses(ref, context.bindingName, groups)
    }

  /** Diagnostic choices name compatible callables with their protocol and instantiated type.
    * Abstract candidates are justified by a declared constraint or by an array's element type
    * instead of an instance.
    */
  private def selectionAlternatives(
    matches:            List[ProtocolSelection.SignatureMatch],
    ordinaryIds:        Set[String],
    ids:                List[String],
    uses:               List[ProtocolSelection.UseEvidence],
    abstractCandidates: List[ProtocolSelection.ConstrainedCandidate],
    context:            CheckContext
  ): List[ProtocolAlternative] =

    val index = context.module.resolvables
    val owners = matches.flatMap { matched =>
      val registered = matched.registered
      (registered.signature.id.toList ++ registered.implementations.flatMap(_.binding.id))
        .map(_ -> matched)
    }.toMap

    ids.distinct
      .filter(id => ordinaryIds.contains(id) || owners.contains(id))
      .flatMap { id =>
        index.lookup(id).flatMap {

          case binding: Bnd =>
            val owner = owners.get(id)
            owner.flatMap(_.memberCall.map(_.callable)).orElse(binding.typeSpec).map { tpe =>
              ProtocolAlternative(
                owner.map(_.registered.protocol.name),
                DeclarationQueries.sourceName(binding),
                tpe
              )
            }

          case signature: ProtocolSignature =>
            abstractCandidates.find(_.signature.id.contains(id)).map { candidate =>
              ProtocolAlternative(
                owners.get(id).map(_.registered.protocol.name),
                signature.meta.originalName,
                candidate.callableType
              )
            }

          case _ => None
        }
      }
      .filterNot(alternative => failedType(alternative.functionType, context))
      .filter(alternative => ProtocolSelection.matchesUses(alternative.functionType, uses, index))

  /** True for an argument error that no candidate can repair. The other errors report missing type
    * information, which a candidate can supply through type arguments or an expected type.
    */
  private def independentProbeError(error: CompilationError): Boolean = error match
    case SemanticError.TypeCheckingError(
          TypeError.GenericInferenceFailed(
            _,
            _: GenericInference.Failure.MissingArguments,
            _
          )
        ) =>
      false
    case SemanticError.TypeCheckingError(
          TypeError.ArrayInferenceFailed(_, _, _: GenericInference.Failure.MissingArguments, _)
        ) =>
      false
    case SemanticError.TypeCheckingError(
          _: TypeError.UninferrableLambdaParam | _: TypeError.UntypedHoleInBinding |
          _: TypeError.UnresolvableType | _: TypeError.ConditionalBranchTypeUnknown
        ) =>
      false
    case SemanticError.ProtocolErrorFound(
          _: ProtocolError.InsufficientTypeInformation | _: ProtocolError.AmbiguousSelection,
          _
        ) =>
      false
    case _ => true

  /** Retain failed operands and their causes. Local conflicts and missing implementations at
    * distinct uses each receive a report; their combined roots follow the unavailable result.
    */
  private def failedSelection(
    ref:          Ref,
    applications: List[App],
    probes:       List[ArgumentProbe],
    error:        ProtocolError,
    expectedType: Option[Type],
    context:      CheckContext
  ): Check[Checked[Callee]] =
    // When no candidate supplies the element type of an empty array, that array is the mistake.
    // With a missing instance another operand or the expected type fixes the type already, and no
    // annotation helps.
    val untypedArrays = error match
      case _: ProtocolError.MissingInstance => Nil
      case _ => probes.flatMap(_.untypedArrays)
    val argumentErrors = probes.flatMap(_.independentErrors) match
      case Nil => untypedArrays
      case errors => errors
    // A failed annotation explains missing evidence, but not a concrete argument mismatch.
    val expectedRoots = error match
      case _: ProtocolError.InsufficientTypeInformation | _: ProtocolError.AmbiguousSelection =>
        (expectedType.toList ++ applications.flatMap(calleeAscriptions))
          .flatMap(context.causes.knownRootsOfType)
          .toVector
      case _ => Vector.empty
    def instanceRoots(error: ProtocolError): Vector[DiagnosticId] = error match
      case ProtocolError.MissingInstance(_, protocol, concreteType, _) =>
        protocol.id.toVector.flatMap { id =>
          context.protocols.instanceFailureCauses(id, concreteType, context.module.resolvables)
        }
      case _ => Vector.empty

    val missing = error match
      case ProtocolError.ConflictingUses(ref, _, conflicts) =>
        conflicts.toList.flatMap { conflict =>
          conflict.missingInstances.map { requirement =>
            ProtocolError.MissingInstance(
              ref,
              conflict.protocol,
              requirement.concreteType,
              requirement.source.some
            )
          }
        }
      case _ => Nil

    for
      argumentRoots <- argumentErrors.traverse(DiagnosticStore.report(_))
      knownRoots = probes.flatMap(probe => context.knownRootsOf(probe.original)).toVector
      selectionRoots =
        argumentRoots.flatten ++ knownRoots ++ expectedRoots ++ instanceRoots(error) ++
          context.enclosingFailure
      conflictRoots <- DiagnosticStore.report(
        SemanticError.ProtocolErrorFound(error, phaseName),
        selectionRoots.distinct.toVector
      )
      missingRoots <- missing.traverse { detail =>
        DiagnosticStore.report(
          SemanticError.ProtocolErrorFound(detail, phaseName),
          instanceRoots(detail)
        )
      }
    yield
      val roots      = (conflictRoots ++ missingRoots.flatten).distinct
      val unresolved = ref.copy(resolvedId = None, typeSpec = None)
      val result = applications.zip(probes).foldLeft[Callee](unresolved) {
        case (function, (original, probe)) =>
          val argument = if probe.reusable then probe.value else original.arg
          original.copy(fn = function, arg = argument, typeSpec = None)
      }
      Checked(result, roots)

  private def checkRef(ref: Ref, context: CheckContext): Check[Checked[Ref]] =
    val inferred = context
      .parameter(ref)
      .flatMap(_.typeSpec)
      .orElse(resolveRefType(ref, context.module))
      .orElse(ref.typeSpec)
    val updated = ref.copy(typeSpec = inferred)
    val roots   = context.provenRootsOf(updated)
    inferred match
      case Some(tpe) if !failedType(tpe, context) => Checked(updated, roots).pure[Check]
      case _ =>
        val original = context.recursiveBinding.filter(binding => ref.resolvedId == binding.id)
        val error = original match
          case Some(binding) => TypeError.RecursiveFunctionMissingReturnType(binding, phaseName)
          case None =>
            TypeError.UnresolvableType(
              updated,
              UnresolvableTypeContext.NamedValue(ref.name).some,
              phaseName
            )
        val prerequisiteRoots =
          if ref.resolvedId.isEmpty then (roots ++ context.enclosingFailure).distinct
          else roots
        report(error, prerequisiteRoots).map(Checked(updated, _))

  private def checkSelection(ref: Ref, context: CheckContext): Check[Checked[Ref]] =

    ref.qualifier match

      case None => checkRef(ref, context)

      case Some(qualifier) =>
        for
          checked <- checkTerm(qualifier, context.independent, None)
          selected <-
            if !context.availability.isAvailable(checked) then
              report(
                TypeError.UnresolvableType(checked, None, phaseName),
                context.provenRootsOf(checked)
              ).map(roots => Checked(ref.copy(qualifier = checked.some), roots))
            else
              checked.typeSpec match

                case Some(baseType) =>
                  resolveStructType(baseType, context.module) match

                    case Some(struct) =>
                      struct.fields.find(_.name == ref.name) match

                        case Some(field) =>
                          Checked(
                            ref.copy(
                              qualifier  = checked.some,
                              typeSpec   = field.typeSpec.some,
                              resolvedId = field.id
                            )
                          ).pure[Check]

                        case None =>
                          report(TypeError.UnknownField(ref, struct, phaseName))
                            .map(roots => Checked(ref.copy(qualifier = checked.some), roots))

                    case None =>
                      report(TypeError.InvalidSelection(ref, baseType, phaseName))
                        .map(roots => Checked(ref.copy(qualifier = checked.some), roots))

                case None =>
                  report(TypeError.UnresolvableType(checked, None, phaseName))
                    .map(roots => Checked(ref.copy(qualifier = checked.some), roots))
        yield selected

  private def resolveRefType(ref: Ref, module: Module): Option[Type] =
    ref.resolvedId.flatMap(module.resolvables.lookup).flatMap {
      case param: FnParam => param.typeSpec.orElse(param.typeAsc)
      case value: Typeable => value.typeSpec
      case _ => None
    }

  /** Gather constraints once within a local continuation. Aliases retain binding identity;
    * separately evaluated lambda bodies and unresolved binding dependencies supply no evidence.
    * Probes are isolated: ordinary checking owns diagnostics and the final expression tree.
    */
  private def collectLocalProtocolUses(
    parameter:    FnParam,
    body:         Expr,
    context:      CheckContext,
    expectedType: Option[Type],
    checkpoint:   DiagnosticStore
  ): List[ProtocolSelection.UseEvidence] =
    import ProtocolSelection.UseEvidence

    def tracked(ref: Ref, aliases: Set[String]): Boolean =
      ref.resolvedId.exists(aliases.contains)

    def known(expr: Expr, scope: CheckContext): Option[Type] =
      probeArgument(expr, scope, checkpoint).knownType

    def usable(tpe: Option[Type], scope: CheckContext): Option[Type] =
      tpe.filterNot(failedType(_, scope))

    def walkExpr(
      expr:     Expr,
      scope:    CheckContext,
      aliases:  Set[String],
      expected: Option[Type]
    ): List[UseEvidence] =
      expr.terms.zipWithIndex.flatMap { (term, position) =>
        val wanted =
          if position == expr.terms.size - 1 then expr.typeAsc.orElse(expected)
          else None
        walkTerm(term, scope, aliases, usable(term.typeAsc.orElse(wanted), scope))
      }

    def walkTerm(
      term:     Term,
      scope:    CheckContext,
      aliases:  Set[String],
      expected: Option[Type]
    ): List[UseEvidence] = term match

      case ref: Ref if tracked(ref, aliases) =>
        List(UseEvidence(Nil, usable(ref.typeAsc.orElse(expected), scope), ref.source))

      case app: App =>
        app.fn match
          case lambda: Lambda if lambda.params.size == 1 =>
            val param       = lambda.params.head
            val isAlias     = bareRef(app.arg).exists(tracked(_, aliases))
            val inputType   = if isAlias then param.typeAsc else known(app.arg, scope)
            val typed       = param.copy(typeSpec = param.typeAsc.orElse(inputType))
            val nested      = scope.withBinding(typed, app.arg.copy(typeSpec = inputType))
            val nextAliases = if isAlias then aliases ++ param.id else aliases
            walkExpr(app.arg, scope, aliases, usable(param.typeAsc, scope)) ++
              walkExpr(lambda.body, nested, nextAliases, expected)

          case _ =>
            val (root, applications) = ApplicationQueries.applicationNodes(app)
            val own = root match
              case ref: Ref if tracked(ref, aliases) =>
                List(
                  UseEvidence(
                    applications.map { application =>
                      applicationEvidence(
                        application,
                        probeArgument(application.arg, scope, checkpoint),
                        scope
                      )
                    },
                    usable(app.typeAsc.orElse(expected), scope),
                    app.source
                  )
                )
              case _ => Nil
            val rootType = root match
              case ref: Ref if !tracked(ref, aliases) =>
                known(Expr(ref.source, List(ref)), scope)
              case _ => None
            val inputs = walkArguments(applications, rootType, scope, aliases)
            own ++ inputs

      case cond: Cond =>
        walkExpr(cond.cond, scope, aliases, None) ++
          walkExpr(cond.ifTrue, scope, aliases, expected) ++
          walkExpr(cond.ifFalse, scope, aliases, expected)

      case group:  TermGroup => walkExpr(group.inner, scope, aliases, expected)
      case nested: Expr => walkExpr(nested, scope, aliases, expected)
      case tuple:  Tuple =>
        tuple.elements.toList.flatMap(walkExpr(_, scope, aliases, None))
      case _ => Nil

    def walkArguments(
      applications: List[App],
      remaining:    Option[Type],
      scope:        CheckContext,
      aliases:      Set[String]
    ): List[UseEvidence] = applications match
      case Nil => Nil
      case application :: rest =>
        val function = remaining.flatMap(extractTypeFn(_, scope.module))
        val wanted   = function.map(_.paramTypes.head)
        val result = function.map { fn =>
          remainingCallableType(fn, fn.source)
        }
        walkExpr(application.arg, scope, aliases, wanted) ++
          walkArguments(rest, result, scope, aliases)

    walkExpr(body, context, parameter.id.toSet, expectedType)

  /** A local initializer supplies its binding, while the continuation supplies the result. */
  private def checkImmediateApplication(
    app:          App,
    lambda:       Lambda,
    context:      CheckContext,
    expectedType: Option[Type]
  ): Check[Checked[App]] =
    val parameter = lambda.params.head
    val initializerContext = context.independent.copy(
      bindingName = normalizeBindingName(parameter.name)
    )
    val seededContext = app.arg.terms match
      case List(value: Lambda) if value.typeAsc.isDefined =>
        val recursiveType = value.typeAsc
          .flatMap(
            buildFunctionTypeSpec(
              value.source,
              value.params.map(p => p.copy(typeSpec = p.typeSpec.orElse(p.typeAsc))),
              _
            )
          )
          .map(quantify(value, _))
        initializerContext
          .withParameters(List(parameter.copy(typeSpec = recursiveType)))
          .copy(
            functionTemplates = initializerContext.functionTemplates ++
              parameter.id.filter(_ => needsGenericChecking(value)).map(_ -> value)
          )
      case List(_: Lambda) if parameter.typeAsc.isDefined =>
        initializerContext.withParameters(List(parameter.copy(typeSpec = parameter.typeAsc)))
      case _ => initializerContext

    for
      checkpoint <- State.get[DiagnosticStore]
      initializerCallee = singleCallee(app.arg).map {
        case application: App => ApplicationQueries.applicationNodes(application)._1
        case other => other
      }
      initialArg <- checkExpr(
        app.arg,
        seededContext,
        parameter.typeAsc,
        initializerCallee
          .collect {
            case ref: Ref if needsProtocolSelection(ref, context.module.resolvables) =>
              collectLocalProtocolUses(parameter, lambda.body, context, expectedType, checkpoint)
          }
          .getOrElse(Nil)
      )
      arg <- validateExpectedResult(
        initialArg,
        parameter.typeAsc,
        app.arg,
        seededContext,
        seededContext.bindingName.some
      )
      typedParameter = parameter.copy(typeSpec = parameter.typeAsc.orElse(arg.typeSpec))
      bodyContext = context.independent
        .withBinding(typedParameter, arg)
        .copy(
          functionTemplates = context.functionTemplates ++ parameter.id.toList.flatMap { id =>
            arg.terms.collect { case value: Lambda if needsGenericChecking(value) => id -> value }
          }
        )
      initialBody <- checkExpr(lambda.body, bodyContext, expectedType)
      body <- validateExpectedResult(initialBody, expectedType, lambda.body, bodyContext)
    yield
      val lambdaType = for
        paramType <- typedParameter.typeSpec
        resultType <- body.typeSpec
      yield TypeFn.unary(lambda.source, typedParameter, paramType, resultType)
      val typedLambda = lambda.copy(
        params   = List(typedParameter),
        body     = body,
        typeSpec = lambdaType
      )
      Checked(
        app.copy(fn = typedLambda, arg = arg, typeSpec = body.typeSpec),
        bodyContext.knownRootsOf(body)
      )

  private def checkNormalApplication(
    app:          App,
    context:      CheckContext,
    expectedType: Option[Type]
  ): Check[Checked[App]] =
    for
      checkpoint <- State.get[DiagnosticStore]
      explicit = calleeAscriptions(app).find(tpe => !failedType(tpe, context))
      fn <- app.fn match

        case _ if explicit.isDefined => checkCallee(app.fn, context, explicit)

        case inner: App
            if ApplicationQueries.applicationNodes(inner)._1.isInstanceOf[Lambda] &&
              expectedType.isDefined =>
          val (diagnostics, inferred) = checkCallee(inner, context, None).run(checkpoint).value
          val hasType =
            inferred.value.typeSpec.isDefined && !hasPrimarySince(diagnostics, checkpoint)
          // A known inner signature constrains the outer argument. Context only supplies missing
          // information; an incompatible outer argument cannot invalidate that inner value.
          if hasType then State.set(diagnostics).as(inferred)
          else
            val expectedCallee = for
              result <- expectedType
              argument <- probeArgument(app.arg, context, checkpoint).knownType
            yield TypeFn(app.source, NonEmptyList.one(argument), result)
            expectedCallee match
              case Some(expected) => checkCallee(inner, context, expected.some)
              case None => State.set(diagnostics).as(inferred)

        case _ => checkCallee(app.fn, context, None)
      checked <- checkArgument(app, startApplication(fn, context), context)
    yield checked

  /** Checks one argument against the callee and types the application. No expected type means that
    * the callee is not a function, or that inference left its parameter type unsolved. After failed
    * inference the callee's roots already name the mistake, so its name gets no error.
    */
  private def validateApplication(
    app:             App,
    callee:          ApplicationPrefix,
    expected:        Option[Type],
    context:         CheckContext,
    inferenceFailed: Boolean
  ): Check[Checked[App]] =

    val fn           = callee.checked
    val fnRoots      = callee.roots
    val fnAvailable  = fnRoots.isEmpty && callee.available
    val argAvailable = context.availability.isAvailable(app.arg)
    val fnType       = extractTypeFnFromCallee(fn.value, context.module)
    val partialType = fnType.map { tpe =>
      remainingCallableType(tpe, app.source)
    }
    val typedApp = app.copy(typeSpec = partialType)

    def usableType(tpe: Type): Boolean =

      val evidence = context.causes.evidenceOfType(tpe)
      evidence.isComplete && evidence.knownRoots.isEmpty

    for
      missingFn <-
        if fnAvailable then Vector.empty[DiagnosticId].pure[Check]
        else
          fn.value match
            case _:   Ref if inferenceFailed => fnRoots.pure[Check]
            case ref: Ref =>
              val name = UnresolvableTypeContext.NamedValue(ref.name)
              report(TypeError.UnresolvableType(ref, name.some, phaseName), fnRoots)
            case _ =>
              val function = UnresolvableTypeContext.Function
              report(TypeError.UnresolvableType(typedApp, function.some, phaseName), fnRoots)
      missingArg <-
        if argAvailable then Vector.empty[DiagnosticId].pure[Check]
        else
          report(
            TypeError.UnresolvableType(app.arg, UnresolvableTypeContext.Argument.some, phaseName),
            context.provenRootsOf(app.arg)
          )
      constraintErrors <-
        if !argAvailable then Vector.empty[DiagnosticId].pure[Check]
        else
          (expected, app.arg.typeSpec) match
            // A declared parameter constrains an argument even when the function body failed.
            case (Some(wanted), Some(actual)) if usableType(wanted) && usableType(actual) =>
              if areTypesCompatible(wanted, actual, context.module) then
                Vector.empty[DiagnosticId].pure[Check]
              else
                val label = fn.value match
                  case ref: Ref => ref.name.some
                  case _ => None
                report(TypeError.TypeMismatch(app.arg, wanted, actual, phaseName, label))

            case (Some(wanted), _) if fnAvailable && !usableType(wanted) =>
              report(
                TypeError.UnresolvableType(app, UnresolvableTypeContext.Function.some, phaseName),
                context.causes.provenRootsOfType(wanted)
              )

            case (None, Some(actual)) if fnAvailable =>
              fn.value.typeSpec match
                case Some(calleeType) =>
                  report(TypeError.InvalidApplication(app, calleeType, actual, phaseName))
                case None =>
                  report(
                    TypeError.UnresolvableType(
                      app,
                      UnresolvableTypeContext.Function.some,
                      phaseName
                    )
                  )

            case _ if fnAvailable =>
              report(
                TypeError.UnresolvableType(
                  app.arg,
                  UnresolvableTypeContext.Argument.some,
                  phaseName
                )
              )

            case _ => Vector.empty[DiagnosticId].pure[Check]
    yield Checked(typedApp, (missingFn ++ missingArg ++ constraintErrors).distinct)

  private def checkLambda(
    lambda:       Lambda,
    context:      CheckContext,
    expectedType: Option[Type]
  ): Check[Checked[Lambda]] =
    val expectedFn = expectedType.flatMap(extractTypeFn(_, context.module))
    val topDownParams = lambda.params.zipWithIndex.map { (parameter, index) =>
      if parameter.typeSpec.isDefined then parameter
      else if parameter.typeAsc.isDefined then parameter.copy(typeSpec = parameter.typeAsc)
      else parameter.copy(typeSpec = expectedFn.flatMap(_.paramTypes.toList.lift(index)))
    }
    val untyped = topDownParams.filter(_.typeSpec.isEmpty)
    val inferred =
      if untyped.isEmpty then LambdaInferenceResult(Map.empty, Vector.empty)
      else
        inferParamTypesFromBody(
          untyped,
          lambda.body,
          context.withParameters(topDownParams)
        )
    val parameters = topDownParams.map { parameter =>
      parameter.copy(typeSpec =
        parameter.typeSpec.orElse(parameter.id.flatMap(inferred.inferred.get))
      )
    }
    val parameterContext = context.independent
      .withParameters(parameters)
      .copy(
        requirements = context.requirements ++ lambda.constraints
      )

    for
      failures <- inferred.errors.toList.traverse { error =>
        report(error).map { roots =>
          val parameter = error match
            case TypeError.ConflictingLambdaParamInference(param, _, _, _) => param.some
            case TypeError.UninferrableLambdaParam(param, _) => param.some
            case _ => None
          parameter.map(_ -> roots)
        }
      }
      bodyContext = failures.flatten.foldLeft(parameterContext) {
        case (current, (parameter, roots)) => withParameterFailure(current, parameter, roots)
      }
      expectedReturn = lambda.typeAsc.orElse(expectedFn.map(_.returnType))
      initialBody <- checkExpr(lambda.body, bodyContext, expectedReturn)
      body <- validateExpectedResult(initialBody, expectedReturn, lambda, bodyContext)
    yield
      val lambdaType = body.typeSpec
        .flatMap(buildFunctionTypeSpec(lambda.source, parameters, _))
        .map(quantify(lambda, _))
      val captures = lambda.captures.map { capture =>
        val ref = capture.ref
        val captureType = ref.typeSpec
          .orElse(
            bodyContext
              .parameter(ref)
              .flatMap(p => p.typeSpec.orElse(p.typeAsc))
          )
          .orElse(resolveRefType(ref, context.module))
        val typedRef = ref.copy(typeSpec = captureType)
        capture match
          case Capture.CapturedRef(_) => Capture.CapturedRef(typedRef)
          case Capture.BorrowedRef(_) => Capture.BorrowedRef(typedRef)
          case Capture.OwnedClosure(_, id) => Capture.OwnedClosure(typedRef, id)
          case Capture.CapturedLiteral(_, id) => Capture.CapturedLiteral(typedRef, id)
          case Capture.CapturedConditional(_, witness, id) =>
            Capture.CapturedConditional(typedRef, witness, id)
      }
      val updated = lambda.copy(
        params   = parameters,
        body     = body,
        captures = captures,
        typeSpec = lambdaType
      )
      Checked(
        updated,
        (failures.flatten.flatMap(_._2) ++ bodyContext.knownRootsOf(body)).toVector.distinct
      )

  /** Contextual branch inference is provisional until both branches choose their final types. */
  private def checkBranches(
    cond:         Cond,
    context:      CheckContext,
    expectedType: Option[Type]
  ): Check[(Expr, Expr)] =
    for
      checkpoint <- State.get[DiagnosticStore]
      yes <- checkExpr(cond.ifTrue, context, expectedType)
      no <- checkExpr(cond.ifFalse, context, expectedType)
      checked <-
        if expectedType.isDefined then (yes, no).pure[Check]
        else
          (yes.typeSpec, no.typeSpec) match
            case (Some(tpe), None) if context.availability.isAvailable(yes) =>
              State.set(checkpoint) *> (
                checkExpr(cond.ifTrue, context, None),
                checkExpr(cond.ifFalse, context, tpe.some)
              ).tupled
            case (None, Some(tpe)) if context.availability.isAvailable(no) =>
              State.set(checkpoint) *> (
                checkExpr(cond.ifTrue, context, tpe.some),
                checkExpr(cond.ifFalse, context, None)
              ).tupled
            case _ => (yes, no).pure[Check]
    yield checked

  private def checkConditional(
    cond:         Cond,
    context:      CheckContext,
    expectedType: Option[Type]
  ): Check[Term] =
    val childContext = context.independent
    for
      predicate <- checkExpr(cond.cond, childContext, None)
      branches <- checkBranches(cond, childContext, expectedType)
      (yes, no) = branches
      predicateRoots <-
        if !context.availability.isAvailable(predicate) then
          report(
            TypeError.UnresolvableType(predicate, None, phaseName),
            context.provenRootsOf(predicate)
          )
        else
          predicate.typeSpec match
            case Some(tpe)
                if areTypesCompatible(
                  tpe,
                  TypeRef(cond.source, "Bool", stdlibTypeId("Bool")),
                  context.module
                ) =>
              Vector.empty[DiagnosticId].pure[Check]
            case Some(tpe) =>
              report(
                TypeError.TypeMismatch(
                  predicate,
                  TypeRef(cond.source, "Bool", stdlibTypeId("Bool")),
                  tpe,
                  phaseName,
                  None
                )
              )
            case None => report(TypeError.UnresolvableType(predicate, None, phaseName))
      branchRoots <-
        if !context.availability.isAvailable(yes) || !context.availability.isAvailable(no) then
          val unavailable = List(yes, no).filterNot(context.availability.isAvailable)
          val causes      = unavailable.map(context.provenRootsOf)
          val provenRoots =
            if causes.forall(_.nonEmpty) then causes.flatten.toVector.distinct
            else Vector.empty
          report(TypeError.ConditionalBranchTypeUnknown(cond, phaseName), provenRoots)
        else
          (yes.typeSpec, no.typeSpec) match
            case (Some(yesType), Some(noType))
                if !areTypesCompatible(yesType, noType, context.module) =>
              report(TypeError.ConditionalBranchTypeMismatch(cond, yesType, noType, phaseName))
            case (Some(_), Some(_)) => Vector.empty[DiagnosticId].pure[Check]
            case _ => report(TypeError.ConditionalBranchTypeUnknown(cond, phaseName))
    yield
      val resultType = (yes.typeSpec, no.typeSpec) match
        case (Some(yesType), Some(noType)) if areTypesCompatible(yesType, noType, context.module) =>
          yesType.some
        case _ => expectedType.orElse(yes.typeSpec).orElse(no.typeSpec)
      val updated = cond.copy(
        cond     = predicate,
        ifTrue   = yes,
        ifFalse  = no,
        typeSpec = resultType
      )
      invalidResult(updated, (predicateRoots ++ branchRoots).distinct)
  private def extractTypeFnFromCallee(callee: Callee, module: Module): Option[TypeFn] =
    callee match
      case ref: Ref => extractTypeFnFromRef(ref, module)
      case _ => callee.typeSpec.flatMap(extractTypeFn(_, module))

  private def extractTypeFnFromRef(ref: Ref, module: Module): Option[TypeFn] =
    val directType = ref.typeSpec.flatMap(extractTypeFn(_, module))
    directType.orElse {
      ref.resolvedId.flatMap(module.resolvables.lookup).flatMap {
        case value: Typeable => value.typeSpec.flatMap(extractTypeFn(_, module))
        case _ => None
      }
    }

  private def expectedArgumentType(callee: Callee, module: Module): Option[Type] =
    extractTypeFnFromCallee(callee, module).map(_.paramTypes.head)

  private def extractTypeFn(typeSpec: Type, module: Module): Option[TypeFn] =
    TypeQueries.canonical(typeSpec, module.resolvables).collect { case fn: TypeFn => fn }

  private def buildFunctionTypeSpec(
    source:     SourceOrigin,
    params:     List[FnParam],
    returnType: Type
  ): Option[Type] =
    TypeFn.fromParams(source, params, returnType, TypeRef(source, "Unit", stdlibTypeId("Unit")))(
      _.typeSpec
    )

  /** Validate type ascription against computed type */
  private def validateTypeAscription(node: Typeable, module: Module): List[TypeError] =
    // Lambda typeAsc is the return type, not the full function type
    val (ascribed, computed) = (node, node.typeAsc, node.typeSpec) match
      case (_: Lambda, Some(asc), Some(callable)) =>
        (Some(asc), extractTypeFn(callable, module).map(_.returnType))
      case (_, asc, comp) => (asc, comp)
    (ascribed, computed) match
      case (Some(asc), Some(comp)) =>
        if areTypesCompatible(asc, comp, module) then Nil
        else List(TypeError.TypeMismatch(node, asc, comp, phaseName, None))
      case _ => Nil

  private def areTypesCompatible(t1: Type, t2: Type, module: Module): Boolean =
    TypeCompatibility.same(t1, t2, module.resolvables)

  /** Resolves aliases and returns user-defined and native structs as `TypeStruct` values. */
  private def resolveStructType(typeSpec: Type, module: Module): Option[TypeStruct] =
    TypeQueries.canonical(typeSpec, module.resolvables).flatMap {
      case ts: TypeStruct => Some(ts)
      case tr: TypeRef =>
        val resolved = tr.resolvedId
          .flatMap(module.resolvables.lookupType)
          .orElse(module.members.collectFirst { case ts: TypeStruct if ts.name == tr.name => ts })
        resolved match
          case Some(ts: TypeStruct) => Some(ts)
          case Some(td: TypeDef) =>
            td.typeSpec.collect { case ns: NativeStruct =>
              val fields = ns.fields.map { case (name, t) =>
                Field(td.source, Name.synth(name), t)
              }.toVector
              TypeStruct(td.source, None, td.visibility, td.nameNode, fields, td.id)
            }
          case _ => None
      case _ => None
    }

  /** Reject by-name inputs on native and intrinsic declarations, including nested functions, before
    * specialization can remove unused templates.
    */
  private def nativeOrIntrinsicParameterErrors(module: Module): List[TypeError] =
    module.members.flatMap:
      case binding: Bnd =>
        TermTraversal
          .collect(binding.value):
            case lambda: Lambda if DeclarationQueries.hasNativeOrIntrinsicBody(lambda.body) =>
              lambda.params.collect:
                case param if param.evaluation == Evaluation.ByName =>
                  TypeError.ByNameNativeParameter(param, phaseName)
          .flatten
      case _ => Nil

  /** Check parameter annotations on module callables. Native and intrinsic bodies also require an
    * explicit result type.
    */
  private def validateMandatoryAscriptions(member: Member): List[TypeError] = member match
    // Handle Bnd with Lambda (functions and operators)
    case bnd: Bnd =>
      (bnd.meta, bnd.value.terms) match
        case (Some(meta), (lambda: Lambda) :: _) =>
          val returnTypeAsc            = lambda.typeAsc.orElse(bnd.typeAsc)
          val hasNativeOrIntrinsicBody = DeclarationQueries.hasNativeOrIntrinsicBody(lambda.body)

          val isOperator = meta.origin == BindingOrigin.Operator
          val missingTypes = lambda.params.collect:
            case param if param.typeAsc.isEmpty =>
              if isOperator then TypeError.MissingOperatorParameterType(param, bnd, phaseName)
              else TypeError.MissingParameterType(param, bnd, phaseName)

          if !hasNativeOrIntrinsicBody then missingTypes
          else
            val missingResult = Option.when(returnTypeAsc.isEmpty):
              if isOperator then TypeError.MissingOperatorReturnType(bnd, phaseName)
              else TypeError.MissingReturnType(bnd, phaseName)

            missingTypes ++ missingResult
        case _ => Nil

    case _ =>
      Nil
