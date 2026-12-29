package mml.mmlclib.semantic

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{
  ApplicationQueries,
  ConcreteTypeKey,
  IntrinsicBody,
  NativeTypeQueries,
  TypeMemoryQueries,
  TypeQueries
}

/** Resolved value flow preserves callable ownership through bindings, returns, and arguments. */
final case class CallableValues private (
  bindings:                       Map[String, List[Expr]],
  private val lexicalBindings:    Map[String, List[Expr]],
  index:                          ResolvablesIndex,
  recovery:                       ValueAvailability,
  private val slotSources:        Map[ConcreteTypeKey, List[CallableValues.SlotSource]] = Map.empty,
  private val externalParameters: Set[String]                                           = Set.empty,
  private val nativeInputs:       Set[ConcreteTypeKey]                                  = Set.empty
):

  /** Supplied arguments retain the substitutions and cycle guard from their call site. */
  private case class LexicalValue(
    value:       Expr,
    environment: Map[String, LexicalValue],
    seen:        Set[String]
  )

  private case class Origin(
    lambda:      Lambda,
    supplied:    List[LexicalValue]        = Nil,
    environment: Map[String, LexicalValue] = Map.empty
  ):
    def remainingParams: List[FnParam] = lambda.params.drop(supplied.size)

    /** A nullary callable's synthetic Unit input has no consuming source parameter. */
    def parameterOwnership: List[Boolean] =
      if lambda.params.isEmpty then List(false).drop(supplied.size)
      else remainingParams.map(_.consuming)

  /** A binding, and the part of its value that is being resolved. */
  private type Lookup = (String, Access)

  /** Known targets remain usable beside unknown alternatives. Back edges name enclosing lookups of
    * forwarded values whose incoming sources are still being resolved.
    */
  private case class OriginResult(
    known:      List[Origin],
    unknown:    Boolean,
    references: List[Ref]   = Nil,
    backEdges:  Set[Lookup] = Set.empty
  ):

    def complete: Boolean = !unknown && backEdges.isEmpty

    def ++(other: OriginResult): OriginResult =
      OriginResult(
        known ++ other.known,
        unknown || other.unknown,
        references ++ other.references,
        backEdges ++ other.backEdges
      )

    def flatMap(f: Origin => OriginResult): OriginResult =
      known.map(f).foldLeft(OriginResult(Nil, unknown, backEdges = backEdges))(_ ++ _)

    /** A forwarding cycle needs a concrete source or a dependency on an enclosing cycle. */
    def closeForwarding(lookup: Lookup): OriginResult =
      if !backEdges.contains(lookup) then this
      else
        val remaining = backEdges - lookup
        copy(unknown = unknown || (known.isEmpty && remaining.isEmpty), backEdges = remaining)

    /** Without a known target there is no inferred parameter contract to compare. Nullary targets
      * accept only erased Unit. Otherwise the targets must be complete and agree on which
      * parameters consume their arguments. Result ownership is checked independently.
      */
    def hasConsistentParameterOwnership: Boolean =
      known.forall(_.lambda.params.isEmpty) ||
        (complete && known.map(_.parameterOwnership).distinct.size <= 1)

  private val unknownOrigins = OriginResult(Nil, unknown = true)

  /** The projections still to apply to a value, consumed from the head when a constructor is
    * reached. Reading an element sets fromSlot. The contract of a value from a slot cannot rely on
    * observed calls alone when a parameter in externalParameters supplies it.
    */
  private case class Access(steps: List[Projection] = Nil, fromSlot: Boolean = false):
    def field(id: String): Access = copy(steps = Projection.Field(id) :: steps)
    def element:           Access = Access(Projection.Element :: steps, fromSlot = true)
    def tail:              Access = copy(steps = steps.drop(1))
    def root:              Access = copy(steps = Nil)

    /** A reference names the result only when no projection remains to apply to its value. `p.f`
      * names it, while its qualifier `p` names the enclosing struct.
      */
    def retain(ref: Ref, result: OriginResult): OriginResult =
      if steps.isEmpty then result.copy(references = ref :: result.references) else result

  /** Identifies a selected struct field by declaration ID. A field of a native struct has none, so
    * its name stands in.
    */
  private def fieldId(ref: Ref): String = ref.resolvedId.getOrElse(ref.name)

  /** The field IDs of a struct in declaration order, as `fieldId` gives them. */
  private def fieldIds(struct: Type): List[Option[String]] =
    TypeQueries.declaration(struct, index) match
      case Some(declared: TypeStruct) => declared.fields.toList.map(_.id)

      case _ =>
        NativeTypeQueries.resolveNativeType(struct, index).toList.flatMap {

          case native: NativeStruct => native.fields.map((name, _) => name.some)

          case _ => Nil
        }

  /** The argument that initializes a selected struct field. */
  private def constructorField(
    lambda:   Lambda,
    access:   Access,
    supplied: List[LexicalValue]
  ): Option[LexicalValue] =
    for
      selected <- access.steps.headOption.collect { case Projection.Field(id) => id }
      marker <- lambda.body.terms.collectFirst { case dc: DataConstructor => dc }
      struct <- marker.typeSpec
      (_, argument) <- fieldIds(struct).zip(supplied).find((id, _) => id.contains(selected))
    yield argument

  /** Resolve callable targets and aliases through the selected fields and array elements. Exact
    * calls substitute lexical arguments. Observed calls join all incoming values.
    */
  private def resolveOrigins(
    term:                  Term,
    bindingValues:         Map[String, List[Expr]],
    exactCalls:            Boolean,
    closeForwardingCycles: Boolean = false
  ): OriginResult =

    /** Origins of the values that one writer stores, one result per observed argument. The access
      * holds the projections after the element step. For array_init the argument is a callback:
      * resolve it unprojected, then apply the access to its result.
      */
    def storedOrigins(
      source:      CallableValues.SlotSource,
      access:      Access,
      seen:        Set[String],
      environment: Map[String, LexicalValue],
      forwarding:  Set[Lookup]
    ): List[OriginResult] =
      val lookup = source.parameterId -> access
      // A write through an alias can occur outside this lexical call, so the arguments come from
      // the whole module.
      bindings.getOrElse(source.parameterId, Nil).map { actual =>
        if seen.contains(source.parameterId) then repeated(lookup, forwarding)
        else
          val next = seen + source.parameterId
          if source.initializer then
            resolve(actual, access.root, next, environment, Set.empty).flatMap { callback =>
              resolve(callback.lambda.body, access, next, callback.environment, Set.empty)
            }
          else
            resolve(actual, access, next, environment, forwarding + lookup).closeForwarding(lookup)
      }

    /** The result of a lookup that leads back to its own binding. A value that is only passed along
      * or stored again adds no function, so it leaves the result to the enclosing lookup.
      */
    def repeated(lookup: Lookup, forwarding: Set[Lookup]): OriginResult =
      if closeForwardingCycles && forwarding.contains(lookup) then
        OriginResult(Nil, unknown = false, backEdges = Set(lookup))
      else unknownOrigins

    /** Join the values that can occupy a slot of this element type. A native function can store a
      * callable whose contract is absent from the module, so no writer establishes the contract.
      */
    def elementOrigins(
      element:     ConcreteTypeKey,
      access:      Access,
      seen:        Set[String],
      environment: Map[String, LexicalValue],
      forwarding:  Set[Lookup]
    ): OriginResult =
      if nativeInputs(element) then unknownOrigins
      else
        slotSources
          .getOrElse(element, Nil)
          .flatMap(storedOrigins(_, access, seen, environment, forwarding))
          .reduceOption(_ ++ _)
          .getOrElse(unknownOrigins)

    /** Joins the values of a binding. In observed calls, a parameter that is passed along through
      * several functions is followed once, however many calls pass it.
      */
    def incoming(
      id:          String,
      access:      Access,
      seen:        Set[String],
      environment: Map[String, LexicalValue],
      forwarding:  Set[Lookup]
    ): OriginResult =
      def sources(name: String): List[Expr] = bindingValues.getOrElse(
        name,
        index.lookup(name).collect { case bnd: Bnd => bnd.value }.toList
      )

      /** The binding that a value passes along, if it can be followed once for all calls. */
      def passedAlong(value: Expr): Option[String] = if exactCalls then none else forwarded(value)

      /** The values of one binding.
        *
        * @param passed
        *   The names whose values it receives.
        * @param results
        *   What its other values lead to, and one result for each name of an enclosing lookup.
        */
      case class Followed(name: String, passed: List[String], results: List[OriginResult])

      /** The path to a binding holds the names passed along on the way, which are lookups in
        * progress for its values.
        */
      @scala.annotation.tailrec
      def follow(
        pending: List[(String, Set[String])],
        visited: Set[String],
        found:   List[Followed]
      ): List[Followed] =
        pending match
          case Nil => found
          case (name, path) :: rest =>
            val names = path + name
            val values =
              if access.fromSlot && externalParameters(name) then Nil else sources(name)
            val (passed, others) = values.partitionMap(value => passedAlong(value).toLeft(value))

            val lookups = names.map(_ -> access)
            val results =
              if values.isEmpty then List(unknownOrigins)
              else
                others.map(resolve(_, access, seen ++ names, environment, forwarding ++ lookups)) ++
                  passed
                    .filter(next => seen.contains(next))
                    .map(next => repeated(next -> access, forwarding))

            val next = passed.distinct.filterNot(next => visited(next) || seen.contains(next))
            follow(
              next.map(_ -> names) ++ rest,
              visited ++ next,
              Followed(name, passed, results) :: found
            )

      val followed = follow(List(id -> Set.empty), Set(id), Nil)
      val names    = followed.map(_.name).toSet

      /** The followed names that a result leads back to, as for a conditional between them. None if
        * the result has a value from elsewhere.
        */
      def backTo(result: OriginResult): Option[Set[String]] =
        val lookups = names.map(_ -> access)
        val only    = result.known.isEmpty && !result.unknown && result.backEdges.nonEmpty
        Option.when(only && result.backEdges.subsetOf(lookups))(result.backEdges.map(_._1))

      /** The names that receive a value from elsewhere, directly or from another one of them. */
      @scala.annotation.tailrec
      def supplied(known: Set[String]): Set[String] =
        val next = followed.filter { binding =>
          (binding.passed ++ binding.results.flatMap(backTo).flatten).exists(known)
        }
        val added = next.map(_.name).toSet -- known
        if added.isEmpty then known else supplied(known ++ added)

      val direct = followed.filter(_.results.exists(backTo(_).isEmpty)).map(_.name).toSet
      // Only code outside the module can call a function that nothing but itself calls.
      val isOpen = !names.forall(supplied(direct))
      val joined = followed.flatMap(_.results).foldLeft(OriginResult(Nil, unknown = isOpen))(_ ++ _)

      joined.backEdges
        .filterNot(forwarding)
        .foldLeft(joined)(_.closeForwarding(_))

    /** The binding that an expression only names. */
    def forwarded(value: Term): Option[String] = value match
      case _ if !recovery.isAvailable(value) => none
      case Expr(terms = List(term)) => forwarded(term)
      case group: TermGroup => forwarded(group.inner)
      case ref:   Ref if ref.qualifier.isEmpty => ref.resolvedId
      case _ => none

    def resolve(
      value:       Term,
      access:      Access,
      seen:        Set[String],
      environment: Map[String, LexicalValue],
      forwarding:  Set[Lookup]
    ): OriginResult =
      value match

        case _ if !recovery.isAvailable(value) => unknownOrigins

        case lambda: Lambda if access.steps.isEmpty =>
          OriginResult(List(Origin(lambda, environment = environment)), unknown = false)

        case expr: Expr =>
          expr.terms.lastOption.fold(unknownOrigins)(
            resolve(_, access, seen, environment, forwarding)
          )

        case group:   TermGroup => resolve(group.inner, access, seen, environment, forwarding)
        case yielded: YieldOwnership =>
          resolve(yielded.value, access, seen, environment, forwarding)
        case binding: BindOwnership => resolve(binding.body, access, seen, environment, forwarding)

        case cond: Cond =>
          resolve(cond.ifTrue, access, seen, environment, forwarding) ++
            resolve(cond.ifFalse, access, seen, environment, forwarding)

        case ref @ Ref(qualifier = Some(struct)) =>
          val field = access.field(fieldId(ref))
          access.retain(ref, resolve(struct, field, seen, environment, forwarding))

        case ref: Ref =>
          val result = ref.resolvedId.fold(unknownOrigins) { id =>
            if seen.contains(id) then repeated(id -> access, forwarding)
            else
              environment.get(id) match

                case Some(source) =>
                  val callerSeen = if exactCalls then source.seen else seen + id
                  resolve(source.value, access, callerSeen, source.environment, Set.empty)

                case None => incoming(id, access, seen, environment, forwarding)
          }
          access.retain(ref, result)

        case app: App =>
          // The result of a call can differ from its arguments, so it starts a new forwarding path.
          // Reading an element or a constructor's field passes a value along.
          stages(app).lastOption.fold(unknownOrigins) { stage =>
            val calleeId = stage.callee match
              case ref: Ref => ref.resolvedId
              case _ => none

            resolve(stage.callee, access.root, seen, environment, Set.empty).flatMap { origin =>
              val callerSeen = if exactCalls then seen else Set.empty[String]
              val supplied =
                origin.supplied ++ stage.arguments.map(LexicalValue(_, environment, callerSeen))
              if !stage.complete then
                if access.steps.isEmpty &&
                  stage.signature.exists(_.paramTypes.size > stage.arguments.size) &&
                  stage.arguments.forall(recovery.isAvailable)
                then OriginResult(List(origin.copy(supplied = supplied)), unknown = false)
                else unknownOrigins
              else
                def argument(value: LexicalValue, rest: Access): OriginResult =
                  val prior = if exactCalls then value.seen else seen
                  resolve(value.value, rest, prior, value.environment, forwarding)

                val operation = IntrinsicBody.operation(origin.lambda)
                if operation.exists(_.readsElement) then
                  // Establish the receiver's origin first. An unrelated writer cannot establish
                  // the contents of a parameter or a native result.
                  supplied.headOption.fold(unknownOrigins)(argument(_, access.element))
                // A write through an alias can replace the constructor's own elements. They are
                // included because a literal and array_init are writers too.
                else if access.steps.headOption.contains(Projection.Element) &&
                  operation.exists {
                    case ArrayOp.Literal | ArrayOp.Init | ArrayOp.Empty => true
                    case _ => false
                  }
                then
                  val key = stage.resultType
                    .flatMap(TypeQueries.asArray(_, index))
                    .flatMap(array => ConcreteTypeKey.from(array.element, index).toOption)
                  key.fold(unknownOrigins)(
                    elementOrigins(_, access.tail, seen, environment, forwarding)
                  )
                else
                  constructorField(origin.lambda, access, supplied) match
                    case Some(value) => argument(value, access.tail)

                    case None =>
                      val bodyEnvironment =
                        if exactCalls then
                          origin.environment ++ origin.lambda.params.zip(supplied).flatMap {
                            (parameter, value) => parameter.id.map(_ -> value)
                          }
                        else Map.empty[String, LexicalValue]

                      resolve(
                        origin.lambda.body,
                        access,
                        seen ++ calleeId,
                        bodyEnvironment,
                        Set.empty
                      )
            }
          }

        case _ => unknownOrigins

    resolve(term, Access(), Set.empty, Map.empty, Set.empty)

  private def origins(term: Term): List[Origin] =
    resolveOrigins(term, bindings, exactCalls = false).known.distinct

  /** True when `lambdas` returns every function that the term can be. */
  def hasOnlyKnownLambdas(term: Term): Boolean =
    val result = resolveOrigins(term, bindings, exactCalls = false, closeForwardingCycles = true)
    result.complete && result.known.nonEmpty && result.known.forall(_.supplied.isEmpty)

  /** Possible lambda values of a term. A term of another known type has none. Following every
    * caller of such a parameter would revisit each argument at every level of a branching call
    * chain.
    */
  def lambdas(term: Term): List[Lambda] =
    if TypeQueries.valueType(term, index).exists(excludesFunction) then Nil
    else origins(term).collect { case Origin(lambda, Nil, _) => lambda }

  /** True for a resolved type that is neither a function nor a type variable. */
  private def excludesFunction(tpe: Type): Boolean =
    TypeQueries.canonical(tpe, index).exists {
      case _: (TypeFn | TypeVariable) => false
      case _ => true
    }

  /** A proof requires every lexical alternative; observed call arguments cannot close a formal. */
  def provenLambdas(term: Term): Option[List[Lambda]] =
    val result = resolveOrigins(term, lexicalBindings, exactCalls = true)
    Option
      .when(result.complete)(result.known)
      .flatMap:
        _.traverse {
          case Origin(lambda, Nil, _) => lambda.some
          case _ => none
        }
      .map(_.distinctBy(CallableIdentity(_)))
      .filter(_.nonEmpty)

  /** Result aliases retain their identities and exact lexical sources through invoked bodies. */
  def resultReferences(term: Term): List[Ref] =
    resolveOrigins(term, lexicalBindings, exactCalls = true).references.distinct

  /** Lexical sources include declaration values and arguments to immediately applied lambdas. */
  def lexicalSources(ref: Ref): List[Expr] =
    ref.resolvedId.toList.flatMap(id => lexicalBindings.getOrElse(id, Nil))

  /** Applications retain their typed call boundaries independently of callable origin facts. */
  def stages(app: App): List[CallStages.Stage] = CallStages(app, index, recovery)

  /** Materialized operands retain their lexical facts without widening formal-argument flow. */
  def withBindings(locals: List[(FnParam, Expr)]): CallableValues =
    locals.foldLeft(this) { case (flow, (parameter, value)) =>
      parameter.id.fold(flow) { id =>
        val updatedIndex = flow.index.updated(parameter)
        flow.copy(
          bindings        = flow.bindings.updated(id, List(value)),
          lexicalBindings = flow.lexicalBindings.updated(id, List(value)),
          index           = updatedIndex,
          recovery        = flow.recovery.withBinding(parameter, value)
        )
      }
    }

  /** The final completed stage determines the result contract, including nullary invocations. */
  def invokedLambdas(app: App): List[Lambda] =
    stages(app).lastOption
      .filter(_.complete)
      .toList
      .flatMap(stage => origins(stage.callee).map(_.lambda))
      .distinctBy(CallableIdentity(_))

  /** Invocation proofs include residual origins but require every lexical alternative. */
  def provenInvokedLambdas(app: App): Option[List[Lambda]] =
    stages(app).lastOption.filter(_.complete).flatMap { stage =>
      val result = resolveOrigins(stage.callee, lexicalBindings, exactCalls = true)
      Option
        .when(result.complete)(result.known.map(_.lambda).distinctBy(CallableIdentity(_)))
        .filter(_.nonEmpty)
    }

  def consumesOnCall(term: Term): Boolean =
    lambdas(term).exists(_.meta.exists(_.transferredCaptures.nonEmpty))

  /** A projected value retains its aggregate loan through aliases and local results. */
  def isFieldBorrow(term: Term): Boolean =

    def resolve(value: Term, seen: Set[String]): Boolean = value match

      case _ if !recovery.isAvailable(value) => false
      case ref: Ref if ref.qualifier.isDefined => true

      case ref: Ref =>
        ref.resolvedId.filterNot(seen.contains).exists { id =>
          val sources = bindings.getOrElse(
            id,
            index.lookup(id).collect { case binding: Bnd => binding.value }.toList
          )
          sources.exists(resolve(_, seen + id))
        }

      case expr:    Expr => expr.terms.lastOption.exists(resolve(_, seen))
      case group:   TermGroup => resolve(group.inner, seen)
      case yielded: YieldOwnership => resolve(yielded.value, seen)
      case binding: BindOwnership => resolve(binding.body, seen)
      case cond:    Cond => resolve(cond.ifTrue, seen) || resolve(cond.ifFalse, seen)

      case app: App =>
        stages(app).lastOption.filter(_.complete).exists { stage =>
          stage.callee match
            case lambda: Lambda => resolve(lambda.body, seen)
            case _ => false
        }

      case _ => false

    resolve(term, Set.empty)

  /** Include captures reached through callable operands when checking a value's last use. */
  def referencedCaptureIds(term: Term): Set[String] =
    @scala.annotation.tailrec
    def collect(pending: List[Ref], seen: Set[String]): Set[String] = pending match
      case Nil => seen
      case ref :: rest if ref.resolvedId.forall(seen.contains) => collect(rest, seen)
      case ref :: rest =>
        val captures = lambdas(ref).flatMap(_.captures.map(_.ref))
        collect(captures ++ rest, seen ++ ref.resolvedId)

    collect(TermTraversal.collect(term) { case ref: Ref => ref }, Set.empty)

  /** Parameter contracts close forwarding cycles; lexical substitution can resolve other gaps. */
  private def parameterOrigins(term: Term): OriginResult =
    val observed = resolveOrigins(term, bindings, exactCalls = false, closeForwardingCycles = true)
    if observed.complete then observed
    else
      val lexical = resolveOrigins(term, lexicalBindings, exactCalls = true)
      if lexical.complete then lexical else observed

  def hasConsistentParameterOwnership(term: Term): Boolean =
    parameterOrigins(term).hasConsistentParameterOwnership

  def parameters(term: Term): List[FnParam] =
    // A source PAP has a residual signature even before its lambda is elaborated.
    val candidates = parameterOrigins(term)
    if candidates.hasConsistentParameterOwnership then
      candidates.known.headOption.toList.flatMap(_.remainingParams)
    else Nil

object CallableValues:

  /** Identifies the parameter that supplies a slot's value. A literal or setter supplies the
    * element directly. For array_init, the parameter is a callback whose result fills the slot.
    */
  private case class SlotSource(parameterId: String, initializer: Boolean)

  /** The parameters through which an array operation fills slots, each with its element type. Only
    * element types that contain a function matter for callable flow. References stored in other
    * arrays therefore have no known origin.
    */
  private def sources(binding: Bnd, index: ResolvablesIndex): List[(ConcreteTypeKey, SlotSource)] =
    val group = for
      lambda <- ApplicationQueries.lambdaInitializer(binding.value)
      op <- IntrinsicBody.operation(lambda)
      signature <- lambda.typeSpec.flatMap(TypeQueries.canonical(_, index)).collect {
        case f: TypeFn => f
      }
      tpe = if op.writesElement then signature.paramTypes.head else signature.returnType
      array <- TypeQueries.asArray(tpe, index)
      if TypeMemoryQueries.containsFunction(array.element, index)
      key <- ConcreteTypeKey.from(array.element, index).toOption
    yield
      val slots = op match
        case ArrayOp.Literal => lambda.params
        case ArrayOp.Set | ArrayOp.UnsafeSet | ArrayOp.Init => lambda.params.takeRight(1)
        // The slots of a cloned array have no known origin, so their functions cannot be called.
        case ArrayOp.Clone => Nil
        case ArrayOp.Get | ArrayOp.UnsafeGet | ArrayOp.Length | ArrayOp.Empty | ArrayOp.Destroy =>
          Nil
      slots.flatMap(_.id).map(id => key -> SlotSource(id, op == ArrayOp.Init))
    group.toList.flatten

  /** Element types of the callable arrays that a native function receives, including arrays in the
    * fields of a struct argument.
    */
  private def nativeInputElements(binding: Bnd, index: ResolvablesIndex): List[ConcreteTypeKey] =
    for
      lambda <- ApplicationQueries.lambdaInitializer(binding.value).toList
      if lambda.body.terms.exists(_.isInstanceOf[NativeImpl])
      signature <- ApplicationQueries.signature(lambda, index).toList
      input <- signature.paramTypes.toList
      element <- TypeQueries.arrayElements(input, index)
      if TypeMemoryQueries.containsFunction(element, index)
      key <- ConcreteTypeKey.from(element, index).toOption
    yield key

  val empty: CallableValues =
    CallableValues(Map.empty, Map.empty, ResolvablesIndex(), ValueAvailability.empty)

  def fromModule(module: Module): CallableValues =
    val recovery = ValueAvailability.fromModule(module)
    val members  = module.members.collect { case binding: Bnd => binding }
    // Aliases can write the same slot. Grouping by element type also includes writers to
    // unrelated arrays, so conflicting callable contracts can rule out a valid call.
    val slotSources  = members.flatMap(sources(_, module.resolvables)).groupMap(_._1)(_._2)
    val nativeInputs = members.flatMap(nativeInputElements(_, module.resolvables)).toSet
    val externalParameters = members
      .filter(binding => binding.visibility == Visibility.Public && binding.source.isFromSource)
      .flatMap(binding => ApplicationQueries.lambdaInitializer(binding.value))
      .flatMap(_.params.flatMap(_.id))
      .toSet
    val applications = members.flatMap { binding =>
      ApplicationQueries.applications(binding.value)
    }
    val initial = members.flatMap(binding => binding.id.map(_ -> binding.value)) ++
      members.flatMap { member =>
        TermTraversal
          .collect(member.value) { case binding: BindOwnership =>
            binding.valueParam.id.map(_ -> binding.initializer).toList
          }
          .flatten
      } ++
      applications.flatMap { app =>
        CallStages(app, module.resolvables, recovery).flatMap { stage =>
          stage.callee match
            case lambda: Lambda =>
              lambda.params.zip(stage.arguments).flatMap((param, arg) => param.id.map(_ -> arg))
            case _ => Nil
        }
      }
    val values = initial.groupMap(_._1)(_._2)

    @scala.annotation.tailrec
    def propagate(current: Map[String, List[Expr]]): CallableValues =
      val flow =
        CallableValues(
          current,
          values,
          module.resolvables,
          recovery,
          slotSources,
          externalParameters,
          nativeInputs
        )
      val incoming = applications.flatMap { app =>
        flow.stages(app).flatMap { stage =>
          flow.origins(stage.callee).flatMap { origin =>
            origin.remainingParams
              .zip(stage.arguments)
              .flatMap((param, arg) => param.id.map(_ -> arg))
          }
        }
      }
      val next = (current.toList.flatMap((id, expressions) => expressions.map(id -> _)) ++ incoming)
        .groupMap(_._1)(_._2)
        .view
        .mapValues(_.distinct)
        .toMap
      if next == current then flow else propagate(next)
    propagate(values)
