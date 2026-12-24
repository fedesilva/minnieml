package mml.mmlclib.semantic.stdlib

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.semantic.ResolvablesIndexer

private[stdlib] def intToString: Bnd = toStringFunction("int_to_str", "Int")

private[stdlib] def floatToString: Bnd = toStringFunction("float_to_str", "Float")

private[stdlib] def int64ToString: Bnd = toStringFunction("int64_to_str", "Int64")

private[stdlib] def stringToInt: Bnd =
  mkFn("str_to_int", List(typedParam("a", standardType("String"))), standardType("Int"))

private def toStringFunction(name: String, inputType: String): Bnd =
  mkFn(name, List(typedParam("a", standardType(inputType))), standardType("String"), allocating)

/** Inject ToString for scalar values, strings, and Unit, and ToFixedString for Float and Double.
  * Each instance member names its runtime function explicitly, because protocol lowering otherwise
  * calls a native symbol named after the member (`to_str` or `to_str_fixed`).
  */
def injectStringConverters(module: Module): Module =
  val parameter  = TypeVariable(SourceOrigin.Synth, "T")
  val stringType = standardType("String")

  val toStringProtocol = standardProtocol(
    "ToString",
    parameter,
    List(standardFunctionSignature("to_str", List("value" -> parameter), stringType))
  )
  val toStringInstances = List(
    "Int" -> "int_to_str",
    "Float" -> "float_to_str",
    "Int64" -> "int64_to_str",
    "Int8" -> "int8_to_str",
    "Int16" -> "int16_to_str",
    "Double" -> "double_to_str",
    "Bool" -> "bool_to_str",
    "Char" -> "char_to_str",
    "SizeT" -> "sizet_to_str",
    "Unit" -> "unit_to_str",
    "String" -> "__clone_String",
    "CString" -> "cstring_to_str"
  ).map { (typeName, nativeSymbol) =>
    standardFunctionInstance(
      "ToString",
      typeName,
      List(stringConverter("to_str", List("value"), nativeSymbol))
    )
  }

  // The runtime formats `value` with `digits` decimals. It panics on a negative digit count and on
  // one whose result could reach INT32_MAX bytes. A String's Int32 length caps the result at
  // INT32_MAX bytes, and Darwin's snprintf rejects a result of exactly that length.
  val toFixedStringProtocol = standardProtocol(
    "ToFixedString",
    parameter,
    List(
      standardFunctionSignature(
        "to_str_fixed",
        List("value" -> parameter, "digits" -> standardType("Int")),
        stringType
      )
    )
  )
  val toFixedStringInstances = List(
    "Float" -> "float_to_str_fixed",
    "Double" -> "double_to_str_fixed"
  ).map { (typeName, nativeSymbol) =>
    standardFunctionInstance(
      "ToFixedString",
      typeName,
      List(stringConverter("to_str_fixed", List("value", "digits"), nativeSymbol))
    )
  }

  val members = (toStringProtocol :: toStringInstances) :::
    (toFixedStringProtocol :: toFixedStringInstances)
  ResolvablesIndexer.refresh(module.copy(members = members ::: module.members))

/** Returns the instance member `name` with parameters `params`, implemented by the runtime function
  * `nativeSymbol`; MML code that calls the member owns the String it returns (`MemEffect.Alloc`).
  */
private def stringConverter(
  name:         String,
  params:       List[String],
  nativeSymbol: String
): NativeMember =
  NativeMember(
    name,
    params,
    NativeImpl(
      SourceOrigin.Synth,
      memEffect    = MemEffect.Alloc.some,
      nativeSymbol = nativeSymbol.some
    )
  )
