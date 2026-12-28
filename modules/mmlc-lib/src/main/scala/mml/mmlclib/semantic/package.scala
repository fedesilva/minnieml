package mml.mmlclib.semantic

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.errors.CompilationError

/** Type after one argument is consumed. A residual callable uses the supplied source location; a
  * fully applied callable preserves its declared return type and location.
  */
private[semantic] def remainingCallableType(function: TypeFn, source: SourceOrigin): Type =
  function.residual(1).fold(function.returnType)(_.copy(source = source))

enum UnresolvableTypeContext derives CanEqual:
  case NamedValue(name: String)
  case Argument
  case Function

enum TypeError extends CompilationError:
  // Function and Operator Definition Errors
  case MissingParameterType(param: FnParam, decl: Decl & Resolvable, phase: String)
  case MissingReturnType(decl: Decl & Resolvable, phase: String)
  case RecursiveFunctionMissingReturnType(decl: Decl & Resolvable, phase: String)
  case ByNameExport(binding: Bnd, position: Int, input: Type, phase: String)
  case ByNameNativeParameter(param: FnParam, phase: String)
  case MissingOperatorParameterType(param: FnParam, decl: Decl & Resolvable, phase: String)
  case MissingOperatorReturnType(decl: Decl & Resolvable, phase: String)

  // Expression and Application Errors
  case TypeMismatch(
    node:       Typeable,
    expected:   Type,
    actual:     Type,
    phase:      String,
    expectedBy: Option[String]
  )
  case UndersaturatedApplication(app: App, expectedArgs: Int, actualArgs: Int, phase: String)
  case OversaturatedApplication(app: App, expectedArgs: Int, actualArgs: Int, phase: String)
  case InvalidApplication(app: App, fnType: Type, argType: Type, phase: String)
  case InvalidSelection(ref: Ref, baseType: Type, phase: String)
  case UnknownField(ref: Ref, struct: TypeStruct, phase: String)

  case GenericInferenceFailed(ref: Ref, failure: GenericInference.Failure, phase: String)
  case ArrayInferenceFailed(
    site:      App,
    operation: ArrayOp,
    failure:   GenericInference.Failure,
    phase:     String
  )
  case MissingGenericRequirement(ref: Ref, protocol: ProtocolRef, tpe: Type, phase: String)

  // Conditional Errors
  case ConditionalBranchTypeMismatch(
    cond:      Cond,
    trueType:  Type,
    falseType: Type,
    phase:     String
  )
  case ConditionalBranchTypeUnknown(cond: Cond, phase: String)

  // General Type Errors
  case RecursiveArrayAlias(ref: TypeRef, phase: String)
  case ArrayInNativeStruct(struct: TypeDef, field: String, tpe: Type, phase: String)
  case UnresolvableType(node: Typeable, context: Option[UnresolvableTypeContext], phase: String)
  case IncompatibleTypes(
    node:  AstNode,
    type1: Type,
    type2: Type,
    phase: String
  )
  case ConflictingLambdaParamInference(
    param:     FnParam,
    firstType: Type,
    nextType:  Type,
    phase:     String
  )
  case UninferrableLambdaParam(param: FnParam, phase: String)
  case UntypedHoleInBinding(bindingName: String, source: SourceOrigin, phase: String)

enum SemanticError extends CompilationError:
  case UndefinedRef(ref: Ref, member: Member, phase: String)
  case UndefinedTypeRef(typeRef: TypeRef, member: Member, phase: String)
  case UndefinedTypeVariable(variable: TypeVariable, member: Member, phase: String)
  case DuplicateConstraintVariable(variable: TypeVariable, first: TypeVariable, phase: String)
  case AmbiguousTypeRef(
    typeRef:    TypeRef,
    candidates: List[ResolvableType],
    member:     Member,
    phase:      String
  )
  case DuplicateName(
    name:           String,
    duplicates:     List[Resolvable],
    phase:          String,
    parameterOwner: Option[Bnd] = None
  )
  case InvalidExpression(expr: Expr, reason: ExpressionError, phase: String)
  case DanglingTerms(terms: List[Term], reason: ExpressionError, phase: String)
  case MemberErrorFound(error: ParsingMemberError, phase: String)
  case ParsingIdErrorFound(error: ParsingIdError, phase: String)
  case ParseTermErrorFound(error: ParseTermError, phase: String)
  case ParseTypeErrorFound(error: ParseTypeError, phase: String)
  case InvalidExpressionFound(invalidExpr: mml.mmlclib.ast.InvalidExpression, phase: String)
  case TypeCheckingError(error: TypeError)
  case ProtocolErrorFound(error: ProtocolError, phase: String)
  case InvalidEntryPoint(error: EntryPointError)
  case VisibilityViolation(ref: Ref, decl: Resolvable, phase: String)
  // Ownership errors
  /** The use site and moved storage identity are independent of retained dependency evidence. */
  case UseAfterMove(
    ref:        Ref,
    movedAt:    SourceOrigin,
    phase:      String,
    ownerId:    Option[String],
    source:     SourceOrigin,
    dependency: Option[Ref] = None
  )
  case ConsumingParamNotLastUse(param: FnParam, ref: Ref, phase: String)
  case BorrowedValuePassedToConsumingParam(param: FnParam, ref: Ref, phase: String)
  case PartialApplicationWithConsuming(fn: Term, param: FnParam, phase: String)
  case ConditionalOwnershipMismatch(cond: Cond, phase: String)
  case BorrowEscapeViaReturn(ref: Ref, phase: String)
  case CapturedBorrowedHeapBinding(ref: Ref, phase: String)
  case CapturedMovedHeapBinding(ref: Ref, movedAt: SourceOrigin, phase: String)
  case BorrowClosureEscapeViaReturn(lambda: Lambda, phase: String)

object IsAtom:
  def unapply(term: Term): Option[Term] = term match
    case _: Ref => None
    case other => other.some
