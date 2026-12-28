package mml.mmlclib.codegen.emitter

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{TypeMemoryQueries, TypeQueries}
import mml.mmlclib.codegen.emitter.expression.{ClosureTarget, CompiledArg, compileCallableCall}

/** The value of every array: its element count and a pointer to its slots. The runtime defines the
  * same layout as struct Array, which mml_args_to_array returns.
  */
private[emitter] object ArrayHeader:

  val name:     String = "struct.Array"
  val llvmType: String = s"%$name"

  enum Field(val typ: String):
    case Length extends Field("i32")
    case Data   extends Field("ptr")

    def extract(result: String, header: String): String =
      s"  $result = extractvalue $llvmType $header, $ordinal"

    def insert(result: String, header: String, value: String): String =
      s"  $result = insertvalue $llvmType $header, $typ $value, $ordinal"

  val definition: String = emitTypeDefinition(name, Field.values.toList.map(_.typ))

/** Emits a specialized callable body for each concrete array operation. */
private[emitter] object ArrayEmitter:

  import ArrayHeader.Field.{Data, Length}

  /** Emit the body of a concrete intrinsic using the element layout from its signature. */
  def compile(
    body:   IntrinsicImpl,
    lambda: Lambda,
    state:  CodeGenState
  ): Either[CodeGenError, FunctionBody] =
    for
      signature <- lambda.typeSpec
        .flatMap(resolveToTypeFn(_, state.resolvables))
        .toRight(CodeGenError(CodeGenReason.MissingCallableSignature, body.some))
      receiver =
        if body.operation.returnsOwnedArray
        then signature.returnType
        else signature.paramTypes.head
      element <- TypeQueries
        .asArray(receiver, state.resolvables)
        .map(_.element)
        .toRight(CodeGenError(CodeGenReason.UnsupportedLayout(receiver), body.some))
      typ <- getLlvmType(element, state)
      layout <- state.layout.of(typ, state)
      slots = Slots(element, typ, layout, body)
      result <- slots.emit(lambda.params.size, state)
    yield result

  /** Emits storage operations for one element type using the target's stride and alignment. Unit
    * elements retain initializer effects without loading or storing a value.
    *
    * The receiver is `%0`, an index is `%1` and a replacement is `%2`. array_init takes the length
    * and the callback instead, and a literal takes its elements. The helpers share fixed names, so
    * each can run once per function: `source` defines `%length` and `%source`, `allocate` defines
    * `%data`, `%header` and `%array`, and `load` defines `%slot` and `%old`.
    */
  private case class Slots(element: Type, typ: String, layout: TypeLayout, body: IntrinsicImpl):

    /** Allocates storage for the given number of slots. The call itself carries noalias, because
      * linking the runtime discards attributes that appear only on the declaration. LLVM can then
      * keep loaded slots across calls that cannot reach the array.
      */
    private def allocate(count: String, state: CodeGenState): CodeGenState =
      state
        .withFunctionDeclaration("__mml_array_allocate", "ptr", List("i32", "i64", "i64"))
        .emit(
          s"  %data = call noalias ptr @__mml_array_allocate(i32 $count, " +
            s"i64 ${layout.size}, i64 ${layout.alignment})"
        )
        .emit(Length.insert("%header", "undef", count))
        .emit(Data.insert("%array", "%header", "%data"))

    private def address(
      base:  String,
      index: String,
      name:  String,
      state: CodeGenState
    ): CodeGenState =
      state.emit(s"  %$name = getelementptr inbounds $typ, ptr $base, i32 $index")

    private def store(
      value: String,
      index: String,
      name:  String,
      state: CodeGenState
    ): CodeGenState =
      if typ == "void" then state
      else address("%data", index, name, state).emit(s"  store $typ $value, ptr %$name")

    private def load(index: String, state: CodeGenState): CodeGenState =
      if typ == "void" then state
      else address("%source", index, "slot", state).emit(s"  %old = load $typ, ptr %slot")

    private def source(state: CodeGenState): CodeGenState =
      state
        .emit(Length.extract("%length", "%0"))
        .emit(Data.extract("%source", "%0"))

    /** Destroys the loaded element. */
    private def destroyElement(state: CodeGenState): Either[CodeGenError, CodeGenState] =
      val closure = TypeQueries.canonical(element, state.resolvables).exists(_.isInstanceOf[TypeFn])
      body.elementHelper
        .toRight(CodeGenError(CodeGenReason.MissingDestructionTarget, body.some))
        .flatMap { target =>
          if closure then destroyClosureValue("%old", target, state, body)
          else callDestructor(target, "%old", typ, state, body)
        }

    /** Calls the loaded element's Clone member. */
    private def cloneElement(state: CodeGenState): Either[CodeGenError, CompileResult] =
      for
        target <- body.elementHelper
          .flatMap(state.resolvables.lookup)
          .collect { case b: Bnd => b }
          .toRight(CodeGenError(CodeGenReason.MissingElementCloneTarget, body.some))
        signature <- target.typeSpec
          .flatMap(resolveToTypeFn(_, state.resolvables))
          .toRight(CodeGenError(CodeGenReason.MissingCallableSignature, target.some))
        ref = Ref(body.source, target.name, resolvedId = target.id, typeSpec = target.typeSpec)
        arg = CompiledArg("%old", typ, element.some)
        cloned <- compileCallableCall(ref, List(arg), signature.returnType.some, state)
      yield cloned

    /** Validates the index before any address is computed. */
    private def checkIndex(state: CodeGenState): CodeGenState =
      state
        .withFunctionDeclaration("__mml_array_check", "void", List("i32", "i32"))
        .emit("  call void @__mml_array_check(i32 %length, i32 %1)")

    /** Reads or replaces the slot at `%1` once `source` has run. A read returns the stored value
      * without cloning it. A write takes ownership of `%2` and destroys the old element.
      */
    private def access(state: CodeGenState): Either[CodeGenError, FunctionBody] =
      if typ == "void" then FunctionBody(state).asRight
      else if body.operation.readsElement then FunctionBody(load("%1", state), "%old".some).asRight
      else
        val cleanup = TypeMemoryQueries.requiresDestruction(element, state.resolvables)
        val slot =
          if cleanup then load("%1", state) else address("%source", "%1", "slot", state)
        // The old element's destructor can read this slot and must see the replacement.
        val installed = slot.emit(s"  store $typ %2, ptr %slot")
        if cleanup then destroyElement(installed).map(FunctionBody(_))
        else FunctionBody(installed).asRight

    /** Visit each slot in ascending order, with its index in `%i`. Empty arrays branch directly to
      * the exit. The loop must start in the entry block, and a function can contain only one.
      */
    private def loop(count: String, state: CodeGenState)(
      step: CodeGenState => Either[CodeGenError, CodeGenState]
    ): Either[CodeGenError, CodeGenState] =
      val start = state
        .emit(s"  %empty = icmp eq i32 $count, 0")
        .emit("  br i1 %empty, label %done, label %visit")
        .emit("visit:")
        .emit("  %i = phi i32 [ 0, %entry ], [ %next, %advance ]")

      step(start).map(
        _.emit("  br label %advance")
          .emit("advance:")
          .emit("  %next = add nuw nsw i32 %i, 1")
          .emit(s"  %more = icmp ult i32 %next, $count")
          .emit("  br i1 %more, label %visit, label %done")
          .emit("done:")
      )

    private def initialize(state: CodeGenState): Either[CodeGenError, FunctionBody] =
      val (target, prepared) = ClosureTarget.extract("%1", allocate("%0", state))
      loop("%0", prepared) { current =>
        val (result, called) = target.emitCall(typ, List("i32" -> "%i"), current)
        result.fold(called)(value => store(s"%$value", "%i", "dst", called)).asRight
      }.map(FunctionBody(_, "%array".some))

    private def duplicate(state: CodeGenState): Either[CodeGenError, FunctionBody] =
      val prepared = allocate("%length", source(state))
      loop("%length", prepared) { current =>
        val loaded = load("%i", current)
        if TypeMemoryQueries.copiesByValue(element, state.resolvables) then
          store("%old", "%i", "dst", loaded).asRight
        else cloneElement(loaded).map(copy => store(copy.operandStr, "%i", "dst", copy.state))
      }.map(FunctionBody(_, "%array".some))

    private def destroy(state: CodeGenState): Either[CodeGenError, FunctionBody] =
      val prepared = source(state)
      val released =
        if TypeMemoryQueries.requiresDestruction(element, state.resolvables) then
          loop("%length", prepared)(s => destroyElement(load("%i", s)))
        else prepared.asRight[CodeGenError]
      released.map(s =>
        FunctionBody(
          s.withFunctionDeclaration("mml_free_raw", "void", List("ptr"))
            .emit("  call void @mml_free_raw(ptr %source)")
        )
      )

    def emit(arity: Int, state: CodeGenState): Either[CodeGenError, FunctionBody] =
      body.operation match
        case ArrayOp.Length =>
          FunctionBody(state.emit(Length.extract("%length", "%0")), "%length".some).asRight
        case ArrayOp.Get | ArrayOp.Set => access(checkIndex(source(state)))
        case ArrayOp.UnsafeGet | ArrayOp.UnsafeSet => access(source(state))
        case ArrayOp.Empty => FunctionBody(state, "zeroinitializer".some).asRight
        case ArrayOp.Init => initialize(state)
        case ArrayOp.Clone => duplicate(state)
        case ArrayOp.Destroy => destroy(state)
        case ArrayOp.Literal =>
          val filled = (0 until arity).foldLeft(allocate(arity.toString, state)) { (current, i) =>
            store(s"%$i", i.toString, s"slot$i", current)
          }
          FunctionBody(filled, "%array".some).asRight
