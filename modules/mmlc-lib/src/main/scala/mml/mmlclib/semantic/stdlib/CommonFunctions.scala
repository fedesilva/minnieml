package mml.mmlclib.semantic.stdlib

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.semantic.BindingIds

/** Adds standard functions, wrapper operators and protocols to the module. Each protocol injector
  * prepends its declarations, so the Clone protocol comes first. Each native `clone_*` function
  * immediately precedes its Clone instance. FloatingPointMath, ToString and ToFixedString follow,
  * each with its instances. Next come the common functions, the wrapper operators and the original
  * module members, in that order.
  */
def injectCommonFunctions(module: Module): Module =
  val functions = ioAndStrings ::: randomFunctions ::: bufferFunctions :::
    (int64ToString :: numericConverters) ::: fileFunctions ::: destructors :::
    arrayFunctions ::: bufferOperators ::: stringOperators

  val withFunctions = module.copy(
    members     = functions ::: module.members,
    resolvables = module.resolvables.updatedAll(functions)
  )
  injectStandardClones(injectStandardMath(injectStringConverters(withFunctions)))

private[stdlib] def typedParam(name: String, tpe: TypeRef, consuming: Boolean = false): FnParam =
  FnParam(SourceOrigin.Synth, Name.synth(name), typeAsc = tpe.some, consuming = consuming)

/** A native function body that marks the return value as owned by the caller. */
private[stdlib] def allocating: NativeImpl =
  NativeImpl(SourceOrigin.Synth, memEffect = MemEffect.Alloc.some)

/** Builds a standard function with ID `stdlib::bnd::<name>`, an explicit signature and a runtime or
  * LLVM template body.
  */
private[stdlib] def mkFn(
  name:       String,
  params:     List[FnParam],
  returnType: Type,
  native:     NativeImpl = NativeImpl(SourceOrigin.Synth)
): Bnd =
  val meta = BindingMeta(
    kind         = BindingKind.Function,
    arity        = CallableArity.fromParameterCount(params.size),
    originalName = name,
    mangledName  = name
  )
  binding(meta, params, returnType, List(native))

/** Defines a binary operator that calls the named standard function with both operands. */
private def binaryWrapperOperator(
  name:       String,
  prec:       Int,
  assoc:      Associativity,
  fnName:     String,
  param1Type: TypeRef,
  param2Type: TypeRef,
  returnType: TypeRef
): Bnd =
  val source = SourceOrigin.Synth
  val params = List(typedParam("a", param1Type), typedParam("b", param2Type))
  val callee = Ref(source, fnName, resolvedId = BindingIds.declaration("stdlib", fnName).some)
  val meta = BindingMeta(
    kind         = BindingKind.Operator(prec, assoc),
    arity        = CallableArity.Binary,
    originalName = name,
    mangledName  = OpMangling.mangleOp(name, 2)
  )
  binding(meta, params, returnType, List(callee, Ref(source, "a"), Ref(source, "b")))

/** A top-level standard library binding. The mangled name distinguishes operator arities. */
private def binding(
  meta:       BindingMeta,
  params:     List[FnParam],
  returnType: Type,
  body:       List[Term]
): Bnd =
  val source = SourceOrigin.Synth
  val lambda = Lambda(
    source   = source,
    params   = params,
    body     = Expr(source, body),
    captures = Nil,
    typeAsc  = returnType.some
  )
  Bnd(
    source   = source,
    nameNode = Name.synth(meta.mangledName),
    value    = Expr(source, List(lambda)),
    typeAsc  = returnType.some,
    meta     = meta.some,
    id       = BindingIds.declaration("stdlib", meta.mangledName).some
  )

private def stringType = standardType("String")
private def intType    = standardType("Int")
private def unitType   = standardType("Unit")
private def bufferType = standardType("Buffer")

private def ioAndStrings: List[Bnd] =
  def strings = List(typedParam("a", stringType), typedParam("b", stringType))

  List(
    mkFn("print", List(typedParam("a", stringType)), unitType),
    mkFn("println", List(typedParam("a", stringType)), unitType),
    mkFn("mml_sys_flush", Nil, unitType),
    mkFn("readline", Nil, stringType, allocating),
    mkFn("concat", strings, stringType, allocating),
    mkFn("str_eq", strings, standardType("Bool")),
    mkFn("str_strip_margin", List(typedParam("a", stringType)), stringType, allocating),
    intToString,
    floatToString,
    stringToInt,
    mkFn("to_cstr", List(typedParam("s", stringType)), standardType("CString"), allocating)
  )

private def randomFunctions: List[Bnd] =
  def rngType = standardType("Rng")
  def rng     = typedParam("rng", rngType)

  List(
    mkFn("rng_new", List(typedParam("seed", intType)), rngType, allocating),
    mkFn("rng_new_random", Nil, rngType, allocating),
    mkFn("rng_next", List(rng), intType),
    mkFn("rng_between", List(rng, typedParam("min", intType), typedParam("max", intType)), intType)
  )

private def bufferFunctions: List[Bnd] =
  def fd           = typedParam("fd", intType)
  def size         = typedParam("size", intType)
  def buffer       = typedParam("b", bufferType)
  def stringParams = List(buffer, typedParam("s", stringType))
  def intParams    = List(buffer, typedParam("n", intType))
  def floatParams  = List(buffer, typedParam("n", standardType("Float")))

  List(
    mkFn("mkBuffer", Nil, bufferType, allocating),
    mkFn("mkBufferWithFd", List(fd), bufferType, allocating),
    mkFn("mkBufferWithFdAndSize", List(fd, size), bufferType, allocating),
    mkFn("mkBufferWithSize", List(size), bufferType, allocating),
    mkFn("flush", List(buffer), unitType),
    mkFn("buffer_write", stringParams, unitType),
    mkFn("buffer_writeln", stringParams, unitType),
    mkFn("buffer_write_byte", intParams, unitType),
    mkFn("buffer_write_int", intParams, unitType),
    mkFn("buffer_writeln_int", intParams, unitType),
    mkFn("buffer_write_float", floatParams, unitType),
    mkFn("buffer_writeln_float", floatParams, unitType)
  )

private def fileFunctions: List[Bnd] =
  def path = List(typedParam("path", stringType))
  def fd   = List(typedParam("fd", intType))

  List(
    mkFn("open_file_read", path, intType),
    mkFn("open_file_write", path, intType),
    mkFn("open_file_append", path, intType),
    mkFn("close_file", fd, unitType),
    mkFn("read_line_fd", fd, stringType, allocating)
  )

/** Heap destructors consume their arguments. `mml_free_raw` frees the storage addressed by a
  * `RawPtr` without consuming the pointer value, whose ownership MML does not track.
  */
private def destructors: List[Bnd] =
  List(
    mkFn(
      "free_cstr",
      List(typedParam("s", standardType("CString"), consuming = true)),
      unitType,
      NativeImpl(SourceOrigin.Synth, nativeSymbol = "free".some)
    ),
    mkFn("__free_String", List(typedParam("s", stringType, consuming = true)), unitType),
    mkFn("__free_Buffer", List(typedParam("b", bufferType, consuming = true)), unitType),
    mkFn("__free_Rng", List(typedParam("rng", standardType("Rng"), consuming = true)), unitType),
    mkFn("mml_free_raw", List(typedParam("p", standardType("RawPtr"))), unitType)
  )

private def arrayFunctions: List[Bnd] =
  def intArrayType    = standardType("IntArray")
  def stringArrayType = standardType("StringArray")
  def floatArrayType  = standardType("FloatArray")
  def doubleArrayType = standardType("DoubleArray")

  /** Builds native bindings for one numeric array type. Creation returns an owned array. Length,
    * fill and both checked and unchecked access borrow it. Only IntArray has fill.
    */
  def numericArrayFunctions(prefix: String, array: TypeRef, element: TypeRef): List[Bnd] =

    def arr         = typedParam("arr", array)
    def value       = typedParam("value", element)
    def readParams  = List(arr, typedParam("idx", intType))
    def writeParams = readParams :+ value

    val create = mkFn(
      s"${prefix}_new",
      List(typedParam("size", intType)),
      array,
      allocating
    )
    val fill = Option.when(array.resolvedId == intArrayType.resolvedId)(
      mkFn("ar_int_fill", List(arr, value), unitType)
    )

    create :: fill.toList ::: List(
      mkFn(s"${prefix}_set", writeParams, unitType),
      mkFn(s"${prefix}_get", readParams, element),
      mkFn(s"unsafe_${prefix}_set", writeParams, unitType),
      mkFn(s"unsafe_${prefix}_get", readParams, element),
      mkFn(s"${prefix}_len", List(arr), intType)
    )

  // StringArray takes ownership of stored strings and provides only checked access.
  val stringArrayFunctions = List(
    mkFn("ar_str_new", List(typedParam("size", intType)), stringArrayType, allocating),
    mkFn(
      "ar_str_set",
      List(
        typedParam("arr", stringArrayType),
        typedParam("idx", intType),
        typedParam("value", stringType, consuming = true)
      ),
      unitType
    ),
    mkFn(
      "ar_str_get",
      List(typedParam("arr", stringArrayType), typedParam("idx", intType)),
      stringType
    ),
    mkFn("ar_str_len", List(typedParam("arr", stringArrayType)), intType)
  )

  val arrayDestructors = List(intArrayType, stringArrayType, floatArrayType, doubleArrayType)
    .map { array =>
      mkFn(s"__free_${array.name}", List(typedParam("a", array, consuming = true)), unitType)
    }

  numericArrayFunctions("ar_int", intArrayType, intType) ++
    stringArrayFunctions ++
    numericArrayFunctions("ar_float", floatArrayType, standardType("Float")) ++
    numericArrayFunctions("ar_double", doubleArrayType, standardType("Double")) ++
    arrayDestructors

private def bufferOperators: List[Bnd] =
  def write(name: String, valueType: TypeRef): Bnd =
    binaryWrapperOperator(
      name,
      20,
      Associativity.Left,
      s"buffer_$name",
      bufferType,
      valueType,
      unitType
    )

  List(
    write("write", stringType),
    write("writeln", stringType),
    write("write_byte", intType),
    write("write_int", intType),
    write("writeln_int", intType),
    write("write_float", standardType("Float")),
    write("writeln_float", standardType("Float"))
  )

private def stringOperators: List[Bnd] =
  List(
    binaryWrapperOperator(
      "++",
      61,
      Associativity.Right,
      "concat",
      stringType,
      stringType,
      stringType
    )
  )
