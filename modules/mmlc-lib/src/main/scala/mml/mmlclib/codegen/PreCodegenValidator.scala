package mml.mmlclib.compiler

import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{ApplicationQueries, DeclarationQueries}
import mml.mmlclib.codegen.{CompilationMode, EntryPoint}
import mml.mmlclib.errors.CompilerWarning
import mml.mmlclib.semantic.{EntryPointError, SemanticError, TypeError}

object PreCodegenValidator:

  private type Check = (CompilationMode, CompilerState) => CompilerState

  private val allowedReturnNames       = Set("Unit", "Int64", "Int32", "Int")
  private val allowedNativeReturnLlvmT = Set("i32", "i64")

  private val checks: List[Check] = List(
    validateEntryPoint,
    validateExports,
    warnDiscardedLinks
  )

  def validate(mode: CompilationMode)(state: CompilerState): CompilerState =
    checks.foldLeft(state)((currentState, check) => check(mode, currentState))

  /** Public concrete definitions, including specializations, become native library exports. A
    * foreign declaration imports its symbol and supplies no definition.
    */
  private def isExport(binding: Bnd): Boolean =
    val imported = ApplicationQueries
      .lambdaInitializer(binding.value)
      .exists: lambda =>
        lambda.body.terms match
          case List(native: NativeImpl) => native.nativeTpl.isEmpty
          case _ => false

    binding.visibility == Visibility.Public && !DeclarationQueries.isGenericFunction(binding) &&
    !imported

  /** Finds a by-name input and its one-based position within its immediate function type. Visit
    * each declaration ID before expanding it, including aliases whose bodies refer back to
    * themselves through a callback or an aggregate.
    */
  private def exposedInput(tpe: Type, index: ResolvablesIndex): Option[(Int, Type)] =

    def visit(current: Type, seen: Set[String]): Option[(Int, Type)] = current match

      case ref: TypeRef =>
        ref.resolvedId
          .filterNot(seen.contains)
          .flatMap: id =>
            index
              .lookupType(id)
              .flatMap:
                case alias:  TypeAlias => visit(alias.typeSpec.getOrElse(alias.typeRef), seen + id)
                case struct: TypeStruct => visit(struct, seen + id)
                case definition: TypeDef => definition.typeSpec.flatMap(visit(_, seen + id))

      case other =>
        val direct = other match
          case fn: TypeFn =>
            fn.parameters.toList.zipWithIndex.collectFirst:
              case (ParameterType(input, Evaluation.ByName), i) => (i + 1, input)
          case _ => None

        direct.orElse(TypeTraversal.children(other).iterator.flatMap(visit(_, seen)).nextOption())

    visit(tpe, Set.empty)

  /** Check exposed signatures while they still distinguish by-name inputs from eager callbacks. */
  private def validateExports(mode: CompilationMode, state: CompilerState): CompilerState =
    if mode != CompilationMode.Library then state
    else
      val module  = state.sourceModule
      val exports = module.members.collect { case b: Bnd if isExport(b) => b }

      val errors = exports.flatMap: binding =>
        binding.typeSpec
          .flatMap(exposedInput(_, module.resolvables))
          .map: (position, input) =>
            SemanticError.TypeCheckingError(
              TypeError.ByNameExport(binding, position, input, "pre-codegen-validation")
            )

      state.addErrors(errors)

  private def warnDiscardedLinks(mode: CompilationMode, state: CompilerState): CompilerState =
    if mode == CompilationMode.Library then
      state.addWarnings(state.linkEntries.map(CompilerWarning.DiscardedLinkDirective.apply))
    else state

  private def validateEntryPoint(
    mode:  CompilationMode,
    state: CompilerState
  ): CompilerState =
    mode match
      case CompilationMode.Exe =>
        val entryPoint = EntryPoint
          .find(state.module)
          .filter((_, lambda) => isValidMainParams(lambda, state.module))
        entryPoint match
          case None =>
            state.addError(
              SemanticError.InvalidEntryPoint(EntryPointError.NotFound(state.module.source))
            )
          case Some((bnd, _)) =>
            if bnd.visibility != Visibility.Public then
              state.addError(
                SemanticError.InvalidEntryPoint(EntryPointError.NotPublic(bnd))
              )
            else
              bnd.typeSpec match
                case Some(fnType) =>
                  extractReturnType(fnType, state.module) match
                    case Some(retType) if isValidReturnType(retType, state.module) =>
                      val mangledMain = s"${state.module.name.toLowerCase}_main"
                      state.withEntryPoint(mangledMain)
                    case _ =>
                      state.addError(
                        SemanticError.InvalidEntryPoint(EntryPointError.InvalidReturnType(bnd))
                      )
                case None =>
                  state.addError(
                    SemanticError.InvalidEntryPoint(EntryPointError.InvalidReturnType(bnd))
                  )
      case _ => state

  private def isValidMainParams(lambda: Lambda, module: Module): Boolean =
    lambda.params match
      case Nil => true
      case param :: Nil =>
        !param.consuming && paramType(param).exists(isStringArrayType(_, module))
      case _ => false

  private def paramType(param: FnParam): Option[Type] =
    param.typeSpec.orElse(param.typeAsc)

  private def isStringArrayType(typeSpec: Type, module: Module): Boolean =
    resolveAliasChain(typeSpec, module) match
      case TypeRef(_, name, _, _) => name == "StringArray"
      case _ => false

  private def extractReturnType(typeSpec: Type, module: Module): Option[Type] =
    resolveAliasChain(typeSpec, module) match
      case TypeScheme(_, _, bodyType) => extractReturnType(bodyType, module)
      case fnType: TypeFn => Some(resolveAliasChain(fnType.returnType, module))
      case _ => None

  private def isValidReturnType(typeSpec: Type, module: Module): Boolean =
    val canonical = resolveAliasChain(typeSpec, module)
    canonical match
      case TypeUnit(_) => true
      case NativePrimitive(_, llvmType, _, _) => allowedNativeReturnLlvmT.contains(llvmType)
      case TypeRef(_, name, _, _) => allowedReturnNames.contains(name)
      case _ => false

  private def resolveAliasChain(typeSpec: Type, module: Module): Type = typeSpec match
    case TypeGroup(_, types) if types.size == 1 =>
      resolveAliasChain(types.head, module)
    case tr: TypeRef =>
      // Look up resolved type by ID, or fall back to name lookup
      val resolved = tr.resolvedId
        .flatMap(module.resolvables.lookupType)
        .orElse(module.members.collectFirst {
          case ta: TypeAlias if ta.name == tr.name => ta
          case td: TypeDef if td.name == tr.name => td
        })
      resolved match
        case Some(ta: TypeAlias) =>
          ta.typeSpec match
            case Some(resolvedSpec: Type) => resolvedSpec
            case None => resolveAliasChain(ta.typeRef, module)
        case Some(td: TypeDef) =>
          // Return TypeRef to the TypeDef, not its native typeSpec
          TypeRef(tr.source, td.name, td.id)
        case _ => tr
    case other => other
