package mml.mmlclib.semantic

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{DeclarationQueries, ValueScope}
import mml.mmlclib.errors.DiagnosticId
import mml.mmlclib.semantic.stdlib.stdlibTypeId

/** Stores identities, associations, and declaration-failure causes. Lookups read current nodes from
  * the supplied index.
  *
  * Registration proceeds from protocol, to concrete instance, to each member's executable binding.
  * For example: register Num, register Num Int, then associate Num's + signature ID with the Int
  * addition binding ID. Signature checking and matching bodies to members belong to the caller;
  * this registry records the resulting associations without copying executable bodies.
  *
  * If type checking replaces the addition binding in ResolvablesIndex, memberBinding reads that
  * updated binding. The registry still contains the same binding ID, not an outdated AST copy.
  * Registration returns a new registry; existing registry values remain unchanged.
  *
  * Validated prerequisites supply transitive implication queries. prerequisiteOrder contains each
  * accepted protocol ID once, after all its prerequisites, for declaration-order-independent
  * checks.
  */
final case class ProtocolRegistry private (
  private val protocolSignatures: Map[String, List[String]],
  private val signatureOwners:    Map[String, String],
  private val instances:          Map[ProtocolInstanceKey, String],
  private val instanceKeys:       Map[String, ProtocolInstanceKey],
  private val memberBindings:     Map[(String, String), String],
  private val failedProtocols:    Map[String, Vector[DiagnosticId]],
  private val failedSignatures:   Map[String, Vector[DiagnosticId]],
  private val failedInstances:    Map[String, Vector[DiagnosticId]],
  private val prerequisites:      Map[String, Set[String]],
  prerequisiteOrder:              Vector[String]
):

  import ProtocolLookupError.*

  /** Register a protocol whose signature nodes already have indexed identities. */
  def registerProtocol(
    id:    String,
    index: ResolvablesIndex
  ): Either[ProtocolLookupError, ProtocolRegistry] =
    for
      _ <- Either.cond(
        !protocolSignatures.contains(id) && !failedProtocols.contains(id),
        (),
        DuplicateProtocol(id)
      )
      declaration <- indexedProtocol(id, index)
      ids <- declaration.signatures.traverse(member => member.id.toRight(MissingId(member)))
      _ <- ids.foldLeftM(Set.empty[String]) { (seen, signatureId) =>
        if seen.contains(signatureId) || signatureOwners.contains(signatureId) then
          DuplicateSignature(signatureId).asLeft
        else indexedSignature(signatureId, index).as(seen + signatureId)
      }
    yield copy(
      protocolSignatures = protocolSignatures.updated(id, ids),
      signatureOwners    = signatureOwners ++ ids.map(_ -> id)
    )

  /** Rejects a protocol and its signatures while retaining their original diagnostic causes.
    * Dependent declarations and member uses carry these roots instead of reporting missing registry
    * IDs. Rejected protocols cannot provide requirements or usable member implementations.
    */
  def rejectProtocol(
    id:     String,
    causes: Vector[DiagnosticId],
    index:  ResolvablesIndex
  ): Either[ProtocolLookupError, ProtocolRegistry] =
    for
      declaration <- indexedProtocol(id, index)
      ids <- declaration.signatures.traverse(member => member.id.toRight(MissingId(member)))
    yield
      val roots = (failedProtocols.getOrElse(id, Vector.empty) ++ causes).distinct
      copy(
        failedProtocols  = failedProtocols.updated(id, roots),
        failedSignatures = failedSignatures ++ ids.map(_ -> roots)
      )

  /** Whether an accepted protocol supplies the required protocol, including itself. */
  def implies(protocolId: String, requiredId: String): Boolean =
    protocolSignatures.contains(protocolId) && protocolSignatures.contains(requiredId) &&
      !failedProtocols.contains(protocolId) && !failedProtocols.contains(requiredId) &&
      (protocolId == requiredId || prerequisites
        .getOrElse(protocolId, Set.empty)
        .contains(requiredId))

  /** Publishes validated transitive requirements and prerequisite-first protocol order. */
  private[semantic] def withPrerequisites(
    requirements: Map[String, Set[String]],
    order:        Vector[String]
  ): ProtocolRegistry = copy(prerequisites = requirements, prerequisiteOrder = order)

  /** Register instance identity independently of signature checking and body lowering. Registering
    * Num Count after Num Int fails as a duplicate when Count aliases Int, even if the two instance
    * declarations were assigned different IDs.
    */
  def registerInstance(
    instance: ProtocolInstance,
    index:    ResolvablesIndex
  ): Either[ProtocolLookupError, ProtocolRegistry] =
    for
      id <- instance.id.toRight(MissingId(instance))
      protocolId <- instance.protocol.resolvedId.toRight(MissingId(instance.protocol))
      _ <- protocol(protocolId, index)
      key <- instanceKey(protocolId, instance.concreteType, index)
      _ <- Either.cond(!instanceKeys.contains(id), (), DuplicateInstanceId(id))
      _ <- Either.cond(!instances.contains(key), (), DuplicateInstance(key))
    yield copy(
      instances    = instances.updated(key, id),
      instanceKeys = instanceKeys.updated(id, key)
    )

  /** Reserve a failed instance's identity for duplicate detection without offering implementations.
    * An incomplete Num Bool instance must not prevent Num Int addition elsewhere in the module.
    */
  def rejectInstance(
    id:     String,
    causes: Vector[DiagnosticId]
  ): Either[ProtocolLookupError, ProtocolRegistry] =
    instanceKeys
      .get(id)
      .toRight(MissingInstanceId(id))
      .as(
        copy(failedInstances =
          failedInstances.updated(
            id,
            (failedInstances.getOrElse(id, Vector.empty) ++ causes).distinct
          )
        )
      )

  /** Explain a missing implementation only when that exact instance has a recorded rejection. An
    * absent instance, or a type without concrete identity, supplies no failure evidence.
    */
  def instanceFailureCauses(
    protocolId:   String,
    concreteType: Type,
    index:        ResolvablesIndex
  ): Vector[DiagnosticId] =
    instanceKey(protocolId, concreteType, index).toOption
      .flatMap(instances.get)
      .flatMap(failedInstances.get)
      .getOrElse(Vector.empty)

  /** Associate a signature with its ordinary executable binding by stable ID. For Num Int's +,
    * instanceId identifies Num Int, signatureId identifies Num's + signature, and bindingId
    * identifies the Bnd containing the Int implementation's Lambda.
    */
  def registerMemberBinding(
    instanceId:  String,
    signatureId: String,
    bindingId:   String,
    index:       ResolvablesIndex
  ): Either[ProtocolLookupError, ProtocolRegistry] =
    val key = (instanceId, signatureId)
    for
      instance <- instanceKeys.get(instanceId).toRight(MissingInstanceId(instanceId))
      _ <- signature(instance.protocolId, signatureId, index)
      _ <- indexedBinding(bindingId, index)
      _ <- Either.cond(
        !memberBindings.contains(key),
        (),
        DuplicateMemberBinding(instanceId, signatureId)
      )
    yield copy(memberBindings = memberBindings.updated(key, bindingId))

  /** All executable implementations of one signature, for editor reference search across types. */
  def memberBindingIds(signatureId: String): Set[String] =
    memberBindings.collect { case ((_, id), bindingId) if id == signatureId => bindingId }.toSet

  /** The required signature implemented by a concrete member binding. */
  def signatureIdForBinding(bindingId: String): Option[String] =
    memberBindings.collectFirst { case ((_, signatureId), id) if id == bindingId => signatureId }

  /** Registered, usable instances of a protocol. Rejected declarations supply no implementations.
    */
  def instanceIds(protocolId: String): Set[String] =
    instanceKeys.collect {
      case (id, key) if key.protocolId == protocolId && !failedInstances.contains(id) => id
    }.toSet

  /** Executable members belonging to one concrete instance. */
  def instanceMemberBindingIds(instanceId: String): Set[String] =
    memberBindings.collect { case ((id, _), bindingId) if id == instanceId => bindingId }.toSet

  /** Reads a registered protocol from the supplied index. Recorded rejection returns
    * RejectedDeclaration before registration or index lookup. Otherwise an unregistered ID returns
    * MissingProtocol, and a registered ID with no indexed node returns MissingNode.
    */
  def protocol(id: String, index: ResolvablesIndex): Either[ProtocolLookupError, Protocol] =
    for
      _ <- failedProtocols.get(id).map(RejectedDeclaration(_)).toLeft(())
      _ <- protocolSignatures.get(id).toRight(MissingProtocol(id))
      declaration <- indexedProtocol(id, index)
    yield declaration

  /** Read a signature owned by the registered protocol. For example, Num's + signature cannot be
    * retrieved using Clone's protocol ID. The supplied index provides the current signature.
    */
  def signature(
    protocolId:  String,
    signatureId: String,
    index:       ResolvablesIndex
  ): Either[ProtocolLookupError, ProtocolSignature] =
    for
      _ <- protocol(protocolId, index)
      _ <- Either.cond(
        signatureOwners.get(signatureId).contains(protocolId),
        (),
        MissingSignature(protocolId, signatureId)
      )
      signature <- indexedSignature(signatureId, index)
    yield signature

  /** Return the instance declaration's ID, e.g. the registered Num Int instance for Num Count when
    * Count aliases Int. This does not return a member implementation; use memberBinding.
    */
  def instance(
    protocolId:   String,
    concreteType: Type,
    index:        ResolvablesIndex
  ): Either[ProtocolLookupError, String] =
    for
      _ <- protocol(protocolId, index)
      key <- instanceKey(protocolId, concreteType, index)
      id <- instances.get(key).toRight(MissingInstance(key))
    yield id

  /** Returns the accepted instance declaration's ID for a protocol and concrete type. Rejected
    * instances retain their keys for duplicate detection but cannot satisfy a requirement.
    */
  def usableInstance(
    protocolId:   String,
    concreteType: Type,
    index:        ResolvablesIndex
  ): Either[ProtocolLookupError, String] =
    instance(protocolId, concreteType, index).flatMap { id =>
      failedInstances.get(id).map(RejectedDeclaration(_)).toLeft(id)
    }

  /** Read the binding associated with this instance and one of its protocol's signatures.
    * Registering Num Int alone is insufficient: its + signature must also be associated with an
    * implementation via registerMemberBinding. The supplied index provides the current binding.
    */
  def memberBinding(
    instanceId:  String,
    signatureId: String,
    index:       ResolvablesIndex
  ): Either[ProtocolLookupError, Bnd] =
    for
      key <- instanceKeys.get(instanceId).toRight(MissingInstanceId(instanceId))
      _ <- failedInstances.get(instanceId).map(RejectedDeclaration(_)).toLeft(())
      _ <- signature(key.protocolId, signatureId, index)
      id <- memberBindings
        .get((instanceId, signatureId))
        .toRight(MissingMemberBinding(instanceId, signatureId))
      binding <- indexedBinding(id, index)
    yield binding

  /** Read a signature and every usable concrete implementation from the current index. For Num's +,
    * this can return the Int, Float, and Double bindings; none is selected here. A signature with
    * no instances still returns its protocol and signature with an empty implementation list.
    * Rejected instances reserve their keys but contribute no implementation. An unmarked instance
    * with a missing member association remains an internal registry error.
    */
  def signatureCandidates(
    signatureId: String,
    index:       ResolvablesIndex
  ): Either[ProtocolLookupError, ProtocolSignatureCandidates] =
    for
      _ <- failedSignatures.get(signatureId).map(RejectedDeclaration(_)).toLeft(())
      owner <- signatureOwners
        .get(signatureId)
        .toRight(WrongNode(signatureId, "registered signature"))
      declaration <- protocol(owner, index)
      required <- signature(owner, signatureId, index)
      implementations <- instanceKeys.toList
        .filter { case (id, key) => key.protocolId == owner && !failedInstances.contains(id) }
        .sortBy(_._1)
        .traverse { case (instanceId, key) =>
          memberBinding(instanceId, signatureId, index)
            .map(binding => ProtocolImplementation(instanceId, key.concreteType, binding))
        }
    yield ProtocolSignatureCandidates(declaration, required, implementations)

  /** Retain the nearest lexical name before operator arity or concrete instance selection. Every ID
    * in a visited level must resolve to its matching stable identity. Rejected signatures
    * contribute their declaration causes only when no usable candidate remains at that level.
    */
  def visibleCandidates(
    name:  String,
    scope: ValueScope,
    index: ResolvablesIndex
  ): Either[ProtocolLookupError, List[ProtocolCandidate]] =

    def candidate(id: String, node: Resolvable): Either[ProtocolLookupError, ProtocolCandidate] =
      node match
        case _: ProtocolSignature =>
          signatureOwners.get(id).toRight(WrongNode(id, "registered signature")).flatMap { owner =>
            signature(owner, id, index).as(ProtocolCandidate.Signature(owner, id))
          }
        case _: Bnd | _: FnParam => ProtocolCandidate.Declaration(id).asRight
        case _ => WrongNode(id, "callable or value declaration").asLeft

    def search(levels: List[List[String]]): Either[ProtocolLookupError, List[ProtocolCandidate]] =
      levels match
        case Nil => List.empty[ProtocolCandidate].asRight
        case ids :: outer =>
          ids.distinct.traverse(id => indexed(id, index).map(id -> _)).flatMap { nodes =>
            val named = nodes.filter((_, node) => DeclarationQueries.matchesName(node, name))
            if named.isEmpty then search(outer)
            else
              val (failed, usable) = named.partition((id, _) => failedSignatures.contains(id))
              if usable.nonEmpty then usable.traverse(candidate)
              else
                val causes = failed.flatMap((id, _) => failedSignatures(id)).distinct.toVector
                RejectedDeclaration(causes).asLeft
          }

    search(scope.levels)

  private def instanceKey(
    protocolId: String,
    tpe:        Type,
    index:      ResolvablesIndex
  ): Either[ProtocolLookupError, ProtocolInstanceKey] =
    ProtocolRegistry.typeKey(tpe, index).map(ProtocolInstanceKey(protocolId, _))

  private def indexed(
    id:    String,
    index: ResolvablesIndex
  ): Either[ProtocolLookupError, Resolvable] =
    index.lookup(id).toRight(MissingNode(id)).flatMap { node =>
      Either.cond(node.id.contains(id), node, WrongNode(id, "matching stable identity"))
    }

  private def indexedProtocol(
    id:    String,
    index: ResolvablesIndex
  ): Either[ProtocolLookupError, Protocol] =
    indexed(id, index).flatMap {
      case node: Protocol => node.asRight
      case _ => WrongNode(id, "protocol").asLeft
    }

  private def indexedSignature(
    id:    String,
    index: ResolvablesIndex
  ): Either[ProtocolLookupError, ProtocolSignature] =
    indexed(id, index).flatMap {
      case node: ProtocolSignature => node.asRight
      case _ => WrongNode(id, "signature").asLeft
    }

  private def indexedBinding(
    id:    String,
    index: ResolvablesIndex
  ): Either[ProtocolLookupError, Bnd] =
    indexed(id, index).flatMap {
      case node: Bnd => node.asRight
      case _ => WrongNode(id, "binding").asLeft
    }

object ProtocolRegistry:

  /** Selects the required signature by source name, distinguishing unary and binary operators. */
  private[semantic] def matchingSignature(
    member:   ProtocolInstanceMember,
    protocol: Protocol
  ): Option[ProtocolSignature] =
    val named = protocol.signatures.filter(_.name == DeclarationQueries.sourceName(member.binding))
    named.find(signature => memberName(signature) == memberName(member)).orElse {
      // A unique same-name signature lets checkMember report a shape mismatch.
      named match
        case signature :: Nil => signature.some
        case _ => None
    }

  private[semantic] def memberName(signature: ProtocolSignature): MemberName =
    MemberName(
      signature.name,
      Option.when(signature.meta.origin == BindingOrigin.Operator)(signature.params.size)
    )

  private[semantic] def memberName(member: ProtocolInstanceMember): MemberName =
    MemberName(DeclarationQueries.sourceName(member.binding), member.operatorParameterCount)

  /** Matching and duplicate-detection key. Functions use their source name alone; operators also
    * use their parameter count, so unary and binary forms of the same symbol remain distinct.
    */
  private[semantic] case class MemberName(name: String, operatorArity: Option[Int]) derives CanEqual

  /** Resolve a source protocol name before registration assigns its reference an identity. Instance
    * checking and generated-instance eligibility share this declaration lookup.
    */
  def resolveDeclaration(ref: ProtocolRef, protocols: List[Protocol]): Option[Protocol] =
    protocols.find(_.name == ref.nameNode.value)

  private val unitTypeId = stdlibTypeId("Unit")

  val empty: ProtocolRegistry =
    ProtocolRegistry(
      protocolSignatures = Map.empty,
      signatureOwners    = Map.empty,
      instances          = Map.empty,
      instanceKeys       = Map.empty,
      memberBindings     = Map.empty,
      failedProtocols    = Map.empty,
      failedSignatures   = Map.empty,
      failedInstances    = Map.empty,
      prerequisites      = Map.empty,
      prerequisiteOrder  = Vector.empty
    )

  /** Resolve aliases through declaration IDs; never use source spelling or native layout as
    * identity. Grouping such as (Int) does not change the key, and the built-in Unit declaration
    * shares its key with TypeUnit. A user-defined nominal type named Unit remains distinct.
    *
    * Function keys include the evaluation mode of each input. Alias expansion tracks visited
    * aliases so a cycle fails instead of looping. Instance keys require resolved concrete types.
    * Unresolved references, type variables, quantified type schemes, and unsupported type forms
    * return InvalidConcreteType.
    */
  def typeKey(tpe: Type, index: ResolvablesIndex): Either[ProtocolLookupError, ProtocolTypeKey] =

    def loop(current: Type, aliases: Set[String]): Either[ProtocolLookupError, ProtocolTypeKey] =
      current match
        case ref: TypeRef =>
          ref.resolvedId.flatMap(index.lookupType) match
            case Some(alias: TypeAlias)
                if alias.id == ref.resolvedId && !alias.id.exists(aliases.contains) =>
              loop(alias.typeSpec.getOrElse(alias.typeRef), aliases ++ alias.id)
            case Some(declaration: TypeDef) if declaration.id == ref.resolvedId =>
              declaration.id
                .map(id =>
                  if unitTypeId.contains(id) then ProtocolTypeKey.Unit
                  else ProtocolTypeKey.Nominal(id)
                )
                .toRight(ProtocolLookupError.InvalidConcreteType(current))
            case Some(struct: TypeStruct) if struct.id == ref.resolvedId =>
              struct.id
                .map(ProtocolTypeKey.Nominal(_))
                .toRight(ProtocolLookupError.InvalidConcreteType(current))
            case _ => ProtocolLookupError.InvalidConcreteType(current).asLeft
        case struct: TypeStruct =>
          struct.id
            .filter(id =>
              index.lookupType(id).exists {
                case node: TypeStruct => node.id.contains(id)
                case _ => false
              }
            )
            .map(ProtocolTypeKey.Nominal(_))
            .toRight(ProtocolLookupError.InvalidConcreteType(current))
        case TypeGroup(_, List(inner)) => loop(inner, aliases)
        case TypeScheme(_, Nil, body) => loop(body, aliases)
        case _:        TypeUnit => ProtocolTypeKey.Unit.asRight
        case function: TypeFn =>
          for
            params <- function.parameters.toList.traverse: input =>
              loop(input.tpe, aliases).map: key =>
                if input.evaluation == Evaluation.ByName then ProtocolTypeKey.ByName(key) else key
            result <- loop(function.returnType, aliases)
          yield ProtocolTypeKey.Function(params, result)
        case tuple: TypeTuple =>
          tuple.elements.traverse(loop(_, aliases)).map(ProtocolTypeKey.Tuple(_))
        case _ => ProtocolLookupError.InvalidConcreteType(current).asLeft

    loop(tpe, Set.empty)

/** The comparable part of a type used to find a protocol instance in a map.
  *
  * Comparing AST nodes directly would include source positions and written names. Instead, a
  * nominal type uses its resolved declaration ID, and an alias uses its target's key. For example,
  * if Count aliases Int, Count and Int have the same key. Separate nominal types Metres and Seconds
  * have different keys even if both have the LLVM representation i64.
  *
  * Function keys mark by-name inputs, distinguishing them from eager inputs of the same type.
  * Function and tuple keys compare component types recursively. An alias of the function type Int
  * -> Int has the same key as that function type written directly. These keys describe identity
  * only; they do not select a protocol or prove that an instance exists.
  */
enum ProtocolTypeKey derives CanEqual:
  case Nominal(id: String)
  case Unit
  case ByName(value: ProtocolTypeKey)
  case Function(params: List[ProtocolTypeKey], result: ProtocolTypeKey)
  case Tuple(elements: List[ProtocolTypeKey])

/** Current nodes returned by a signature lookup; the registry itself retains only their IDs. */
case class ProtocolSignatureCandidates(
  protocol:        Protocol,
  signature:       ProtocolSignature,
  implementations: List[ProtocolImplementation]
)

/** One concrete meaning of a signature, before arguments and expected types select it. */
case class ProtocolImplementation(instanceId: String, typeKey: ProtocolTypeKey, binding: Bnd)

/** The pair that must be unique: one protocol and one concrete type. Num Int and Clone Int share a
  * type key but have different protocol IDs and instance keys.
  */
case class ProtocolInstanceKey(protocolId: String, concreteType: ProtocolTypeKey)

enum ProtocolLookupError:
  case RejectedDeclaration(causes: Vector[DiagnosticId])
  case MissingId(node: AstNode)
  case MissingNode(id: String)
  case WrongNode(id: String, expected: String)
  case MissingProtocol(id: String)
  case MissingSignature(protocolId: String, signatureId: String)
  case MissingInstance(key: ProtocolInstanceKey)
  case MissingInstanceId(id: String)
  case MissingMemberBinding(instanceId: String, signatureId: String)
  case DuplicateProtocol(id: String)
  case DuplicateSignature(id: String)
  case DuplicateInstance(key: ProtocolInstanceKey)
  case DuplicateInstanceId(id: String)
  case DuplicateMemberBinding(instanceId: String, signatureId: String)
  case InvalidConcreteType(tpe: Type)

/** A visible ordinary value or a protocol's callable requirement, before instance selection.
  * Looking up Num's + returns Signature(numId, plusSignatureId), even without a Num Int instance.
  * That lets the later type checker distinguish a missing instance from an undefined name.
  */
enum ProtocolCandidate derives CanEqual:
  case Declaration(bindingId: String)
  case Signature(protocolId: String, signatureId: String)

  def id: String = this match
    case Declaration(bindingId) => bindingId
    case Signature(_, signatureId) => signatureId
