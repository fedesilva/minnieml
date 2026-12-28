package mml.mmlclib.semantic

import cats.data.NonEmptyList
import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.*
import mml.mmlclib.compiler.CompilerState
import mml.mmlclib.semantic.stdlib.stdlibTypeId

/** Registers array destructors and Clone members by concrete type and resolves the operations on
  * their elements. Array types that are equal after resolving type aliases share one destructor and
  * one Clone member, such as Array Count and Array Int when Count aliases Int.
  */
object ArrayMemory:

  private val origin = SourceOrigin.Synth
  private val unit   = TypeRef(origin, "Unit", stdlibTypeId("Unit"))

  /** Builds a unary array intrinsic. Destroy consumes the array and returns Unit. Clone borrows the
    * array and returns an owned copy.
    */
  private def intrinsic(array: TypeArray, name: String, operation: ArrayOp): Bnd =
    val id      = DeclarationIds.standardBinding(name)
    val destroy = operation == ArrayOp.Destroy
    val kind    = if destroy then BindingKind.Destructor else BindingKind.Function
    val result  = if destroy then unit else array
    val param = FnParam(
      origin,
      Name.synth("xs"),
      typeAsc   = array.some,
      typeSpec  = array.some,
      consuming = destroy,
      id        = s"$id::xs".some
    )
    val signature = TypeFn(origin, NonEmptyList.one[Type](array), result)
    val body      = Expr(origin, List(IntrinsicImpl(origin, operation)), typeSpec = result.some)
    val lambda =
      Lambda(origin, List(param), body, Nil, typeSpec = signature.some, typeAsc = result.some)
    Bnd(
      source   = origin,
      nameNode = Name.synth(name),
      id       = id.some,
      value    = Expr(origin, List(lambda), typeSpec = signature.some),
      typeSpec = signature.some,
      meta     = BindingMeta(kind, CallableArity.Unary, name, name).some
    )

  /** Collects the concrete array types named in struct fields, type aliases, protocol instance
    * headers and non-generic signatures, and those inferred for expressions. Aliases of one array
    * type yield a single entry.
    */
  private def arrays(module: Module): List[TypeArray] =
    val index = module.resolvables

    def nested(tpe: Type): List[TypeArray] =
      // References have no children here. The type that an alias names is collected once as a
      // root, which also keeps a recursive function alias from looping.
      val children = TypeTraversal.children(tpe).flatMap(nested)
      tpe match
        case a: TypeArray if ConcreteTypeKey.from(a, index).isRight => a :: children
        case _ => children

    val types = module.members.flatMap {
      case struct:   TypeStruct => struct.fields.toList.map(_.typeSpec)
      case alias:    TypeAlias => List(alias.typeRef)
      case instance: ProtocolInstance => List(instance.concreteType)
      case b:        Bnd if !DeclarationQueries.isGenericFunction(b) =>
        b.typeSpec.toList ++ TermTraversal
          .collect(b.value) {
            case t if t.typeSpec.isDefined => t.typeSpec.toList
          }
          .flatten
      case _ => Nil
    }
    types.flatMap(nested).distinctBy(ConcreteTypeKey.from(_, index))

  /** Appends missing destructors for concrete array types and refreshes the module index. */
  def destructors(state: CompilerState): CompilerState =
    val module = state.module
    val index  = module.resolvables
    val bindings = arrays(module).flatMap { array =>
      TypeMemoryQueries
        .freeFnFor(array, index)
        .filterNot(name => index.lookup(DeclarationIds.standardBinding(name)).isDefined)
        .map(intrinsic(array, _, ArrayOp.Destroy))
    }
    if bindings.isEmpty then state
    else
      state.withModule(
        ResolvablesIndexer.refresh(module.copy(members = module.members ++ bindings))
      )

  /** Builds a synthetic Clone binding when the array has a concrete type key. Whether its elements
    * support cloning is a separate protocol check.
    */
  def cloneBinding(tpe: Type, index: ResolvablesIndex): Option[Bnd] =
    for
      array <- TypeQueries.asArray(tpe, index)
      key <- ConcreteTypeKey.from(array, index).toOption
    yield intrinsic(array, s"__clone_Array_${key.symbol}", ArrayOp.Clone)

  /** Register Clone members for arrays whose elements can be copied or cloned. */
  def clones(state: CompilerState): CompilerState =
    val module = state.module
    val index  = module.resolvables
    val candidates = arrays(module).filter { array =>
      state.protocols.instance(CloneTargets.protocolId, array, index).isLeft &&
      ProtocolSelection.satisfiesRequirement(
        CloneTargets.protocolId,
        array,
        Nil,
        state.protocols,
        index
      )
    }
    candidates.foldLeft(state) { (current, array) =>
      val registered = for
        binding <- cloneBinding(array, index)
        target <- binding.id
      yield
        val instanceId = s"$target::Clone"
        val instance = ProtocolInstance(
          origin,
          ProtocolRef(origin, Name.synth("Clone"), CloneTargets.protocolId.some),
          array,
          Nil,
          id        = instanceId.some,
          memberIds = List(target)
        )
        val updated = current.module.copy(
          members     = current.module.members ++ List(instance, binding),
          resolvables = current.module.resolvables.updated(binding)
        )
        val protocols = for
          registry <- current.protocols.registerInstance(instance, updated.resolvables)
          complete <- registry.registerMemberBinding(
            instanceId,
            CloneTargets.signatureId,
            target,
            updated.resolvables
          )
        yield complete
        protocols.fold(
          error =>
            current.addError(
              SemanticError
                .ProtocolErrorFound(ProtocolError.RegistryFailure(array, error), "array-memory")
            ),
          registry => current.copy(protocols = registry).withModule(updated)
        )
      registered.getOrElse(current)
    }

  /** Return the element type of a specialized operation's array receiver. */
  def receiverElement(lambda: Lambda, index: ResolvablesIndex): Option[Type] =
    lambda.params.headOption
      .flatMap(_.typeSpec)
      .flatMap(TypeQueries.asArray(_, index))
      .map(_.element)

  /** Attaches the element's Clone ID to array cloning and its destructor ID to replacement and
    * destruction. A by-value copy calls no Clone member, even when the type implements Clone. Clone
    * members and destructors of nested arrays, and closure cleanup, must already be indexed.
    */
  def resolveElements(state: CompilerState): CompilerState =
    val module = state.module
    val index  = module.resolvables

    def resolve(binding: Bnd, lambda: Lambda, body: IntrinsicImpl): Bnd =
      val target = for
        element <- receiverElement(lambda, index)
        id <- body.operation match
          case ArrayOp.Clone if !TypeMemoryQueries.copiesByValue(element, index) =>
            CloneTargets.forType(element, index, state.protocols).flatMap(_.id)
          case ArrayOp.Destroy | ArrayOp.Set | ArrayOp.UnsafeSet =>
            TypeQueries.canonical(element, index) match
              case Some(_: TypeFn) => DestructionTargets.named("__free_closure", index)
              case _ => DestructionTargets.forType(element, index)
          case ArrayOp.Clone | ArrayOp.Get | ArrayOp.UnsafeGet | ArrayOp.Length | ArrayOp.Empty |
              ArrayOp.Init | ArrayOp.Literal =>
            none
      yield id

      val updated = lambda.body.copy(terms = List(body.copy(elementHelper = target)))
      binding.copy(value = binding.value.copy(terms = List(lambda.copy(body = updated))))

    val members = module.members.map {
      case b: Bnd =>
        val updated = for
          lambda <- ApplicationQueries.lambdaInitializer(b.value)
          body <- IntrinsicBody(lambda)
        yield resolve(b, lambda, body)
        updated.getOrElse(b)
      case other => other
    }
    state.withModule(ResolvablesIndexer.refresh(module.copy(members = members)))
