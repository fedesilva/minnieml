package mml.mmlclib.semantic.stdlib

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.semantic.BindingIds

/** One native function member of an injected instance: its name, its parameter names, and its
  * native body. ProtocolChecker supplies the parameter types and callable metadata from the
  * protocol signature with the same name.
  */
private[stdlib] case class NativeMember(name: String, params: List[String], native: NativeImpl)

/** Returns the injected protocol `name` with type parameter `parameter` and the given signatures.
  * Its ID is `stdlib::protocol::<name>`. Each signature's ID is
  * `<protocol ID>::signature::<mangled>`, the form IdAssigner gives source protocol signatures.
  */
private[stdlib] def standardProtocol(
  name:       String,
  parameter:  TypeVariable,
  signatures: List[ProtocolSignature]
): Protocol =
  val id = stdlibProtocolId(name)
  Protocol(
    source        = SourceOrigin.Synth,
    nameNode      = Name.synth(name),
    typeParameter = parameter,
    signatures = signatures.map { signature =>
      signature.copy(id = BindingIds.protocolSignature(id, signature.meta.mangledName).some)
    },
    id = id.some
  )

/** Returns the function signature `name` with typed parameters. `standardProtocol` assigns its ID.
  */
private[stdlib] def standardFunctionSignature(
  name:       String,
  params:     List[(String, Type)],
  returnType: Type
): ProtocolSignature =
  val source = SourceOrigin.Synth
  ProtocolSignature(
    source   = source,
    nameNode = Name.synth(name),
    params = params.map { (param, tpe) =>
      FnParam(source, Name.synth(param), typeAsc = tpe.some)
    },
    returnType = returnType,
    meta = BindingMeta(
      kind         = BindingKind.Function,
      arity        = CallableArity.fromParameterCount(params.size),
      originalName = name,
      mangledName  = name
    )
  )

/** Returns the instance of the injected protocol `protocolName` for the standard type `typeName`,
  * with ID `stdlib::instance::<protocol>::<type>`. Members are used as given, so callers assign
  * their IDs.
  */
private[stdlib] def standardInstance(
  protocolName: String,
  typeName:     String,
  members:      List[ProtocolInstanceMember]
): ProtocolInstance =
  val source = SourceOrigin.Synth
  ProtocolInstance(
    source   = source,
    protocol = ProtocolRef(source, Name.synth(protocolName), stdlibProtocolId(protocolName).some),
    concreteType = standardType(typeName),
    members      = members,
    id           = stdlibInstanceId(protocolName, typeName).some
  )

/** Returns a `standardInstance` whose members are the given native functions, each with ID
  * `stdlib::instance::<protocol>::<type>::<member>`.
  */
private[stdlib] def standardFunctionInstance(
  protocolName: String,
  typeName:     String,
  members:      List[NativeMember]
): ProtocolInstance =
  val source     = SourceOrigin.Synth
  val instanceId = stdlibInstanceId(protocolName, typeName)
  val instanceMembers = members.map { member =>
    val lambda = Lambda(
      source   = source,
      params   = member.params.map(param => FnParam(source, Name.synth(param))),
      body     = Expr(source, List(member.native)),
      captures = Nil
    )
    val binding = Bnd(
      source   = source,
      nameNode = Name.synth(member.name),
      value    = Expr(source, List(lambda)),
      id       = BindingIds.instanceMember(instanceId, member.name).some
    )
    ProtocolInstanceMember(binding, BindingOrigin.Function)
  }

  standardInstance(protocolName, typeName, instanceMembers)

private[semantic] def stdlibProtocolId(name: String): String =
  DeclarationIds.declaration("stdlib", name, "protocol")

private[stdlib] def stdlibInstanceId(protocolName: String, typeName: String): String =
  s"stdlib::instance::$protocolName::$typeName"
