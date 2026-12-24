package mml.mmlclib.semantic.stdlib

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.semantic.BindingIds

private val aliases = List("Int" -> "Int32", "Byte" -> "Int8", "Word" -> "Int8")

/** Returns the declaration ID for a standard type name. An alias has its own ID, distinct from the
  * ID of its target type.
  */
private[semantic] def stdlibTypeId(name: String): Option[String] =
  val kind = if aliases.exists((alias, _) => alias == name) then "typealias" else "typedef"
  BindingIds.declaration("stdlib", name, kind).some

/** Returns a reference resolved to the named standard type or alias. */
private[stdlib] def standardType(name: String): TypeRef =
  TypeRef(SourceOrigin.Synth, name, stdlibTypeId(name))

/** Prepends the standard types and aliases and indexes them by declaration ID. */
def injectBasicTypes(module: Module): Module =
  val source = SourceOrigin.Synth

  def definition(name: String, repr: NativeType): TypeDef =
    TypeDef(
      source   = source,
      nameNode = Name.synth(name),
      typeSpec = repr.some,
      id       = stdlibTypeId(name)
    )

  def primitive(name: String, llvmType: String): TypeDef =
    definition(name, NativePrimitive(source, llvmType))

  def pointer(name: String, element: String): TypeDef =
    definition(name, NativePointer(source, element))

  // String and the native arrays are heap types with a signed 32-bit length and a data pointer.
  def sizedBuffer(name: String, pointerType: String): TypeDef =
    val fields = List("length" -> standardType("Int32"), "data" -> standardType(pointerType))
    definition(name, NativeStruct(source, fields, memEffect = MemEffect.Alloc.some))

  val scalarsAndStrings = List(
    primitive("Int64", "i64"),
    primitive("Int32", "i32"),
    primitive("Int16", "i16"),
    primitive("Int8", "i8"),
    primitive("Float", "float"),
    primitive("Double", "double"),
    primitive("Bool", "i1"),
    pointer("CharPtr", "i8"),
    definition(
      "CString",
      NativePointer(source, "i8", memEffect = MemEffect.Alloc.some, freeFn = "free_cstr".some)
    ),
    primitive("RawPtr", "ptr"),
    sizedBuffer("String", "CharPtr"),
    primitive("SizeT", "i64"),
    primitive("Char", "i8"),
    primitive("Unit", "void")
  )

  val typeAliases = aliases.map { (name, target) =>
    TypeAlias(
      source   = source,
      nameNode = Name.synth(name),
      typeRef  = standardType(target),
      id       = stdlibTypeId(name)
    )
  }

  val handlesAndArrays = List(
    definition("Buffer", NativePointer(source, "i8", memEffect = MemEffect.Alloc.some)),
    definition("Rng", NativePointer(source, "i8", memEffect = MemEffect.Alloc.some)),
    pointer("Int64Ptr", "i64"),
    pointer("Int32Ptr", "i32"),
    pointer("StringPtr", "%struct.String"),
    pointer("FloatPtr", "float"),
    pointer("DoublePtr", "double"),
    sizedBuffer("IntArray", "Int32Ptr"),
    sizedBuffer("StringArray", "StringPtr"),
    sizedBuffer("FloatArray", "FloatPtr"),
    sizedBuffer("DoubleArray", "DoublePtr")
  )

  val types = scalarsAndStrings ::: typeAliases ::: handlesAndArrays
  module.copy(
    members     = types ::: module.members,
    resolvables = module.resolvables.updatedAllTypes(types)
  )
