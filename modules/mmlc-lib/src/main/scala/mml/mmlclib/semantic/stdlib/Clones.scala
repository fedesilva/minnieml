package mml.mmlclib.semantic.stdlib

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.semantic.{BindingIds, ResolvablesIndexer}

/** Prepends the Clone protocol, the native `clone_*` functions and the instances that call them. */
def injectStandardClones(module: Module): Module =
  val source       = SourceOrigin.Synth
  val variable     = TypeVariable(source, "T")
  val operatorName = OpMangling.mangleOp("^", 1)
  val signature = ProtocolSignature(
    source     = source,
    nameNode   = Name.synth("^"),
    params     = List(FnParam(source, Name.synth("value"), typeAsc = variable.some)),
    returnType = variable,
    meta = BindingMeta(
      kind         = BindingKind.Operator(95, Associativity.Right),
      arity        = CallableArity.Unary,
      originalName = "^",
      mangledName  = operatorName
    )
  )
  val protocol = standardProtocol("Clone", variable, List(signature))
  val nativeTypes = List(
    "String",
    "Buffer",
    "Rng",
    "IntArray",
    "StringArray",
    "FloatArray",
    "DoubleArray"
  )
  val declarations = nativeTypes.flatMap { typeName =>
    val tpe        = standardType(typeName)
    val helperName = s"clone_$typeName"
    val helper = mkFn(
      helperName,
      List(typedParam("value", tpe)),
      tpe,
      NativeImpl(
        source,
        memEffect    = MemEffect.Alloc.some,
        nativeSymbol = s"__clone_$typeName".some
      )
    )

    val body = Expr(
      source,
      List(
        Ref(source, helperName, resolvedId = helper.id),
        Ref(source, "value")
      )
    )
    val member = Bnd(
      source   = source,
      nameNode = Name.synth("^"),
      value = Expr(
        source,
        List(
          Lambda(
            source,
            List(FnParam(source, Name.synth("value"))),
            body,
            Nil
          )
        )
      ),
      id = BindingIds.instanceMember(stdlibInstanceId("Clone", typeName), operatorName).some
    )
    val instance = standardInstance(
      "Clone",
      typeName,
      List(ProtocolInstanceMember(member, BindingOrigin.Operator))
    )
    List(helper, instance)
  }

  ResolvablesIndexer.refresh(module.copy(members = protocol :: declarations ::: module.members))
