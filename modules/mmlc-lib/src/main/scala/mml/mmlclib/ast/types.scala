package mml.mmlclib.ast

import cats.data.NonEmptyList
import mml.mmlclib.errors.DiagnosticId

// **Type Specifications**
sealed trait Type extends AstNode, FromSource

sealed trait ResolvableType extends Resolvable

// type ResolvableType = TypeAlias | TypeDef

/** References a type by name */
case class TypeRef(
  source:       SourceOrigin,
  name:         String,
  resolvedId:   Option[String] = None,
  candidateIds: List[String]   = Nil
) extends Type

sealed trait NativeType extends Type, Native:
  def memEffect: Option[MemEffect]
  def freeFn:    Option[String]

case class NativePrimitive(
  source:    SourceOrigin,
  llvmType:  String,
  memEffect: Option[MemEffect] = None,
  freeFn:    Option[String]    = None
) extends NativeType

case class NativePointer(
  source:    SourceOrigin,
  llvmType:  String,
  memEffect: Option[MemEffect] = None,
  freeFn:    Option[String]    = None
) extends NativeType

// TODO: make this use Field
case class NativeStruct(
  source:    SourceOrigin,
  fields:    List[(String, Type)],
  memEffect: Option[MemEffect] = None,
  freeFn:    Option[String]    = None
) extends NativeType

/** A fixed-length, mutable array with invariant element type. */
final case class TypeArray(source: SourceOrigin, element: Type) extends Type

/** A type application, ie:  `List Int, Map String Int` */
case class TypeApplication(
  source: SourceOrigin,
  base:   Type,
  args:   List[Type]
) extends Type

/** A function signature input pairs its value type with its evaluation mode. */
case class ParameterType(tpe: Type, evaluation: Evaluation = Evaluation.Eager)

/** A callable signature pairs each input with its evaluation mode. Only inputs carry a mode. */
case class TypeFn(
  source:     SourceOrigin,
  parameters: NonEmptyList[ParameterType],
  returnType: Type
) extends Type:

  /** Projects the input value types in declaration order, omitting evaluation modes. */
  val paramTypes: NonEmptyList[Type] = parameters.map(_.tpe)

  /** Equal arity and evaluation mode at each position, independent of the input types. */
  def sameInputModes(other: TypeFn): Boolean =
    parameters.toList.map(_.evaluation) == other.parameters.toList.map(_.evaluation)

  /** The unsupplied inputs, with their original modes. Full application leaves no signature. */
  def residual(supplied: Int): Option[TypeFn] =
    NonEmptyList.fromList(parameters.toList.drop(supplied)).map(rest => copy(parameters = rest))

object TypeFn:

  /** Constructs a signature whose inputs are all eager. */
  @scala.annotation.targetName("eager")
  def apply(source: SourceOrigin, paramTypes: NonEmptyList[Type], returnType: Type): TypeFn =
    TypeFn(source, paramTypes.map(ParameterType(_)), returnType)

  /** A single-parameter signature preserves the declaration's mode even without an annotation. */
  def unary(source: SourceOrigin, param: FnParam, input: Type, result: Type): TypeFn =
    TypeFn(source, NonEmptyList.one(ParameterType(input, param.evaluation)), result)

  /** Builds a signature with the supplied input modes. An empty list becomes one eager Unit. */
  def fromInputs(
    source: SourceOrigin,
    inputs: List[ParameterType],
    result: Type,
    unit:   => Type
  ): TypeFn =
    val parameters = NonEmptyList.fromList(inputs).getOrElse(NonEmptyList.one(ParameterType(unit)))
    TypeFn(source, parameters, result)

  /** Builds a signature from the chosen input types, failing if any are missing. Nullary functions
    * take one implicit eager Unit.
    */
  def fromParams(
    source: SourceOrigin,
    params: List[FnParam],
    result: Type,
    unit:   => Type
  )(inputType: FnParam => Option[Type]): Option[TypeFn] =
    import cats.syntax.all.*
    params
      .traverse(p => inputType(p).map(ParameterType(_, p.evaluation)))
      .map: inputs =>
        fromInputs(source, inputs, result, unit)

/** A tuple type: `(1, "uno") : (Int, String)` */
case class TypeTuple(
  source:   SourceOrigin,
  elements: List[Type]
) extends Type

/** Structural type `{ name: String, age: Int }` Can't be instanced. It's just an interface like.
  * Open row, tbd row field
  */
case class TypeOpenRecord(
  source: SourceOrigin,
  fields: List[(String, Type)]
) extends Type

/** Closed, nominal record */
case class TypeStruct(
  source:     SourceOrigin,
  docComment: Option[DocComment],
  visibility: Visibility,
  nameNode:   Name,
  fields:     Vector[Field],
  id:         Option[String] = None
) extends Type,
      ResolvableType,
      Decl

case class Field(
  source:   SourceOrigin,
  nameNode: Name,
  typeSpec: Type,
  id:       Option[String] = None
) extends FromSource,
      Resolvable

/** Refine types with a predicate `Int {i => i < 100 && i > 0 }` */
case class TypeRefinement(
  source: SourceOrigin,
  id:     Option[String],
  expr:   Expr
) extends Type

/** Union types  `Int | None | Something | Other` */
case class Union(
  source: SourceOrigin,
  types:  List[Type]
) extends Type

/** Intersection Types `Readable & Writable` */
case class Intersection(
  source: SourceOrigin,
  types:  List[Type]
) extends Type

/** The Unit type. */
case class TypeUnit(
  source: SourceOrigin
) extends Type

/** A grouping of types, mostly for disambiguation: `Map String (List Int)` */
case class TypeGroup(
  source: SourceOrigin,
  types:  List[Type]
) extends Type

/** A type variable (like 'T, 'R in the type system) */
case class TypeVariable(
  source:     SourceOrigin,
  name:       String, // "'T", "'R", "'A", etc.
  resolvedId: Option[String] = None
) extends Type

/** A requirement that a type must satisfy, represented by a protocol reference. */
type TypeConstraint = ProtocolRef

/** Constraints attached to one variable by a where entry; every constraint must hold. Constraint
  * entries do not introduce binders. Type resolution links each variable to its lexical binder.
  * Failed resolution retains diagnostic roots for declarations that depend on these requirements.
  */
case class TypeVariableConstraints(
  source:      SourceOrigin,
  variable:    TypeVariable,
  constraints: List[TypeConstraint],
  causes:      Vector[DiagnosticId] = Vector.empty
) extends FromSource

/** A type scheme: ∀'T 'R 'A. Type
  *
  * This represents both polymorphic and monomorphic types uniformly.
  *
  * Examples:
  *   - ∀'T. 'T → 'T (identity function)
  *   - ∀'A 'B. 'A → 'B → 'A (const function)
  *   - Int → Int (monomorphic, vars = Nil)
  */
case class TypeScheme(
  source:   SourceOrigin,
  vars:     List[TypeVariable], // Quantified variables in first-appearance order
  bodyType: Type // The actual type with variables
) extends Type

/** A type definition, which is a new named type, as opposed to a type alias. */
case class TypeDef(
  visibility: Visibility         = Visibility.Protected,
  source:     SourceOrigin,
  nameNode:   Name,
  typeSpec:   Option[Type],
  docComment: Option[DocComment] = None,
  typeAsc:    Option[Type]       = None,
  id:         Option[String]     = None
) extends Decl,
      ResolvableType,
      Typeable

/** A type alias, which is a new name for an existing type, NOT a new type */
case class TypeAlias(
  visibility: Visibility         = Visibility.Protected,
  source:     SourceOrigin,
  nameNode:   Name,
  typeRef:    Type,
  typeSpec:   Option[Type]       = None,
  typeAsc:    Option[Type]       = None,
  docComment: Option[DocComment] = None,
  id:         Option[String]     = None
) extends Decl,
      ResolvableType,
      Typeable

/** Recovered malformed type syntax. Ingest attaches the primary diagnostic for this occurrence. */
case class ParseTypeError(
  source:     SourceOrigin,
  reason:     SyntaxError,
  failedCode: Option[String],
  causes:     Vector[DiagnosticId] = Vector.empty
) extends Type,
      Error

object ParseTypeError:
  def apply(span: SrcSpan, reason: SyntaxError, failedCode: Option[String]): ParseTypeError =
    new ParseTypeError(SourceOrigin.Loc(span), reason, failedCode)

/** A failed type lookup retains its written reference and the diagnostics that explain it. */
sealed trait TypeResolutionError extends Type, InvalidNode:
  def originalType: TypeRef
  def causes:       Vector[DiagnosticId]

/** No type declaration matches the written reference. */
case class UndefinedTypeError(
  source:       SourceOrigin,
  originalType: TypeRef,
  causes:       Vector[DiagnosticId] = Vector.empty
) extends TypeResolutionError

/** An alias refers to itself through an array element type. */
case class RecursiveArrayAliasError(
  source:       SourceOrigin,
  originalType: TypeRef,
  causes:       Vector[DiagnosticId]
) extends TypeResolutionError

/** More than one declaration matches the written reference. */
case class AmbiguousTypeError(
  source:       SourceOrigin,
  originalType: TypeRef,
  candidates:   List[ResolvableType],
  causes:       Vector[DiagnosticId] = Vector.empty
) extends TypeResolutionError
