package mml.mmlclib.ast

import cats.syntax.all.*

import scala.Conversion

/* Represents a point in the source code, with a line, column number and the char index.
 */
final case class SrcPoint(
  line:  Int,
  col:   Int,
  index: Int
)

/* Represents a span of source code, with a start and end point.
 */
final case class SrcSpan(
  start: SrcPoint,
  end:   SrcPoint
)

trait AstNode derives CanEqual

/** A name with its source position. Used on named declarations so the LSP can get the precise
  * position of the identifier without guessing from keyword offsets.
  */
case class Name(
  value:  String,
  source: SourceOrigin
) extends AstNode,
      FromSource

object Name:
  def apply(span: SrcSpan, value: String): Name =
    new Name(value, SourceOrigin.Loc(span))

  def synth(value: String): Name =
    Name(value, SourceOrigin.Synth)

trait Typeable extends AstNode {

  /** This is the computed type */
  def typeSpec: Option[Type]

  /** This is the type the user declares. */
  def typeAsc: Option[Type]
}

trait FromSource extends AstNode {
  def source:        SourceOrigin
  final def spanOpt: Option[SrcSpan] = source.spanOpt
}

/** Written nodes and generated nodes can share a diagnostic span without sharing token identity. */
enum SourceOrigin derives CanEqual:
  case Loc(span: SrcSpan)
  case Derived(span: SrcSpan)
  case Synth

  def spanOpt: Option[SrcSpan] = this match
    case Loc(s) => Some(s)
    case Derived(s) => Some(s)
    case Synth => None

  def isFromSource: Boolean = this match
    case Loc(_) => true
    case Synth | Derived(_) => false

  /** Preserve the diagnostic origin of a replacement without presenting it as written syntax. */
  def derived: SourceOrigin = spanOpt.fold[SourceOrigin](Synth)(Derived(_))

object SourceOrigin:
  given Conversion[SrcSpan, SourceOrigin] with
    def apply(span: SrcSpan): SourceOrigin = Loc(span)

/** Visibility control shared by modules and members.
  *
  *   - `pub`: Importable and referenceable from any module.
  *   - `prot`: Visible to the current module, sibling modules, and nested modules; external access
  *     requires import or fully qualified names.
  *   - `priv`: Confined to the defining module (sibling modules can refer without import but it is
  *     not exportable).
  */
enum Visibility derives CanEqual:
  // Everyone
  case Public
  // Visible to the module, its siblings, and nested modules
  case Protected
  // Inside the module that contains the member
  case Private

/** Represents a top level member of a module. */
trait Member extends AstNode

/** Stable IDs for module declarations. Standard type definitions and aliases have distinct kinds,
  * even when both names resolve to the same type.
  */
object DeclarationIds:
  def declaration(moduleName: String, name: String, kind: String = "bnd"): String =
    s"$moduleName::$kind::$name"

  def standardBinding(name: String): String = declaration("stdlib", name)

  def standardTypeDefinition(name: String): String = declaration("stdlib", name, "typedef")

trait Resolvable extends AstNode:
  def nameNode: Name
  def name:     String = nameNode.value
  def id:       Option[String]

case class DocComment(
  source: SourceOrigin,
  text:   String
) extends AstNode,
      FromSource

object DocComment:
  def apply(span: SrcSpan, text: String): DocComment =
    new DocComment(SourceOrigin.Loc(span), text)

/** A declaration with source information and a stable identity. Named declarations also implement
  * Resolvable; declarations with type annotations implement Typeable.
  */
trait Decl extends Member, FromSource:
  def docComment: Option[DocComment]
  def id:         Option[String]

/** A parameter declares whether it expects an eager value or an expression evaluated on demand. */
enum Evaluation derives CanEqual:
  case Eager, ByName

  /** Source marker, including the space before the name or type. */
  def prefix: String = this match
    case Eager => ""
    case ByName => "=> "

/** A declared input. `=>` controls evaluation and `~` transfers ownership of the input value. A
  * misplaced marker has its own diagnostic so the written type can still be resolved.
  */
case class FnParam(
  source:      SourceOrigin,
  nameNode:    Name,
  typeSpec:    Option[Type]           = None,
  typeAsc:     Option[Type]           = None,
  docComment:  Option[DocComment]     = None,
  id:          Option[String]         = None,
  consuming:   Boolean                = false,
  evaluation:  Evaluation             = Evaluation.Eager,
  markerError: Option[ParseTypeError] = None
) extends AstNode,
      FromSource,
      Typeable,
      Resolvable

enum Associativity derives CanEqual:
  case Left
  case Right

// --- Binding Metadata for unified callable representation ---

enum CallableArity derives CanEqual:
  case Nullary
  case Unary
  case Binary
  case Nary(paramCount: Int)

object CallableArity:

  def fromParameterCount(count: Int): CallableArity = count match
    case 0 => CallableArity.Nullary
    case 1 => CallableArity.Unary
    case 2 => CallableArity.Binary
    case n => CallableArity.Nary(n)

enum BindingOrigin derives CanEqual:
  case Function
  case Operator
  case Destructor
  case Constructor

object Precedence:
  val MaxUser:  Int = 100
  val Function: Int = 101

/** Written operator declarations share defaults; instance omissions inherit their signature. */
object OperatorDefaults:

  val precedence: Int = 50

  def associativity(parameterCount: Int): Associativity =
    if parameterCount == 1 then Associativity.Right else Associativity.Left

object OpMangling:
  private val opCharNames = Map(
    '=' -> "eq",
    '!' -> "bang",
    '#' -> "hash",
    '$' -> "dollar",
    '%' -> "percent",
    '^' -> "caret",
    '&' -> "amp",
    '*' -> "star",
    '+' -> "plus",
    '<' -> "lt",
    '>' -> "gt",
    '?' -> "quest",
    '/' -> "slash",
    '\\' -> "bslash",
    '|' -> "pipe",
    '-' -> "minus",
    '.' -> "dot",
    '~' -> "tilde"
  )

  def mangleOp(op: String, arity: Int): String =
    val translated =
      if op.forall(c => c.isLetterOrDigit || c == '_') then op
      else op.map(c => opCharNames.getOrElse(c, c.toString)).mkString("_")
    s"op.$translated.$arity"

/** Callable category; operator grouping is complete at construction. */
enum BindingKind derives CanEqual:

  case Function
  case Constructor
  case Destructor
  case Operator(
    precedence:    Int           = OperatorDefaults.precedence,
    associativity: Associativity = Associativity.Left
  )

/** Callable identity and concrete grouping attributes. */
final case class BindingMeta(
  kind:         BindingKind,
  arity:        CallableArity,
  originalName: String,
  mangledName:  String,
  inlineHint:   Boolean = false
):

  /** Source declaration category used by name lookup and protocol matching. */
  def origin: BindingOrigin = kind match
    case BindingKind.Function => BindingOrigin.Function
    case BindingKind.Constructor => BindingOrigin.Constructor
    case BindingKind.Destructor => BindingOrigin.Destructor
    case _: BindingKind.Operator => BindingOrigin.Operator

  /** Operator precedence, or ordinary function application precedence for other callables. */
  def precedence: Int = kind match
    case operator: BindingKind.Operator => operator.precedence
    case _ => Precedence.Function

  /** Grouping direction for operators; other callable categories have no associativity. */
  def associativity: Option[Associativity] = kind match
    case operator: BindingKind.Operator => operator.associativity.some
    case _ => none

/** Marker trait for nodes that represent invalid/error constructs. These nodes allow the compiler
  * to continue processing even when errors are encountered, enabling better LSP support and partial
  * compilation.
  */
trait InvalidNode extends AstNode

trait Error extends InvalidNode, FromSource:
  def reason:     SyntaxError
  def failedCode: Option[String]
