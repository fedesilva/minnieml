package mml.mmlclib.ast

import cats.data.NonEmptyList
import cats.syntax.all.*
import mml.mmlclib.errors.DiagnosticId

enum MemEffect derives CanEqual:
  case Alloc // returns newly allocated memory, caller owns
  case Static // returns pointer to static/existing memory

sealed trait Term extends AstNode, Typeable, FromSource:
  /** Since Term has no shared copy method, dispatches to each concrete subtype's copy so the
    * generic parser can attach an ascription without knowing which kind of term it parsed.
    * ParseTermError, DataConstructor, and Destruction are returned unchanged.
    */
  def withTypeAsc(t: Type): Term = this match
    case x: Expr => x.copy(typeAsc = Some(t))
    case x: Cond => x.copy(typeAsc = Some(t))
    case x: App => x.copy(typeAsc = Some(t))
    case x: FnTypeApp => x.copy(typeAsc = Some(t))
    case x: YieldOwnership => x.copy(typeAsc = Some(t))
    case x: BindOwnership => x.copy(typeAsc = Some(t))
    case x: Lambda => x.copy(typeAsc = Some(t))
    case x: TermGroup => x.copy(typeAsc = Some(t))
    case x: Indexed => x.copy(typeAsc = Some(t))
    case x: Sequence => x.copy(typeAsc = Some(t))
    case x: IntrinsicImpl => x.copy(typeAsc = Some(t))
    case x: Tuple => x.copy(typeAsc = Some(t))
    case x: Ref => x.copy(typeAsc = Some(t))
    case x: Placeholder => x.copy(typeAsc = Some(t))
    case x: Hole => x.copy(typeAsc = Some(t))
    case x: LiteralValue => x.withTypes(typeSpec = x.typeSpec, typeAsc = t.some)
    case x: NativeImpl => x.copy(typeAsc = Some(t))
    case x: InvalidExpression => x.copy(typeAsc = Some(t))
    case _: ParseTermError => this
    case _: DataConstructor => this
    case _: Destruction => this

/** Recovered syntax failure. Ingest attaches its primary occurrence ID in `causes`; an empty vector
  * means the failure has not been attributed to a diagnostic.
  */
case class ParseTermError(
  source:     SourceOrigin,
  reason:     SyntaxError,
  failedCode: Option[String],
  causes:     Vector[DiagnosticId] = Vector.empty
) extends Term,
      Error:
  final val typeSpec: Option[Type] = None
  final val typeAsc:  Option[Type] = None

object ParseTermError:
  def apply(span: SrcSpan, reason: SyntaxError, failedCode: Option[String]): ParseTermError =
    new ParseTermError(SourceOrigin.Loc(span), reason, failedCode)

case class Expr(
  source:   SourceOrigin,
  terms:    List[Term],
  typeAsc:  Option[Type] = None,
  typeSpec: Option[Type] = None
) extends Term

case class Cond(
  source:   SourceOrigin,
  cond:     Expr,
  ifTrue:   Expr,
  ifFalse:  Expr,
  typeSpec: Option[Type] = None,
  typeAsc:  Option[Type] = None
) extends Term

/** Terms permitted in an application's callee position. */
type Callee = Ref | App | Lambda

/** An application retains source annotations on its callee separately from its result. In
  * `((make x): (Int -> Int)) y`, the outer application stores `Int -> Int` in calleeAscriptions.
  * Nested annotations remain in source order, from innermost to outermost. They constrain the
  * existing application spine without introducing evaluation steps or inferred type state.
  */
case class App(
  source:            SourceOrigin,
  fn:                Callee,
  arg:               Expr,
  typeAsc:           Option[Type] = None,
  typeSpec:          Option[Type] = None,
  calleeAscriptions: List[Type]   = Nil
) extends Term:
  /** Written annotations on the callee and the result can extend beyond the application span. */
  def writtenAscriptions: List[Type] = calleeAscriptions ++ typeAsc.toList

object App:
  def apply(
    span:     SrcSpan,
    fn:       Callee,
    arg:      Expr,
    typeAsc:  Option[Type],
    typeSpec: Option[Type]
  ): App =
    new App(SourceOrigin.Loc(span), fn, arg, typeAsc, typeSpec)

  def apply(
    span: SrcSpan,
    fn:   Callee,
    arg:  Expr
  ): App =
    new App(SourceOrigin.Loc(span), fn, arg, None, None)

/** Retains a callable and ordered candidate type arguments without invoking it. A syntactically
  * certain argument, such as `'T`, can be followed by an ambiguous name: in `f 'T Person`, `Person`
  * remains in args until semantic analysis chooses its type or constructor interpretation. An
  * entirely ambiguous sequence such as `f Person` retains ordinary reference/group syntax.
  */
case class FnTypeApp(
  source:   SourceOrigin,
  fn:       Term,
  args:     List[Type],
  typeAsc:  Option[Type] = None,
  typeSpec: Option[Type] = None
) extends Term

/** Supplies a value and its cleanup witness within an ownership binding's initializer. */
case class YieldOwnership(
  source:   SourceOrigin,
  value:    Expr,
  owns:     Expr,
  typeSpec: Option[Type] = None,
  typeAsc:  Option[Type] = None
) extends Term

/** Keeps one continuation while binding a scoped value and its Boolean cleanup witness. */
case class BindOwnership(
  source:       SourceOrigin,
  valueParam:   FnParam,
  witnessParam: FnParam,
  initializer:  Expr,
  body:         Expr,
  typeSpec:     Option[Type] = None,
  typeAsc:      Option[Type] = None
) extends Term

enum Capture:
  case CapturedRef(override val ref: Ref)
  case BorrowedRef(override val ref: Ref)
  case CapturedLiteral(override val ref: Ref, cloneFnId: String)
  case CapturedConditional(override val ref: Ref, witness: Ref, cloneFnId: String)

  case OwnedClosure(override val ref: Ref, targetId: String)

  def ref: Ref

/** A lambda's lexical role, optimization flags, and captured-storage obligations.
  *
  * @param forwardsCall
  *   Marks a generated lambda whose body only passes its captures and parameters to another
  *   function. It may return or hold a borrowed array element. The borrow is checked where the
  *   lambda is invoked.
  * @param borrowedCaptures
  *   IDs of captures whose storage remains owned elsewhere.
  * @param isBindingScope
  *   Parser-lowered local binding or statement continuation. These wrappers introduce no type
  *   parameters; cached local-function annotations retain the initializer's own binders.
  * @param templateId
  *   Source binding ID of the generic declaration instantiated by this lambda.
  * @param retainedCaptures
  *   IDs of temporary callee bindings retained by a partial application. Ownership analysis
  *   classifies them in their lexical scope, updates borrowedCaptures, and clears this pending set.
  */
case class LambdaMeta(
  forwardsCall:          Boolean         = false,
  isPartialApplication:  Boolean         = false,
  isTailRecursive:       Boolean         = false,
  envLayoutId:           Option[String]  = None,
  transferredCaptures:   Set[String]     = Set.empty,
  borrowedCaptures:      Set[String]     = Set.empty,
  retainedCaptures:      Set[String]     = Set.empty,
  environmentParam:      Option[FnParam] = None,
  isInvocationParameter: Boolean         = false,
  isBindingScope:        Boolean         = false,
  templateId:            Option[String]  = None
)

/** A callable's parameters, body, captures, and generic requirements. Type resolution collects
  * typeParams from signature annotations, excluding variables bound by enclosing functions. Each
  * variable appears once, ordered by first appearance through parameter types and then the result.
  * Parsing leaves this list empty, which does not establish monomorphism.
  */
case class Lambda(
  source:      SourceOrigin,
  params:      List[FnParam],
  body:        Expr,
  captures:    List[Capture],
  typeSpec:    Option[Type]                  = None,
  typeAsc:     Option[Type]                  = None,
  meta:        Option[LambdaMeta]            = None,
  isMove:      Boolean                       = false,
  typeParams:  List[TypeVariable]            = Nil,
  constraints: List[TypeVariableConstraints] = Nil
) extends Term:

  /** A fully applied source parameter retains its borrowing contract in an immediate scope. */
  def borrowsArgument: Boolean =
    meta.exists(_.isInvocationParameter) && params.headOption.exists(!_.consuming)

object Lambda:
  def apply(
    span:     SrcSpan,
    params:   List[FnParam],
    body:     Expr,
    captures: List[Capture],
    typeSpec: Option[Type],
    typeAsc:  Option[Type],
    meta:     Option[LambdaMeta],
    isMove:   Boolean
  ): Lambda =
    new Lambda(SourceOrigin.Loc(span), params, body, captures, typeSpec, typeAsc, meta, isMove)

  def apply(
    span:     SrcSpan,
    params:   List[FnParam],
    body:     Expr,
    captures: List[Capture],
    typeSpec: Option[Type],
    typeAsc:  Option[Type]
  ): Lambda =
    new Lambda(SourceOrigin.Loc(span), params, body, captures, typeSpec, typeAsc)

  def apply(
    span:     SrcSpan,
    params:   List[FnParam],
    body:     Expr,
    captures: List[Capture]
  ): Lambda =
    new Lambda(SourceOrigin.Loc(span), params, body, captures)

case class TermGroup(
  source:  SourceOrigin,
  inner:   Expr,
  typeAsc: Option[Type] = None
) extends Term:
  def typeSpec: Option[Type] = inner.typeSpec

case class Tuple(
  source:   SourceOrigin,
  elements: NonEmptyList[Expr],
  typeAsc:  Option[Type] = None,
  typeSpec: Option[Type] = None
) extends Term

/** One possible split of an overloaded call's leading type names. The candidates accept the first
  * `size` names as types. `constructors` holds the values between this prefix and the longest
  * viable prefix. Values after the longest prefix are ordinary operands shared by every reading.
  */
case class ExplicitArgumentPrefix(size: Int, candidateIds: List[String], constructors: List[Ref])

/** Points to a declaration. Explicit type arguments select a generic use without invoking it;
  * typeArgs retains the checked substitution in declaration order. protocolType identifies the
  * constrained receiver of an abstract protocol operation. sourceId retains the written declaration
  * identity when specialization redirects resolvedId to a concrete implementation or parameter.
  * argumentPrefixes retains alternative splits until type checking selects one.
  */
case class Ref(
  source:           SourceOrigin,
  name:             String,
  typeAsc:          Option[Type]                 = None,
  typeSpec:         Option[Type]                 = None,
  resolvedId:       Option[String]               = None,
  candidateIds:     List[String]                 = Nil,
  qualifier:        Option[Term]                 = None,
  explicitTypeArgs: Option[List[Type]]           = None,
  typeArgs:         List[Type]                   = Nil,
  protocolType:     Option[Type]                 = None,
  sourceId:         Option[String]               = None,
  argumentPrefixes: List[ExplicitArgumentPrefix] = Nil
) extends Term,
      FromSource

/** The `_` symbol */
case class Placeholder(
  source:   SourceOrigin,
  typeSpec: Option[Type],
  typeAsc:  Option[Type] = None
) extends Term,
      FromSource

case class Hole(
  source:   SourceOrigin,
  typeAsc:  Option[Type] = None,
  typeSpec: Option[Type] = None
) extends Term,
      FromSource

// **Literals**

sealed trait LiteralValue extends Term, FromSource:

  /** Returns this literal with the given computed type and ascription, keeping its value and
    * source.
    */
  def withTypes(typeSpec: Option[Type], typeAsc: Option[Type]): LiteralValue = this match
    case value: LiteralInt => value.copy(typeSpec = typeSpec, typeAsc = typeAsc)
    case value: LiteralString => value.copy(typeSpec = typeSpec, typeAsc = typeAsc)
    case value: LiteralBool => value.copy(typeSpec = typeSpec, typeAsc = typeAsc)
    case value: LiteralUnit => value.copy(typeSpec = typeSpec, typeAsc = typeAsc)
    case value: LiteralFloat => value.copy(typeSpec = typeSpec, typeAsc = typeAsc)
    case value: LiteralDouble => value.copy(typeSpec = typeSpec, typeAsc = typeAsc)

/** Retains the magnitude of Int32.MinValue until type checking selects concrete Int negation. */
case class LiteralInt(
  source:   SourceOrigin,
  value:    Long,
  typeSpec: Option[Type],
  typeAsc:  Option[Type] = None
) extends LiteralValue

object LiteralInt:
  def apply(span: SrcSpan, value: Long): LiteralInt =
    new LiteralInt(
      SourceOrigin.Loc(span),
      value,
      Some(TypeRef(SourceOrigin.Loc(span), "Int")),
      None
    )

  def unapply(lit: LiteralInt): Option[(SourceOrigin, Long)] =
    Some((lit.source, lit.value))

case class LiteralString(
  source:   SourceOrigin,
  value:    String,
  typeSpec: Option[Type],
  typeAsc:  Option[Type] = None
) extends LiteralValue

object LiteralString:
  def apply(span: SrcSpan, value: String): LiteralString =
    new LiteralString(
      SourceOrigin.Loc(span),
      value,
      Some(TypeRef(SourceOrigin.Loc(span), "String")),
      None
    )

  def unapply(lit: LiteralString): Option[(SourceOrigin, String)] =
    Some((lit.source, lit.value))

case class LiteralBool(
  source:   SourceOrigin,
  value:    Boolean,
  typeSpec: Option[Type],
  typeAsc:  Option[Type] = None
) extends LiteralValue

object LiteralBool:
  def apply(span: SrcSpan, value: Boolean): LiteralBool =
    new LiteralBool(
      SourceOrigin.Loc(span),
      value,
      Some(TypeRef(SourceOrigin.Loc(span), "Bool")),
      None
    )

  def unapply(lit: LiteralBool): Option[(SourceOrigin, Boolean)] =
    Some((lit.source, lit.value))

case class LiteralUnit(
  source:   SourceOrigin,
  typeSpec: Option[Type],
  typeAsc:  Option[Type] = None
) extends LiteralValue

object LiteralUnit:
  def apply(span: SrcSpan): LiteralUnit =
    new LiteralUnit(SourceOrigin.Loc(span), Some(TypeRef(SourceOrigin.Loc(span), "Unit")), None)

  def unapply(lit: LiteralUnit): Option[SourceOrigin] =
    Some(lit.source)

case class LiteralFloat(
  source:   SourceOrigin,
  value:    Float,
  typeSpec: Option[Type],
  typeAsc:  Option[Type] = None
) extends LiteralValue

object LiteralFloat:
  def apply(span: SrcSpan, value: Float): LiteralFloat =
    new LiteralFloat(
      SourceOrigin.Loc(span),
      value,
      Some(TypeRef(SourceOrigin.Loc(span), "Float")),
      None
    )

  def unapply(lit: LiteralFloat): Option[(SourceOrigin, Float)] =
    Some((lit.source, lit.value))

case class LiteralDouble(
  source:   SourceOrigin,
  value:    Double,
  typeSpec: Option[Type],
  typeAsc:  Option[Type] = none
) extends LiteralValue

object LiteralDouble:
  def apply(span: SrcSpan, value: Double): LiteralDouble =
    new LiteralDouble(
      SourceOrigin.Loc(span),
      value,
      TypeRef(SourceOrigin.Loc(span), "Double").some,
      none
    )

  def unapply(lit: LiteralDouble): Option[(SourceOrigin, Double)] =
    (lit.source, lit.value).some

/** Marks the body of a function as a data type constructor The codegen will use the return type to
  * find the datatype fields. The typechecker will have to match the arguments types with the fields
  * of the struct. The parser creates both the data type and the constructor.
  */
case class DataConstructor(
  source:   SourceOrigin,
  typeSpec: Option[Type] = None
) extends Term:
  val typeAsc: Option[Type] = None

/** Compiler-internal destruction operations have explicit operands and return Unit. */
sealed trait Destruction extends Term:
  def operand: Expr
  val typeAsc: Option[Type] = None

case class DestroyClosure(
  source:   SourceOrigin,
  operand:  Expr,
  targetId: String,
  typeSpec: Option[Type]
) extends Destruction

enum FieldCleanup:
  case Value(override val fieldId: String, override val targetId: String)
  case Closure(override val fieldId: String, override val targetId: String)

  def fieldId:  String
  def targetId: String

case class DestroyClosureEnvironment(
  source:         SourceOrigin,
  operand:        Expr,
  layoutId:       String,
  fields:         List[FieldCleanup],
  typeSpec:       Option[Type],
  borrowedFields: Set[String] = Set.empty
) extends Destruction

/** Payload ownership leaves the environment; its destructor releases only the raw allocation. */
case class DisarmClosureEnvironment(
  source:   SourceOrigin,
  operand:  Expr,
  targetId: String,
  typeSpec: Option[Type]
) extends Destruction

case class DispatchClosureDestructor(
  source:   SourceOrigin,
  operand:  Expr,
  typeSpec: Option[Type]
) extends Destruction

/** A dotted index selects one element, or replaces it when a value follows the equals sign. */
final case class Indexed(
  source:      SourceOrigin,
  receiver:    Term,
  index:       Expr,
  replacement: Option[Expr],
  unchecked:   Boolean,
  typeSpec:    Option[Type] = None,
  typeAsc:     Option[Type] = None
) extends Term

/** A bracketed literal retains its element expressions in evaluation order. */
final case class Sequence(
  source:   SourceOrigin,
  elements: List[Expr],
  typeSpec: Option[Type] = None,
  typeAsc:  Option[Type] = None
) extends Term

/** The array operation that an IntrinsicImpl body performs. */
enum ArrayOp derives CanEqual:
  case Get, UnsafeGet, Set, UnsafeSet, Length, Empty, Init, Literal, Destroy, Clone

  def readsElement:      Boolean = this == Get || this == UnsafeGet
  def writesElement:     Boolean = this == Set || this == UnsafeSet
  def returnsOwnedArray: Boolean = this == Empty || this == Init || this == Literal || this == Clone

/** The body of an array function that the compiler supplies. ArrayMemory sets elementHelper to the
  * binding ID of the element's Clone member for array cloning, or of its destructor for replacement
  * and array destruction. The ID is absent for every other operation, and when the element needs no
  * such call.
  */
final case class IntrinsicImpl(
  source:        SourceOrigin,
  operation:     ArrayOp,
  elementHelper: Option[String] = None,
  typeSpec:      Option[Type]   = None,
  typeAsc:       Option[Type]   = None
) extends Term

case class NativeImpl(
  source:       SourceOrigin,
  typeSpec:     Option[Type]      = None,
  typeAsc:      Option[Type]      = None,
  nativeTpl:    Option[String]    = None,
  memEffect:    Option[MemEffect] = None,
  nativeSymbol: Option[String]    = None
) extends Native,
      Term:

  /** Source annotation identifying this implementation in compiler displays. */
  def annotationName: String = if nativeTpl.isDefined then "@metal:tpl" else "@metal:ffi"

/** Represents an expression that could not be resolved or is otherwise invalid. Preserves the
  * original expression for debugging and error reporting. `causes` contains the complete primary
  * roots of this failed result; empty means unattributed. Partial editor types do not change that
  * evidence or establish value availability.
  */
case class InvalidExpression(
  source:       SourceOrigin,
  originalExpr: Expr,
  typeSpec:     Option[Type]         = None,
  typeAsc:      Option[Type]         = None,
  causes:       Vector[DiagnosticId] = Vector.empty
) extends Term,
      InvalidNode,
      FromSource
