package mml.mmlclib.semantic

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.*
import mml.mmlclib.semantic.stdlib.ArrayFunctions

/** Checks element borrows and slot transfers in the module lowered by OwnershipAnalyzer. A write to
  * an array ends the borrows of its elements. Structs without cleanup, which ordinary ownership
  * does not track, have an owner here so that moving one into a slot ends its earlier uses. The
  * analysis also checks array initializers and calls to functions borrowed from slots.
  */
private[semantic] object ArrayBorrowAnalysis:

  private type Paths       = Set[OwnershipPath]
  private type Environment = Map[String, Value]

  /** Module and native storage that the functions of each type can write to. */
  private type WritesByType = Map[ConcreteTypeKey, Paths]

  /** One lifetime identifies a borrowed element or an aggregate available for transfer. A fresh
    * read of the same path starts a separate lifetime. Aliases share the original.
    */
  private final class Lifetime(val path: OwnershipPath)

  /** A callable and the values bound to its captures when the closure was created. Inside a Folded
    * environment it only names the callable, and its captures are empty.
    */
  private case class Target(id: CallableIdentity, captures: Environment)

  /** Storage owned by native code. Two calls can return the same array, so all native results share
    * this path.
    */
  private val nativeStorage = OwnershipPath("::native", Nil)

  /** Possible storage paths and callable targets of an expression. Loans identify borrowed
    * elements, including captures. Owners identify transferable aggregates without cleanup. A
    * borrowed aggregate cannot transfer its storage even when no element loan is active.
    *
    * @param targets
    *   Closures that hold their own captures.
    * @param folded
    *   Closures that share merged captures, because closures of one lambda nested in them.
    * @param opaque
    *   The value can be a function that neither targets nor folded lists.
    * @param fromSlot
    *   The value can be a borrowed array element or a part of one. The loans of a closure do not
    *   show this, because they include the loans of its captures.
    */
  private case class Value(
    paths:    Paths         = Set.empty,
    loans:    Set[Lifetime] = Set.empty,
    targets:  List[Target]  = Nil,
    folded:   Folded        = Folded(),
    owners:   Set[Lifetime] = Set.empty,
    borrowed: Boolean       = false,
    opaque:   Boolean       = false,
    fromSlot: Boolean       = false
  ):
    /** The functions that calling this value can run. */
    def callees: List[Target] = targets ++ folded.callees

    def calleeIds: List[CallableIdentity] = (targets.map(_.id) ++ folded.ids).distinct

    /** The targets, and one closure for each lambda that the folded closures can reach. Use these
      * only to look through captures. To call a function, take it from callees: the captures of a
      * folded closure name other closures without their captures.
      */
    def closures: List[Target] = targets ++ folded.closures

    /** A value that no longer refers to an element, after a move or a reported escape. */
    def withoutElement: Value = copy(loans = Set.empty, fromSlot = false)

    /** A value that can be either one. It keeps one closure per lambda, whose captures hold what
      * the closures of both values captured.
      */
    def union(other: Value): Value =
      val both   = targets ++ other.targets
      val merged = mergedCaptures(both)

      Value(
        paths ++ other.paths,
        loans ++ other.loans,
        both.map(_.id).distinct.map(id => Target(id, merged(id))),
        folded.union(other.folded),
        owners ++ other.owners,
        borrowed || other.borrowed,
        opaque || other.opaque,
        fromSlot || other.fromSlot
      )

    /** Storage that calling this value can reach through the captures of its closures. */
    def captured: Paths =
      closures
        .flatMap(_.captures.valuesIterator)
        .flatMap(value => value.paths ++ value.captured)
        .toSet

    /** IDs at the root of every path in this value, including its loans, owners and captures. */
    def storageRoots: Set[String] =
      (paths ++ loans.map(_.path) ++ owners.map(_.path)).map(_.ownerId) ++
        closures.flatMap(_.captures.valuesIterator).flatMap(_.storageRoots)

    /** Applies a change to every path, including captured ones. A lifetime whose path is unchanged
      * keeps its identity.
      */
    def mapPaths(change: OwnershipPath => OwnershipPath): Value =
      def lifetimes(values: Set[Lifetime]): Set[Lifetime] = values.map { value =>
        val path = change(value.path)
        if path == value.path then value else new Lifetime(path)
      }

      def environment(captures: Environment): Environment =
        captures.view.mapValues(_.mapPaths(change)).toMap

      copy(
        paths   = paths.map(change),
        loans   = lifetimes(loans),
        owners  = lifetimes(owners),
        targets = targets.map(target => target.copy(captures = environment(target.captures))),
        folded  = folded.copy(environments = folded.environments.view.mapValues(environment).toMap)
      )

    /** True when the value is a borrowed element that cannot leave the array's scope. Native
      * storage outlives every function, so its loans only end when a slot is replaced.
      */
    def borrowsElement: Boolean = loans.exists(_.path.ownerId != nativeStorage.ownerId)

    def invalidated(writes: Paths): Set[Lifetime] =
      (loans ++ owners).filter(loan => writes.exists(loan.path.atOrBelow))

    /** One component of the value. It keeps the element loans. Owners and targets describe the
      * whole value, and the component's type decides whether it is borrowed.
      */
    def project(step: Projection): Value =
      Value(paths = paths.map(_.project(step)), loans = loans, fromSlot = fromSlot)

    /** Starts a path at the given binding when the value has none, as for a fresh array. An alias
      * keeps the paths of its source.
      */
    def rooted(id: String): Value =
      if paths.nonEmpty then this else copy(paths = Set(OwnershipPath(id, Nil)))

  /** The captures of the closures made from each lambda. Calling one of them can then have the
    * effects of calling any of them.
    */
  private def mergedCaptures(targets: List[Target]): Map[CallableIdentity, Environment] =
    targets.groupMapReduce(_.id)(_.captures) { (a, b) =>
      a ++ b.map((id, value) => id -> a.get(id).fold(value)(_.union(value)))
    }

  /** Leads to a value in the inputs of a call: the position of the input, then a lambda and the
    * name of its capture for each closure on the way. The innermost step comes first. `identify`
    * puts one more step in front: the lambda of a closure at that place, or the role of a path.
    */
  private type Place = List[String | CallableIdentity]

  /** Identifies an active invocation by its function and by how its inputs overlap. Calls with
    * equal keys can receive different storage, or different depths of one structure. Checking the
    * first one covers the others.
    *
    * @param functions
    *   The places that hold a function, with the function's lambda.
    * @param local
    *   One set for each owner of local storage, with the places and the steps where it occurs. The
    *   owner has no name here, so owners that occur in the same places count once. Steps shared by
    *   all paths of an owner are left out.
    * @param module
    *   Module and native storage. It keeps its names because a body can also reach it directly.
    */
  private case class Call(
    id:        CallableIdentity,
    functions: Set[Place],
    borrowed:  Set[Place],
    local:     Set[Set[(Place, OwnershipPath)]],
    module:    Set[(Place, OwnershipPath)]
  ):
    /** True when a path passes through the same field twice, so recursion can extend it forever. */
    def repeatsField: Boolean =
      (local.flatten ++ module).exists((_, path) => beforeRepeat(path).isDefined)

  /** The steps before a path enters a field for the second time. */
  private def beforeRepeat(path: OwnershipPath): Option[List[Projection]] =
    val steps = path.projections
    steps.indices
      .find { i =>
        steps(i) match
          case field: Projection.Field => steps.take(i).contains(field)
          case _ => false
      }
      .map(steps.take)

  /** Replaces the steps from a repeated field with an unknown position. */
  private def bounded(path: OwnershipPath): OwnershipPath =
    beforeRepeat(path).fold(path)(steps => path.copy(projections = steps).below)

  /** Closures whose captures can hold closures of the same lambdas, to any depth. Without ids there
    * are no environments either.
    *
    * @param ids
    *   The lambdas that calling these closures can run.
    * @param environments
    *   The captures of each lambda that these closures can reach, merged from all its closures.
    *   Values in an environment name their closures without captures, because the map has them.
    */
  private case class Folded(
    ids:          List[CallableIdentity]             = Nil,
    environments: Map[CallableIdentity, Environment] = Map.empty
  ):
    /** Closures that can be either one. A lambda in both keeps what both captured. */
    def union(other: Folded): Folded =
      if other.ids.isEmpty then this
      else if ids.isEmpty then other
      else Folded((ids ++ other.ids).distinct, mergedCaptures(closures ++ other.closures))

    /** One closure for each lambda in the map. */
    def closures: List[Target] = environments.map(Target(_, _)).toList

    /** The closures to call. The closures in their captures are folded. */
    def callees: List[Target] = ids.map { id =>
      val captures = environments(id).view.mapValues { value =>
        if value.targets.isEmpty then value
        else value.copy(targets = Nil, folded = Folded(value.targets.map(_.id), environments))
      }
      Target(id, captures.toMap)
    }

  /** Folds the closures of a value when closures of one lambda nest in the captures of its targets.
    * The result has no targets: its folded closures share one merged environment per lambda. Any
    * other value stays as it is.
    *
    * A recursion can capture its previous closure on every call. The nesting would grow each time,
    * and no call would repeat the key of an active one.
    */
  private def foldCopies(value: Value): Value =

    def repeats(closure: Target, outer: Set[CallableIdentity]): Boolean =
      val lambdas = outer + closure.id
      outer(closure.id) || closure.captures.valuesIterator.exists { captured =>
        captured.folded.environments.keysIterator.exists(lambdas) ||
        captured.targets.exists(repeats(_, lambdas))
      }

    def nested(target: Target): List[Target] =
      target :: target.captures.values.toList.flatMap(_.closures).flatMap(nested)

    /** Leaves only the names of the closures in the captures, as Folded requires. */
    def named(captures: Environment): Environment =
      captures.view.mapValues { captured =>
        captured.copy(
          targets = captured.calleeIds.map(Target(_, Map.empty)),
          folded  = Folded()
        )
      }.toMap

    if !value.targets.exists(repeats(_, Set.empty)) then value
    else
      val merged       = mergedCaptures(value.closures.flatMap(nested))
      val environments = merged.view.mapValues(named).toMap
      value.copy(targets = Nil, folded = Folded(value.calleeIds, environments))

  /** Describes a call by its function and by how its inputs overlap. */
  private def identify(id: CallableIdentity, inputs: List[Value], global: String => Boolean): Call =

    // A write that ends the borrow of an element also ends every borrow inside that element.
    // The innermost loans of a value are enough to decide when it expires.
    def innermost(loans: Set[Lifetime]): Paths =
      val paths = loans.map(_.path)
      paths.filterNot(p => p.isExact && paths.exists(other => other != p && other.atOrBelow(p)))

    def reachable(value: Value, place: Place): List[(Place, Value)] =
      val captured = for
        target <- value.closures
        (name, capture) <- target.captures.toList
        entry <- reachable(capture, name :: target.id :: place)
      yield entry
      (place -> value) :: captured

    val values = inputs.zipWithIndex.flatMap((value, i) => reachable(value, List(i.toString)))
    val storage = values.flatMap { (place, value) =>
      List(
        "paths" -> value.paths,
        "loans" -> innermost(value.loans),
        "owners" -> value.owners.map(_.path)
      ).flatMap((role, paths) => paths.toList.map(path => (role :: place) -> path))
    }
    val (module, local) = storage.partition((_, path) => global(path.ownerId))
    val owners = local.groupBy((_, path) => path.ownerId).values.map { uses =>
      val shared = uses
        .map((_, path) => path.projections)
        .reduce((a, b) => a.zip(b).takeWhile(_ == _).map(_._1))
      uses.map { (place, path) =>
        place -> path.copy(ownerId = "", projections = path.projections.drop(shared.size))
      }.toSet
    }

    Call(
      id,
      functions = values.flatMap((place, value) => value.calleeIds.map(_ :: place)).toSet,
      borrowed  = values.collect { case (place, value) if value.borrowed => place }.toSet,
      local     = owners.toSet,
      module    = module.toSet
    )

  /** Evaluating a term yields a value, writes to storage, diagnostics and recursive calls. Moving a
    * value also counts as a write to its storage, except native storage. Writes affect existing
    * lifetimes before the result enters scope.
    */
  private case class Effect(
    value:  Value               = Value(),
    writes: Paths               = Set.empty,
    errors: List[SemanticError] = Nil,
    cycles: Set[Call]           = Set.empty
  ):
    def followedBy(next: Effect): Effect =
      Effect(next.value, writes ++ next.writes, errors ++ next.errors, cycles ++ next.cycles)

    def alternative(other: Effect): Effect =
      followedBy(other).copy(value = value.union(other.value))

    def reject(term: Term, error: OwnershipError, condition: Boolean): Effect =
      if !condition then this
      else
        val expr = Expr(term.source, List(term), typeSpec = term.typeSpec)
        copy(errors = SemanticError.InvalidExpression(expr, error, "ownership-analyzer") :: errors)

    /** Reports an operand that uses an expired lifetime. An ended element borrow and a moved
      * aggregate are separate errors.
      */
    def rejectExpired(term: Term, operand: Value, expired: Set[Lifetime]): Effect =
      reject(term, OwnershipError.InvalidatedElement, operand.loans.exists(expired))
        .reject(term, OwnershipError.MovedIntoArray, operand.owners.exists(expired))

    /** Moves errors to the call when the callee has no written expression for them. Generated code
      * has no span, or a forwarding lambda has the span where the function value was created.
      * Errors at written expressions inside the callee stay there.
      */
    def atCall(site: Term, lambda: Lambda): Effect =
      if errors.isEmpty || site.spanOpt.isEmpty then this
      else
        val creation = lambda.spanOpt.filter(_ => lambda.meta.exists(_.forwardsCall))
        val located = errors.map {
          case error: SemanticError.InvalidExpression
              if error.expr.spanOpt.forall(creation.contains) =>
            error.copy(expr = error.expr.copy(source = site.source.derived))
          case other => other
        }
        copy(errors = located)

  /** Possible writes and returned storage of a recursive function, relative to the arguments and
    * captures of its active call. A recursive call substitutes the new paths, including changes in
    * argument order. Storage captured by an argument can be reached through any capture of the
    * corresponding argument.
    */
  private case class Summary(
    inputs:   List[Value],
    writes:   Paths = Set.empty,
    returned: Paths = Set.empty
  ):
    def covers(other: Summary): Boolean =
      other.writes.subsetOf(writes) && other.returned.subsetOf(returned)

    def include(other: Summary): Summary =
      copy(writes = writes ++ other.writes, returned = returned ++ other.returned)

    /** The effect of a call with other arguments. */
    def at(args: List[Value]): Effect =
      val pairs = inputs.zip(args).flatMap { (source, destination) =>
        List(source.paths -> destination.paths, source.captured -> destination.captured)
      }

      def substitute(paths: Paths): Paths = paths.flatMap { path =>
        val mapped = for
          (source, destination) <- pairs
          prefix <- source if path.atOrBelow(prefix)
          root <- destination
        yield
          // Recursion into a deeper projection could extend the path on every call. Cover the
          // whole subtree below the new argument so the set of possible paths can stabilize.
          if root.atOrBelow(prefix) && root != prefix then
            if path == prefix then root else root.below
          else path.replacePrefix(prefix, root)

        // Global storage can still be reached when no argument supplies a new path.
        if mapped.isEmpty then Set(path) else mapped.toSet
      }

      Effect(Value(paths = substitute(returned)), substitute(writes))

  /** Lexical bindings, the lifetimes ended by earlier writes, active calls and the owners of
    * storage supplied to the innermost call. While the module values are being computed, globals
    * holds the ones already known. While the writes of functions used as values are being computed,
    * writesByType holds the ones already found.
    */
  private case class Scope(
    bindings:     Environment          = Map.empty,
    expired:      Set[Lifetime]        = Set.empty,
    calls:        Map[Call, Summary]   = Map.empty,
    incoming:     Set[String]          = Set.empty,
    globals:      Option[Environment]  = None,
    writesByType: Option[WritesByType] = None
  ):
    /** Names the storage of a local binding. A recursive call can receive storage from the same
      * binding in several of its callers, so take the first name that none of them uses.
      */
    @scala.annotation.tailrec
    final def root(id: String): String = if incoming.contains(id) then root(s"$id'") else id

    /** Ends the lifetimes of borrowed elements and owned aggregates at or below the writes. */
    def after(writes: Paths): Scope =
      if writes.isEmpty then this
      else copy(expired = expired ++ bindings.valuesIterator.flatMap(_.invalidated(writes)))

    def use(term: Term, value: Value): Effect =
      Effect(value).rejectExpired(term, value, expired)

  private type DiscoverReturns =
    (Module, CallableValues) => Map[CallableIdentity, ReturnContract]

  /** Returns the errors found in the lowered module. Lowering has already inserted cleanup, so
    * destructors that write to arrays appear in evaluation order. The lowered lambdas are new
    * instances, so discover their callable targets and return contracts again.
    */
  def check(module: Module, discover: DiscoverReturns): List[SemanticError] =
    val bindings = module.members.collect {
      case b: Bnd if !DeclarationQueries.isGenericFunction(b) => b
    }
    val analysis = Analysis(module, bindings, discover)
    // Analyze a module only if one of its functions can produce or replace a borrowed element.
    // FIXME: a function value from native code can also replace one. A module that reaches array
    // slots only through such a value is skipped, and a use of an ended borrow is accepted.
    // See finding 15 in context/tasks/intrinsic-arrays.md.
    // Intrinsics have no body to check. Check array_new at each call: its by-name argument belongs
    // to that call, and the function alone would mix initializers from unrelated calls.
    if bindings.exists(analysis.needsLoans) then
      val errors = bindings.filterNot(ArrayFunctions.isLibrary).flatMap(analysis.checkBinding)
      withoutRepeats(errors)
    else Nil

  /** Keeps one error for each problem at a written expression. Generated scopes around the
    * expression can observe the same escape. Their cleanup also ends the element's borrow, which
    * adds an expiry error where the escape already explains the mistake.
    */
  private def withoutRepeats(errors: List[SemanticError]): List[SemanticError] =
    val escapeSpans = errors.collect {
      case SemanticError.InvalidExpression(expr, OwnershipError.ElementEscape, _) => expr.spanOpt
    }.flatten
    errors
      .distinctBy {
        case error @ SemanticError.InvalidExpression(expr, problem, _) =>
          expr.spanOpt.map(_ -> problem).toRight(error)
        case error => error.asLeft
      }
      .filter {
        case SemanticError.InvalidExpression(expr, OwnershipError.InvalidatedElement, _) =>
          !expr.spanOpt.exists(escapeSpans.contains)
        case _ => true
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
      * a global, excludes a function and its callers. Every call evaluates its callee's body again,
      * so skipping these bodies keeps long scalar call chains cheap.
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
      param.typeSpec.orElse(param.typeAsc).exists(aggregateWithoutCleanup)

    /** Bind arguments to their local names. Only structs without cleanup need more than a root
      * path. A function parameter borrows such a struct unless it consumes it. A let binding or
      * consuming parameter owns a fresh one, so that moving it into a slot ends its earlier uses.
      */
    private def bind(
      scope:        Scope,
      params:       List[FnParam],
      args:         List[Value],
      localBinding: Boolean
    ): Scope =
      val incoming = params.zip(args).flatMap { (param, arg) =>
        param.id.map { id =>
          val value   = arg.rooted(scope.root(id))
          val borrows = !localBinding && !param.consuming
          val bound =
            // A borrowed element keeps its loan, which already prevents a transfer.
            if !passesAggregate(param) || value.borrowsElement then value
            else if borrows then value.copy(borrowed = true)
            // Forwarding an aggregate preserves the caller's borrow or owner until the transfer.
            else if value.borrowed || value.owners.nonEmpty then value
            else value.copy(owners = value.paths.map(new Lifetime(_)))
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
    private def closure(lambda: Lambda, scope: Scope): Value =
      val captures = lambda.captures.flatMap { capture =>
        for
          id <- capture.ref.resolvedId
          value <- capturedValue(lambda, capture.ref, scope)
        yield
          val transferred = lambda.meta.exists(_.transferredCaptures.contains(id))
          // A partial application cannot take a borrowed element. Its creation reports the escape.
          if takesElement(lambda, id, value) then id -> value.withoutElement
          else if !transferred && capture.ref.typeSpec.exists(aggregateWithoutCleanup) then
            id -> value.copy(borrowed = true)
          else id -> value
      }.toMap
      Value(
        loans   = captures.valuesIterator.flatMap(_.loans).toSet,
        owners  = captures.valuesIterator.flatMap(_.owners).toSet,
        targets = List(Target(CallableIdentity(lambda), captures))
      )

    /** The value behind a capture. A closure inside a recursive function can capture that function,
      * which has no binding there. Its value is then the closure of the enclosing function.
      */
    private def capturedValue(lambda: Lambda, ref: Ref, scope: Scope): Option[Value] =
      def enclosing: Option[Value] =
        values
          .lambdas(ref)
          .filter(encloses(_, lambda))
          .map(closure(_, scope))
          .reduceOption(_.union(_))

      ref.resolvedId.flatMap(scope.bindings.get).orElse(enclosing)

    /** True when a partial application would own an element that the captured value borrows. */
    private def takesElement(lambda: Lambda, captureId: String, value: Value): Boolean =
      value.borrowsElement && lambda.meta.exists { meta =>
        meta.forwardsCall && meta.transferredCaptures.contains(captureId)
      }

    private def encloses(outer: Lambda, inner: Lambda): Boolean =
      nestedLambdas.get(CallableIdentity(outer)).exists(_.contains(CallableIdentity(inner)))

    /** The lambdas at any depth in the body of each function, including those inside its bindings.
      * The scope of a binding is not a function, so it has no entry of its own.
      */
    private lazy val nestedLambdas: Map[CallableIdentity, Set[CallableIdentity]] =
      def lambdas(term: Term): List[Lambda] =
        TermTraversal.collect(term) { case lambda: Lambda => lambda }

      bindings
        .flatMap(binding => lambdas(binding.value))
        .filterNot(_.meta.exists(_.isBindingScope))
        .map(outer => CallableIdentity(outer) -> lambdas(outer.body).map(CallableIdentity(_)).toSet)
        .toMap

    /** Check one declaration without caller assumptions, including uncalled functions. */
    def checkBinding(binding: Bnd): List[SemanticError] =
      effect(binding, Scope(expired = expiredModuleLoans)).errors

    /** The effect of an initializer, or of one call to a function with unknown arguments. */
    private def effect(binding: Bnd, scope: Scope): Effect =
      ApplicationQueries.lambdaInitializer(binding.value) match

        case Some(lambda)
            if DeclarationQueries.hasNativeOrIntrinsicBody(lambda.body) || isConstructor(lambda) =>
          Effect()

        case Some(lambda) => body(lambda, lambda.params.map(_ => Value()), scope)

        case None =>
          val result = evaluate(binding.value, scope)
          result.reject(binding.value, OwnershipError.ElementEscape, result.value.borrowsElement)

    /** Module values that share storage with something else, such as another module value, one of
      * its fields, or storage that native code owns. Their names refer to the same storage, so a
      * write through one expires the borrows of the others. Initializers run in source order, so
      * each one sees the earlier values.
      */
    private lazy val globalValues: Environment =
      bindings.foldLeft(Map.empty[String, Value]) { (known, binding) =>
        val value = for
          id <- binding.id
          tpe <- binding.typeSpec
          if sharesStorage(tpe) && !isFunction(tpe)
          // writesByType is computed from these values, so it is empty here. The writes of a native
          // call could only remove a loan that the initializer uses after it ended, and
          // checkBinding reports that use.
          scope   = Scope(globals = known.some, writesByType = Map.empty.some)
          initial = evaluate(binding.value, scope).value
          // checkBinding rejects a module value that borrows an element of an MML array.
          loans = if initial.borrowsElement then Set.empty[Lifetime] else initial.loans
          if initial.paths.nonEmpty || loans.nonEmpty
        yield id -> Value(initial.paths + OwnershipPath(id, Nil), loans)
        known ++ value
      }

    /** Borrows of native storage held by module values, if any function in the module can end them.
      * Functions can run in any order, so such a value cannot be used at all.
      */
    private lazy val expiredModuleLoans: Set[Lifetime] =
      val loans = globalValues.values.flatMap(_.loans).toSet
      if loans.isEmpty then Set.empty
      else
        val scope  = Scope(globals = globalValues.some)
        val writes = bindings.filterNot(ArrayFunctions.isLibrary).flatMap(effect(_, scope).writes)
        loans.filter(loan => writes.exists(loan.path.atOrBelow))

    private def expiredGlobals(scope: Scope): Set[Lifetime] =
      if scope.globals.isDefined then Set.empty else expiredModuleLoans

    private def isFunction(tpe: Type): Boolean =
      TypeQueries.canonical(tpe, index).exists(_.isInstanceOf[TypeFn])

    /** Adds the possible targets of a function value that has none yet, from the values that reach
      * the term anywhere in the module. A local name can be a parameter of a function checked
      * without a caller. It then stands for the callers in this module. A recursive function has no
      * binding in its own body, so its name also takes the borrows that it captures.
      */
    private def callable(term: Term, value: Value, scope: Scope): Value =
      val function = TypeQueries.valueType(term, index).exists(isFunction)
      if !function || value.opaque || value.callees.nonEmpty then value
      else
        val closures = values.lambdas(term).map(closure(_, scope))
        val targets  = closures.flatMap(_.targets)
        val local = term match
          case ref: Ref => ref.qualifier.isEmpty && ref.resolvedId.exists(scope.bindings.contains)
          case _ => false
        value.copy(
          loans   = value.loans ++ closures.flatMap(_.loans),
          targets = targets,
          owners  = value.owners ++ closures.flatMap(_.owners),
          opaque  = targets.isEmpty || (!local && !values.hasOnlyKnownLambdas(term))
        )

    /** Reads a binding or a struct field. A name outside the lexical scope belongs to the module
      * and is rooted at its own storage.
      */
    private def reference(ref: Ref, scope: Scope): Effect = ref.qualifier match

      case Some(owner) =>
        val result = evaluate(owner, scope)
        // A copied scalar is independent. A pointer field can still borrow the element's data.
        val field =
          if ref.typeSpec.exists(scalar) then Value()
          else ref.resolvedId.fold(result.value)(id => result.value.project(Projection.Field(id)))
        val value = field.copy(borrowed = ref.typeSpec.exists(aggregateWithoutCleanup))
        result.copy(value = callable(ref, value, scope))

      case None =>
        val value = ref.resolvedId.fold(Value()) { id =>
          scope.bindings.getOrElse(
            id,
            scope.globals
              .getOrElse(globalValues)
              .getOrElse(id, Value())
              .copy(borrowed = ref.typeSpec.exists(aggregateWithoutCleanup))
              .rooted(id)
          )
        }
        scope.use(ref, callable(ref, value, scope))

    /** Evaluates an initializer, then a body whose parameters are bound to its result. The body
      * cannot return a borrowed element of storage that these parameters own. An initializer that
      * uses an expired lifetime reports it, so uses of the bound result do not repeat the error.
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
      val locals = parameters.flatMap(_.id).map(scope.root).toSet
      val init   = evaluate(initializer, scope)
      val native = init.value.paths.exists(_.ownerId == nativeStorage.ownerId)
      val own    = if ownsSome && native then locals.map(OwnershipPath(_, Nil)) else Set.empty
      val value = init.value.copy(
        paths  = init.value.paths ++ own,
        loans  = init.value.loans -- scope.expired,
        owners = init.value.owners -- scope.expired
      )
      val bound   = bind(scope.after(init.writes), parameters, List(value), localBinding)
      val result  = evaluate(body, bound)
      val escaped = result.value.loans.filter(loan => locals.contains(loan.path.ownerId))
      val held    = result.value.copy(loans = result.value.loans -- escaped)
      // The enclosing scopes check the remaining loans. The escape is reported here.
      val remaining = if escaped.nonEmpty && held.loans.isEmpty then held.withoutElement else held
      init.followedBy(
        result
          .copy(value = remaining)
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
        val captured = closure(lambda, scope)
        val forwards = lambda.meta.exists(_.forwardsCall)
        val moves    = lambda.isMove && !forwards && captured.borrowsElement
        val takes = lambda.captures.map(_.ref).exists { ref =>
          ref.resolvedId.exists { id =>
            capturedValue(lambda, ref, scope).exists(takesElement(lambda, id, _))
          }
        }
        val creation = scope
          .use(lambda, captured)
          .copy(value = if moves then captured.withoutElement else captured)
          .reject(lambda, OwnershipError.ElementEscape, moves || takes)

        // A local function must obey the return rules even if it is never called.
        val deferred =
          if forwards then Nil
          else body(lambda, lambda.params.map(_ => Value()), scope).errors

        // A struct without cleanup is copied into the environment and stays usable outside it.
        val moved = StorageOnlyDestruction
          .ownedCaptures(lambda)
          .map(_.ref)
          .filterNot(_.typeSpec.exists(aggregateWithoutCleanup))
          .flatMap(_.resolvedId)
          .flatMap(scope.bindings.get)
        creation.copy(writes = movedPaths(moved), errors = creation.errors ++ deferred)

      case destruction: Destruction => release(destruction, scope)

      case _ => Effect()

    /** The module's move closures, keyed by environment layout ID. */
    private lazy val environments: Map[String, Lambda] =
      bindings
        .flatMap(b => TermTraversal.collect(b.value) { case l: Lambda if l.isMove => l })
        .flatMap(lambda => lambda.meta.flatMap(_.envLayoutId).map(_ -> lambda))
        .toMap

    /** Applies the writes made by destructors while a closure is released. Each environment
      * destroys the values it owns. Its generated destructor lists them only after ownership
      * analysis, so find them on the lambda. A closure of unknown origin can have any environment
      * in the module.
      */
    private def release(destruction: Destruction, scope: Scope): Effect =

      def run(targetId: String): Effect =
        index
          .lookup(targetId)
          .collect { case b: Bnd => b }
          .flatMap(b => ApplicationQueries.lambdaInitializer(b.value))
          .fold(Effect()) { destructor =>
            val target = Target(CallableIdentity(destructor), Map.empty)
            // Check the destructor's own body at its declaration. Only its writes apply here.
            invoke(target, List(Value()), destruction, scope).copy(value = Value(), errors = Nil)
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
          .rejectExpired(expr, result.value, result.value.invalidated(later.writes))
      }

      val function = stages.headOption.fold(Effect())(stage => evaluate(stage.callee, caller))
      val pending  = argumentsLastFirst.reverse.map((expr, result) => expr -> result.value)
      val (calls, _) = stages.foldLeft((function, pending)) { case ((prior, remaining), stage) =>
        val (supplied, rest) = remaining.splitAt(stage.applications.size)
        val checked = supplied.foldLeft(prior) { case (result, (expr, value)) =>
          result.rejectExpired(expr, value, value.invalidated(prior.writes))
        }
        val args    = supplied.map(_._2)
        val current = caller.after(prior.writes)
        val callee  = callable(stage.callee, prior.value, current)
        (checked.followedBy(invokeStage(stage, callee, args, current)), rest)
      }
      val result = arguments.followedBy(calls)
      result.copy(value = callable(app, result.value, scope))

    /** Invokes the possible targets of one stage as alternatives. An opaque callee adds unknown
      * effects. A function borrowed from an array slot must have a known, reusable contract.
      */
    private def invokeStage(
      stage:  CallStages.Stage,
      fn:     Value,
      args:   List[Value],
      caller: Scope
    ): Effect =
      val inputs = stage.arguments.map(_.typeSpec).zip(args)

      // An MML function cannot return a value that it borrows. A function that native code supplied
      // can return part of an argument.
      val native   = fn.paths.exists(_.ownerId == nativeStorage.ownerId)
      val returned = if native then nativeValue(inputs, stage.result.typeSpec) else Value()
      val external = Option.when(fn.opaque || fn.callees.isEmpty)(
        unknown(inputs, stage.result, caller).copy(value = returned)
      )
      val invoked = (fn.callees.map(invoke(_, args, stage.result, caller)) ++ external)
        .reduceOption(_.alternative(_))
        .getOrElse(Effect())

      // The callee would own or store an element that these operands borrow.
      val escaping = stage.arguments.zip(args).zipWithIndex.collect {
        case ((operand, value), position)
            if value.borrowsElement && fn.callees.exists(keepsArgument(_, position)) =>
          operand
      }

      escaping
        .foldLeft(invoked)(_.reject(_, OwnershipError.ElementEscape, true))
        .reject(
          stage.callee,
          OwnershipError.ParameterOwnershipMismatch,
          fn.fromSlot && (fn.opaque || fn.callees.isEmpty)
        )
        .reject(
          stage.callee,
          OwnershipError.CallRequiresOwnership,
          fn.fromSlot && fn.callees.exists(_.id.lambda.meta.exists(_.transferredCaptures.nonEmpty))
        )

    /** True when the callee takes ownership of an argument, or stores it in a new struct. */
    private def keepsArgument(target: Target, position: Int): Boolean =
      val lambda = target.id.lambda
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
    private def suppliedSlots(args: List[(Option[Type], Value)]): List[(OwnershipPath, Type)] =
      for
        (tpe, value) <- args
        (steps, element) <- tpe.toList.flatMap(slots(_))
        path <- value.paths
      yield steps.foldLeft(path)(_.project(_)) -> element

    /** Effects of a call whose body cannot be inspected, because the target is unknown or native.
      * It can replace any slot in its array arguments and call every function in them. A function
      * argument with known targets runs those, with writes to their captures and parameters. All
      * other functions are found by type: one in a struct field or an array slot, or a function
      * argument that can be an unknown one. Of those, only writes to module and native storage
      * apply. The effect has no value.
      */
    private def unknown(args: List[(Option[Type], Value)], site: Term, scope: Scope): Effect =
      val callbacks = args.flatMap((_, value) => value.callees).map { target =>
        val effect = invokeUninspected(target, args, site, scope)
        // The callback's own body is checked where the closure is created. Only this call shows
        // which storage the parameters share with its captures.
        val expired = effect.errors.collect {
          case error @ SemanticError.InvalidExpression(_, OwnershipError.InvalidatedElement, _) =>
            error
        }
        effect.copy(errors = expired)
      }

      val held     = args.flatMap(heldFunctionTypes(_, _)).distinct
      val stored   = held.flatMap(scope.writesByType.getOrElse(writesByType).getOrElse(_, Nil))
      val replaced = suppliedSlots(args).map((path, _) => path)
      callbacks.foldLeft(Effect(writes = (replaced ++ stored).toSet))(_.followedBy(_))

    /** One call that uninspected code makes to a function, with storage from its own arguments. */
    private def invokeUninspected(
      target: Target,
      args:   List[(Option[Type], Value)],
      site:   Term,
      scope:  Scope
    ): Effect =
      val inputs = target.id.lambda.params.map { param =>
        // The caller hands over what a consuming parameter receives.
        if param.consuming then Value() else nativeValue(args, param.typeSpec)
      }
      invoke(target, inputs, site, scope).copy(value = Value())

    /** Types of the functions that an argument can hold without naming them as its targets. */
    private def heldFunctionTypes(tpe: Option[Type], value: Value): List[ConcreteTypeKey] =
      tpe.toList
        .filterNot(isFunction(_) && !value.opaque)
        .flatMap(TypeQueries.parts(_, index))
        .filter(isFunction)
        .flatMap(ConcreteTypeKey.from(_, index).toOption)

    /** The storage that a call can write to when it runs functions of a type that it holds. Such a
      * function can make a call of the same kind, so repeat until no type gains a write. Its
      * captures are unknown and it owns them, so its writes to them end no borrow. A write to an
      * argument of the call is within the slots that `unknown` replaces.
      */
    private lazy val writesByType: WritesByType =
      @scala.annotation.tailrec
      def complete(known: WritesByType): WritesByType =
        val scope = Scope(globals = globalValues.some, writesByType = known.some)
        val next = functionsByType.view.mapValues {
          _.flatMap { lambda =>
            val target = Target(CallableIdentity(lambda), Map.empty)
            invokeUninspected(target, Nil, lambda, scope).writes
          }.filter(path => global(path.ownerId)).toSet
        }.toMap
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
        lambda <- collect { case lambda: Lambda => lambda }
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
    private def nativeValue(args: List[(Option[Type], Value)], tpe: Option[Type]): Value =
      tpe
        .filter(sharesStorage)
        .fold(Value()) { held =>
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
          val loans  = (elements ++ native).map(path => new Lifetime(path.reachable))
          Value(
            paths    = paths.map(_.reachable).toSet,
            loans    = args.flatMap((_, value) => value.loans).toSet ++ loans,
            fromSlot = elements.nonEmpty || shared.exists((_, value) => value.fromSlot)
          )
        }

    /** Check transfers at a call, then apply the callee's effects in its captured environment. */
    private def invoke(target: Target, args: List[Value], site: Term, scope: Scope): Effect =

      val lambda = target.id.lambda
      val fillsSlots = IntrinsicBody.operation(lambda).exists {
        case ArrayOp.Literal | ArrayOp.Set | ArrayOp.UnsafeSet => true

        case ArrayOp.Get | ArrayOp.UnsafeGet | ArrayOp.Length | ArrayOp.Empty | ArrayOp.Init |
            ArrayOp.Clone | ArrayOp.Destroy =>
          false
      }
      val consumed = lambda.params.zip(args).filter((param, _) => param.consuming)
      // A struct without cleanup keeps value semantics in ordinary calls. Its lifetime ends at the
      // slot transfer, including a transfer inside a function reached through this call. Storing a
      // borrowed one is an error, and moves nothing.
      val moved = consumed.collect {
        case (param, value) if !passesAggregate(param) || (fillsSlots && !value.borrowed) => value
      }
      val owners          = consumed.flatMap((_, value) => value.owners)
      val storesSameTwice = fillsSlots && owners.distinct.size != owners.size
      val storesBorrowed  = fillsSlots && consumed.exists((_, value) => value.borrowed)
      val transfers = Effect(writes = movedPaths(moved))
        .reject(site, OwnershipError.BorrowedSink, storesBorrowed)
        .reject(site, OwnershipError.MovedIntoArray, storesSameTwice)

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
          val value  = if owned then Value() else nativeValue(inputs, site.typeSpec)
          unknown(inputs, site, scope).copy(value = value)

        case _ =>
          body(lambda, received, scope.copy(bindings = target.captures)).atCall(site, lambda)

      val value =
        // Returning a struct without cleanup copies it. The copy keeps any element loans. A
        // borrowed struct stays an alias of its source, so moving the source also ends the result.
        if site.typeSpec.exists(aggregateWithoutCleanup) && !result.value.borrowed then
          result.value.copy(paths = Set.empty, owners = Set.empty)
        // Owned storage starts a fresh lifetime in the caller. Two calls to one factory can
        // return distinct values from the same local binding.
        else if owned then result.value.copy(paths = Set.empty)
        else result.value
      transfers.followedBy(result.copy(value = value))

    /** True when every function that an initializer returns has no captures, so slots can share it,
      * or comes from a captured callable that passes the same check, such as a by-name operand. A
      * captured callable without a known target is accepted, because an MML function cannot return
      * a closure that it borrows, and each call checks the callable it supplies. False for a known
      * closure with captures: each slot needs its own.
      *
      * Folded closures can supply each other. A callable that is already being checked adds no
      * function of its own, so it passes, and the others decide.
      *
      * @param active
      *   The callables being checked.
      */
    private def suppliesFunction(
      target: Target,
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
    private def movedPaths(values: List[Value]): Paths =
      values.flatMap(_.paths).filterNot(_.ownerId == nativeStorage.ownerId).toSet

    /** Module storage and native storage, which a function can reach without an argument. */
    private def global(ownerId: String): Boolean =
      ownerId == nativeStorage.ownerId || index.lookup(ownerId).exists(_.isInstanceOf[Bnd])

    /** Check each use in the callee with its argument and capture paths. A recursive call whose
      * inputs overlap as they do in an active call takes that call's effects. The active call
      * repeats until those effects stop growing.
      */
    private def body(lambda: Lambda, args: List[Value], scope: Scope): Effect =

      val id = CallableIdentity(lambda)
      if scalarBodies(id) then Effect()
      else
        // A capture has no binding when this function is checked apart from the scope that created
        // the closure, or when it is a recursive function still being defined. Root it at its own
        // name, as `reference` does for an unbound name.
        val captures = lambda.captures.flatMap { capture =>
          capture.ref.resolvedId.map(id => id -> scope.bindings.get(id))
        }
        val supplied = args ++ captures.flatMap((_, value) => value)
        val callee   = scope.copy(incoming = supplied.flatMap(_.storageRoots).toSet)

        // A call without arguments still supplies Unit, which has no parameter to bind.
        val parameters = lambda.params.zip(args).map { (param, value) =>
          param.id.fold(value)(id => value.rooted(callee.root(id)))
        }
        val captured = captures.map((id, value) => value.getOrElse(Value()).rooted(id))
        val rooted   = (parameters ++ captured).map(foldCopies)

        // Inputs that keep growing relative to each other would never repeat a key. When a function
        // that is already active receives such inputs, give up the exact position of the growing
        // paths and check the body with that approximation.
        val exact   = identify(id, rooted, global)
        val grows   = exact.repeatsField && scope.calls.keysIterator.exists(_.id == id)
        val inputs  = if grows then rooted.map(_.mapPaths(bounded)) else rooted
        val current = if grows then identify(id, inputs, global) else exact

        scope.calls.get(current) match

          case Some(summary) =>
            val effect = summary.at(inputs)
            effect.copy(cycles = Set(current))

          case None =>
            val (arguments, rest) = inputs.splitAt(parameters.size)
            val rebound = captures.zip(rest).collect { case ((id, Some(_)), value) =>
              id -> value
            }
            // The call or closure creation checks each incoming lifetime at its source.
            // Only writes inside this body can invalidate its parameters and captures here.
            // Any function can use a module value, so its ended borrows stay in force.
            val entry =
              callee.copy(expired = expiredGlobals(scope), bindings = scope.bindings ++ rebound)
            val local = bind(entry, lambda.params, arguments, localBinding = false)

            // The caller cannot name storage that this body created.
            val roots = inputs.flatMap(_.storageRoots).toSet
            def visible(paths: Paths): Paths =
              paths.filter(path => roots.contains(path.ownerId) || global(path.ownerId))

            @scala.annotation.tailrec
            def loop(summary: Summary): Effect =
              val result = evaluate(
                lambda.body,
                local.copy(calls = local.calls.updated(current, summary))
              )
              val next = Summary(inputs, visible(result.writes), visible(result.value.paths))
              if result.cycles.contains(current) && !summary.covers(next) then
                loop(summary.include(next))
              else
                val forwards = lambda.meta.exists(_.forwardsCall)
                val escaped  = !forwards && result.value.borrowsElement
                // Report an escape at the innermost body that returns the element.
                val value =
                  if escaped then result.value.withoutElement else result.value
                result
                  .copy(value = value, writes = next.writes, cycles = result.cycles - current)
                  .reject(lambda.body, OwnershipError.ElementEscape, escaped)

            loop(Summary(inputs))

    /** Effects of an array operation on its receiver, the first argument. Reading a non-scalar
      * element starts a loan. An update writes the slot, then destroys the old element. Replacing a
      * scalar releases nothing, so it has no effect here. Clone and destruction run the element's
      * own operation. Init checks that its second argument supplies an independent value for each
      * slot.
      */
    private def intrinsic(
      i:       IntrinsicImpl,
      element: Option[Type],
      args:    List[Value],
      site:    Term,
      scope:   Scope
    ): Effect =
      val receiver = args.headOption.getOrElse(Value())
      val slot     = receiver.project(Projection.Element)

      i.operation match

        case ArrayOp.Get | ArrayOp.UnsafeGet if !site.typeSpec.exists(scalar) =>
          Effect(slot.copy(loans = slot.loans ++ slot.paths.map(new Lifetime(_)), fromSlot = true))

        case ArrayOp.Set | ArrayOp.UnsafeSet if element.exists(scalar) => Effect()

        case ArrayOp.Set | ArrayOp.UnsafeSet =>
          Effect(writes = slot.paths).followedBy(elementEffect(i, slot, site, scope))

        case ArrayOp.Clone | ArrayOp.Destroy => elementEffect(i, slot, site, scope)

        case ArrayOp.Init =>
          // The initializer must remain callable after each invocation. Except for functions
          // without captures, every non-scalar slot needs an independent owned result, including
          // structs that require no cleanup.
          val callback = args.lift(1).getOrElse(Value())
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
            .map(invoke(_, List(Value()), site, scope))
            .reduceOption(_.alternative(_))
            .getOrElse(Effect())

          val capturedPaths = targets.flatMap(_.captures.values.flatMap(_.paths)).toSet
          val result        = invocation.value
          val reused = result.borrowed || result.paths.exists { path =>
            capturedPaths.exists(path.atOrBelow) ||
            index.lookup(path.ownerId).exists(_.isInstanceOf[Bnd])
          }
          val changedCapture = callback.invalidated(invocation.writes).nonEmpty
          val needsOwner     = element.exists(!scalar(_))

          // Keep the callback's effects. The expression returns the new array, so the
          // element's paths and loans stop here.
          invocation
            .copy(value = Value())
            .reject(
              site,
              OwnershipError.InvalidArrayInitializer,
              invalidContract || result.borrowsElement || changedCapture ||
                (needsOwner && !sharesFunction && (targets.isEmpty || callback.opaque || reused))
            )

        // Scalar elements are copied. A literal's transfers are checked at its call.
        case ArrayOp.Get | ArrayOp.UnsafeGet | ArrayOp.Length | ArrayOp.Empty | ArrayOp.Literal =>
          Effect()

    /** Applies the element's Clone member or destructor and discards its result. Clone borrows the
      * source element for the call. Destruction consumes a displaced or released value, so it
      * starts no loan on the slot.
      */
    private def elementEffect(i: IntrinsicImpl, slot: Value, site: Term, scope: Scope): Effect =
      val member = for
        id <- i.elementHelper
        binding <- index.lookup(id).collect { case b: Bnd => b }
        lambda <- ApplicationQueries.lambdaInitializer(binding.value)
      yield lambda
      member.fold(Effect()) { lambda =>
        val loans =
          if i.operation == ArrayOp.Clone then slot.paths.map(new Lifetime(_))
          else Set.empty[Lifetime]
        invoke(
          Target(CallableIdentity(lambda), Map.empty),
          List(slot.copy(loans = loans)),
          site,
          scope
        ).copy(value = Value())
      }
