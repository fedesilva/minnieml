package mml.mmlclib.semantic.stdlib

import cats.data.NonEmptyList
import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.IntrinsicBody

/** Generic array declarations and the calls denoted by bracket syntax. */
private[semantic] object ArrayFunctions:

  private val byNameConstructor = "array_new"
  private val byNameId          = DeclarationIds.standardBinding(byNameConstructor)

  /** True for the array functions that the compiler supplies, generic or specialized: array_new and
    * every function whose body is an array intrinsic.
    */
  def isLibrary(binding: Bnd): Boolean =
    binding.id.contains(byNameId) || binding.value.terms.exists {
      case lambda: Lambda =>
        IntrinsicBody(lambda).isDefined || lambda.meta.flatMap(_.templateId).contains(byNameId)
      case _ => false
    }

  private val source   = SourceOrigin.Synth
  private val variable = TypeVariable(source, "'T")
  private val array    = TypeArray(source, variable)
  private val int      = standardType("Int")
  private val unit     = standardType("Unit")

  /** Operations with a generic declaration. ArrayMemory declares Clone and Destroy separately for
    * each concrete array type.
    */
  private type DeclaredOp = ArrayOp.Get.type | ArrayOp.Set.type | ArrayOp.UnsafeGet.type |
    ArrayOp.UnsafeSet.type | ArrayOp.Length.type | ArrayOp.Empty.type | ArrayOp.Init.type |
    ArrayOp.Literal.type

  private def name(op: DeclaredOp, arity: Int): String = op match
    case ArrayOp.Get => "array_get"
    case ArrayOp.Set => "array_set"
    case ArrayOp.UnsafeGet => "array_unsafe_get"
    case ArrayOp.UnsafeSet => "array_unsafe_set"
    case ArrayOp.Length => "length"
    case ArrayOp.Empty => "array_empty"
    case ArrayOp.Init => "array_init"
    case ArrayOp.Literal => s"__array_literal_$arity"

  /** Bind array syntax to the standard declaration even inside a shadowing local scope. The
    * generated name shares the expression's diagnostic span without claiming its tokens.
    */
  private def reference(op: DeclaredOp, origin: SourceOrigin, arity: Int = 0): Ref =
    val symbol = name(op, arity)
    Ref(origin.derived, symbol, resolvedId = DeclarationIds.standardBinding(symbol).some)

  /** Declares the generic array operations and array_new. Each nonempty literal arity in the module
    * gets a constructor with one consuming parameter per slot.
    */
  def declarations(module: Module): List[Bnd] =
    def parameter(name: String, tpe: Type, consuming: Boolean = false): FnParam =
      FnParam(source, Name.synth(name), typeAsc = tpe.some, consuming = consuming)

    def declaration(op: DeclaredOp, params: List[FnParam], result: Type): Bnd =
      val symbol = name(op, params.size)
      val meta = BindingMeta(
        BindingKind.Function,
        CallableArity.fromParameterCount(params.size),
        symbol,
        symbol,
        inlineHint = true
      )
      binding(meta, params, result, List(IntrinsicImpl(source, op))).copy(typeAsc = None)

    val bodies = module.members.flatMap {
      case b: Bnd => List(b.value)
      case i: ProtocolInstance => i.members.map(_.binding.value)
      case _ => Nil
    }
    val sizes = bodies.flatMap { body =>
      TermTraversal.collect(body) {
        case sequence: Sequence if sequence.elements.nonEmpty => sequence.elements.size
      }
    }.distinct

    val literals = sizes.map { size =>
      val inputs = List.tabulate(size)(i => parameter(s"item$i", variable, consuming = true))
      declaration(ArrayOp.Literal, inputs, array)
    }

    def receiver = parameter("xs", array)
    def read     = List(receiver, parameter("i", int))
    def write    = read :+ parameter("value", variable, consuming = true)
    val callback = TypeFn(source, NonEmptyList.one(int), variable)

    // The initializer forces the by-name argument once per slot, including for Unit elements.
    val value = parameter("value", variable, consuming = true).copy(evaluation = Evaluation.ByName)
    val initializer =
      Lambda(source, List(parameter("i", int)), Expr(source, List(Ref(source, "value"))), Nil)
    val constructor = binding(
      BindingMeta(BindingKind.Function, CallableArity.Binary, byNameConstructor, byNameConstructor),
      List(parameter("size", int), value),
      array,
      List(reference(ArrayOp.Init, source), Ref(source, "size"), initializer)
    ).copy(typeAsc = None)

    List(
      constructor,
      declaration(ArrayOp.Get, read, variable),
      declaration(ArrayOp.UnsafeGet, read, variable),
      declaration(ArrayOp.Set, write, unit),
      declaration(ArrayOp.UnsafeSet, write, unit),
      declaration(ArrayOp.Length, List(receiver), int),
      declaration(ArrayOp.Empty, Nil, array),
      declaration(ArrayOp.Init, List(parameter("size", int), parameter("init", callback)), array)
    ) ++ literals

  /** Lowers [] to `array_empty ()`. A nonempty literal calls the constructor for its arity with one
    * consuming argument per element in source order. Both forms retain the type annotation.
    */
  def literal(value: Sequence): App =
    val origin = value.source
    val call = value.elements match
      case Nil =>
        val arg = Expr(origin.derived, List(LiteralUnit(origin.derived, unit.some)))
        App(origin, reference(ArrayOp.Empty, origin), arg)
      case first :: rest =>
        val function = reference(ArrayOp.Literal, origin, value.elements.size)
        rest.foldLeft(App(origin, function, first))((fn, arg) => App(origin, fn, arg))
    call.copy(typeAsc = value.typeAsc)

  /** Lower a dotted read or write while retaining operand order and the source annotation. */
  def indexed(value: Indexed): App =
    val origin = value.source
    val op: DeclaredOp = (value.unchecked, value.replacement.isDefined) match
      case (false, false) => ArrayOp.Get
      case (false, true) => ArrayOp.Set
      case (true, false) => ArrayOp.UnsafeGet
      case (true, true) => ArrayOp.UnsafeSet
    val receiver = Expr(value.receiver.source, List(value.receiver))
    val call     = App(origin, App(origin, reference(op, origin), receiver), value.index)
    value.replacement.fold(call)(arg => App(origin, call, arg)).copy(typeAsc = value.typeAsc)
