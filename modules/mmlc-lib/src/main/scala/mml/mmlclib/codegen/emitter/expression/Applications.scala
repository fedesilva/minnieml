package mml.mmlclib.codegen.emitter.expression

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.ApplicationQueries
import mml.mmlclib.codegen.emitter.{
  CodeGenError,
  CodeGenReason,
  CodeGenState,
  CompileResult,
  LocalBindingResult,
  LocalCallableAnalysis,
  ScopeEntry,
  compileLambdaLiteral,
  compileLocalCallable,
  emitCall,
  emitExtractValue,
  emitIndirectCall,
  getLlvmType,
  getNominalTypeName,
  resolveToTypeFn
}

import scala.util.matching.Regex

/** Emits an immediate lambda application, including a desugared let, inline. The argument uses the
  * incoming scope and the body adds the parameter's resolved ID. A recursive function initializer
  * also sees its own binding. A nullary literal evaluates its Unit argument before the body without
  * extending the scope.
  */
def compileLambdaApp(
  lambda:        Lambda,
  allArgs:       List[Expr],
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry],
  compileExpr:   ExprCompiler
): Either[CodeGenError, CompileResult] =
  if lambda.params.size == 1 && allArgs.size == 1 then
    val param = lambda.params.head
    val arg   = allArgs.head
    for
      argRes <- compileLocalBindingValue(param, arg, state, functionScope, compileExpr)
      extendedScope = ScopeEntry.bind(functionScope, param, argRes.entry)
      bodyRes <- compileExpr(lambda.body, argRes.state, extendedScope)
    // Preserve exit block from argument if body doesn't have one
    // (needed when arg contains a conditional like `let x = if cond then a else b end`)
    yield bodyRes.copy(exitBlock = bodyRes.exitBlock.orElse(argRes.exitBlock))
  else if lambda.params.isEmpty && allArgs.size == 1 then
    for
      argRes <- compileExpr(allArgs.head, state, functionScope)
      bodyRes <- compileExpr(lambda.body, argRes.state, functionScope)
    yield bodyRes.copy(exitBlock = bodyRes.exitBlock.orElse(argRes.exitBlock))
  else CodeGenError(CodeGenReason.ImmediateLambdaArity, lambda.some).asLeft

/** Chooses the scope entry for a let binding before compiling its continuation. Planned lambdas
  * emit a plain entry; aliases reuse an existing target without constructing a closure. Other
  * expressions produce runtime values. Returning LocalBindingResult lets callers extend their scope
  * in all three cases without requiring an LLVM operand for a known callable.
  */
private[emitter] def compileLocalBindingValue(
  param:         FnParam,
  arg:           Expr,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry],
  compileExpr:   ExprCompiler
): Either[CodeGenError, LocalBindingResult] =
  val candidate = param.id.flatMap(id => state.localCallableAnalysis.candidate(id).map(id -> _))
  val alias = for
    id <- param.id
    canonical <- state.localCallableAnalysis.aliases.get(id)
    ref <- LocalCallableAnalysis.reference(arg)
    target <- ScopeEntry.callable(ref, functionScope)
    if target.bindingId == canonical
  yield ScopeEntry.Callable(id, target)

  candidate match
    case Some((id, callable)) => compileLocalCallable(param, id, callable, state)
    case None =>
      alias match
        case Some(entry) => LocalBindingResult(state, entry, none).asRight
        case None =>
          compileRuntimeBinding(param, arg, state, functionScope, compileExpr).map { result =>
            LocalBindingResult(result.state, ScopeEntry.fromResult(result), result.exitBlock)
          }

/** Preserves the binding identity while emitting a runtime value. A lambda needs its entry symbol
  * before body emission so recursive references can construct the correct self closure.
  */
private def compileRuntimeBinding(
  param:         FnParam,
  arg:           Expr,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry],
  compileExpr:   ExprCompiler
): Either[CodeGenError, CompileResult] =
  ApplicationQueries.lambdaInitializer(arg) match

    case None => compileExpr(arg, state, functionScope)

    case Some(lambda) =>
      val uniqueName  = s"${param.name}_${state.nextAnonFnId}"
      val stateWithId = state.copy(nextAnonFnId = state.nextAnonFnId + 1)
      val fnName = state.callableTargetAnalysis.lambdas
        .get(lambda)
        .flatMap(state.knownCallableEntries.get)
        .fold(stateWithId.mangleName(uniqueName))(_.bodySymbol)
      val recursiveScope =
        if lambda.captures.nonEmpty then functionScope
        else
          val entry = ScopeEntry(
            0,
            "Function",
            isLiteral    = true,
            literalValue = s"{ ptr @$fnName, ptr null }".some
          )
          ScopeEntry.bind(functionScope, param, entry)

      val preAllocated = (stateWithId, fnName).some
      compileLambdaLiteral(lambda, stateWithId, recursiveScope, preAllocated, param.some)

/** Compiles a native operator application using its template.
  *
  * Handles both binary and unary native operators.
  */
def compileNativeOp(
  fnRef:         Ref,
  tpl:           String,
  allArgs:       List[Expr],
  app:           App,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry],
  compileExpr:   ExprCompiler
): Either[CodeGenError, CompileResult] =
  allArgs match
    case List(leftArg, rightArg) =>
      compileBinaryNativeOp(fnRef, tpl, leftArg, rightArg, state, functionScope, compileExpr)
    case List(operandArg) =>
      compileUnaryNativeOp(fnRef, tpl, operandArg, state, functionScope, compileExpr)
    case _ =>
      CodeGenError(CodeGenReason.NativeOperatorArity(allArgs.length), app.some).asLeft

private def compileBinaryNativeOp(
  fnRef:         Ref,
  tpl:           String,
  leftArg:       Expr,
  rightArg:      Expr,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry],
  compileExpr:   ExprCompiler
): Either[CodeGenError, CompileResult] =
  for
    leftRes <- compileExpr(leftArg, state, functionScope)
    rightRes <- compileExpr(rightArg, leftRes.state, functionScope)

    resultReg = rightRes.state.nextRegister
    leftOp    = leftRes.operandStr
    rightOp   = rightRes.operandStr

    llvmType <- leftArg.typeSpec match
      case Some(typeSpec) => getLlvmType(typeSpec, rightRes.state)
      case None =>
        CodeGenError(CodeGenReason.MissingBinaryOperandType, leftArg.some).asLeft

    instruction = substituteTemplate(tpl, llvmType, List(leftOp, rightOp))
    line        = s"  %$resultReg = $instruction"
    finalState  = rightRes.state.withRegister(resultReg + 1).emit(line)

    typeName <- getMmlTypeForOp(fnRef) match
      case Some(t) => t.asRight
      case None =>
        CodeGenError(CodeGenReason.MissingBinaryReturnType(fnRef), fnRef.some).asLeft
  yield CompileResult(
    resultReg,
    finalState,
    false,
    typeName,
    exitBlock = rightRes.exitBlock.orElse(leftRes.exitBlock)
  )

private def compileUnaryNativeOp(
  fnRef:         Ref,
  tpl:           String,
  operandArg:    Expr,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry],
  compileExpr:   ExprCompiler
): Either[CodeGenError, CompileResult] =
  for
    operandRes <- compileExpr(operandArg, state, functionScope)

    resultReg = operandRes.state.nextRegister
    operandOp = operandRes.operandStr

    llvmType <- operandArg.typeSpec match
      case Some(typeSpec) => getLlvmType(typeSpec, operandRes.state)
      case None =>
        CodeGenError(CodeGenReason.MissingUnaryOperandType, operandArg.some).asLeft

    instruction = substituteTemplate(tpl, llvmType, List(operandOp))
    line        = s"  %$resultReg = $instruction"
    finalState  = operandRes.state.withRegister(resultReg + 1).emit(line)

    typeName <- getMmlTypeForOp(fnRef) match
      case Some(t) => t.asRight
      case None =>
        CodeGenError(CodeGenReason.MissingUnaryReturnType(fnRef), fnRef.some).asLeft
  yield CompileResult(resultReg, finalState, false, typeName, exitBlock = operandRes.exitBlock)

/** Checks if all arguments are unit literals. */
def allArgsAreUnitLiterals(allArgs: List[Expr]): Boolean =
  allArgs.forall { arg =>
    arg.terms match
      case List(_: LiteralUnit) => true
      case _ => false
  }

/** Checks if this is a nullary function call with unit arguments. */
def isNullaryWithUnitArgs(fnRef: Ref, allArgs: List[Expr], resolvables: ResolvablesIndex): Boolean =
  fnRef.resolvedId.flatMap(resolvables.lookup) match
    case Some(bnd: Bnd) if bnd.meta.exists(_.arity == CallableArity.Nullary) =>
      allArgsAreUnitLiterals(allArgs)
    case _ => false

/** Compiles a nullary function call (skips unit arguments). */
def compileNullaryCall(
  fnRef: Ref,
  app:   App,
  state: CodeGenState
): Either[CodeGenError, CompileResult] =
  compileCallableCall(fnRef, Nil, app.typeSpec, state)

/** Compiles a regular function call with arguments. */
def compileRegularCall(
  fnRef:         Ref,
  allArgs:       List[Expr],
  app:           App,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry],
  compileExpr:   ExprCompiler
): Either[CodeGenError, CompileResult] =
  compileArgs(allArgs, state, functionScope, compileExpr).flatMap { args =>
    compileCallableCall(fnRef, args.operands, app.typeSpec, args.state)
      .map(result => result.copy(exitBlock = result.exitBlock.orElse(args.exitBlock)))
  }

/** Retains an evaluated argument for call emission, which must not evaluate the expression again.
  * llvmType describes the emitted operand; typeSpec retains source type information needed for
  * native ABI lowering and alias metadata.
  */
private[emitter] case class CompiledArg(op: String, llvmType: String, typeSpec: Option[Type])

/** Argument evaluation retains control flow even when Unit contributes no LLVM operand. */
private[emitter] case class CompiledArgs(
  operands:  List[CompiledArg],
  state:     CodeGenState,
  exitBlock: Option[String]
)

/** Emits a call to a resolved callable using its native template or target ABI when required. */
private[emitter] def compileCallableCall(
  fnRef:      Ref,
  args:       List[CompiledArg],
  resultType: Option[Type],
  state:      CodeGenState
): Either[CodeGenError, CompileResult] =
  resultType.toRight(CodeGenError(CodeGenReason.MissingCallableResultType, fnRef.some)).flatMap {
    tpe =>
      for
        llvmType <- getLlvmType(tpe, state)
        typeName <- getNominalTypeName(tpe)
        binding <- fnRef.resolvedId
          .flatMap(state.resolvables.lookup)
          .collect { case bnd: Bnd => bnd }
          .toRight(CodeGenError(CodeGenReason.MissingCallableBinding, fnRef.some))
        result <- extractTemplate(binding) match
          case Some(tpl) =>
            compileFunctionWithTemplate(tpl, args, llvmType, typeName, state)
          case None =>
            compileStandardCall(binding, args, llvmType, typeName, state)
      yield result
  }

/** Evaluates arguments once in source order, threading their effects through the returned state.
  * Unit expressions still execute, but contribute no operand to the LLVM argument list.
  */
private[emitter] def compileArgs(
  allArgs:       List[Expr],
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry],
  compileExpr:   ExprCompiler
): Either[CodeGenError, CompiledArgs] =
  allArgs.foldLeft(CompiledArgs(Nil, state, none).asRight[CodeGenError]) {
    case (Right(args), arg) =>
      compileExpr(arg, args.state, functionScope).flatMap { argRes =>
        val argOp = argRes.operandStr

        arg.typeSpec match
          case Some(typeSpec) =>
            getLlvmType(typeSpec, argRes.state) match
              case Right(llvmType) =>
                val operands =
                  if llvmType == "void" then args.operands
                  else args.operands :+ CompiledArg(argOp, llvmType, arg.typeSpec)
                CompiledArgs(
                  operands,
                  argRes.state,
                  argRes.exitBlock.orElse(args.exitBlock)
                ).asRight
              case Left(err) => err.asLeft
          case None =>
            CodeGenError(CodeGenReason.MissingArgumentType, arg.some).asLeft
      }
    case (Left(err), _) => err.asLeft
  }

private val functionTemplatePlaceholder = "%(?:operand|type)[0-9]*(?![-a-zA-Z$._0-9])".r

/** Compiles a function with inline template (LLVM intrinsics like llvm.sqrt). */
private[emitter] def compileFunctionWithTemplate(
  tpl:          String,
  compiledArgs: List[CompiledArg],
  returnType:   String,
  typeName:     String,
  state:        CodeGenState
): Either[CodeGenError, CompileResult] =
  val numbered = compiledArgs.zipWithIndex.flatMap { case (arg, index) =>
    List(s"%operand${index + 1}" -> arg.op, s"%type${index + 1}" -> arg.llvmType)
  }.toMap
  val operands = compiledArgs match
    case List(arg) => numbered + ("%operand" -> arg.op)
    case _ => numbered
  val placeholders = operands + ("%type" -> compiledArgs.headOption.map(_.llvmType).getOrElse(""))
  val instruction = functionTemplatePlaceholder.replaceAllIn(
    tpl,
    matched => Regex.quoteReplacement(placeholders.getOrElse(matched.matched, matched.matched))
  )

  if returnType == "void" then
    CompileResult(0, state.emit(s"  $instruction"), false, typeName).asRight
  else
    val reg = state.nextRegister
    CompileResult(
      reg,
      state.withRegister(reg + 1).emit(s"  %$reg = $instruction"),
      false,
      typeName
    ).asRight

/** Compiles a standard function call (non-template). */
private def compileStandardCall(
  binding:      Bnd,
  compiledArgs: List[CompiledArg],
  fnReturnType: String,
  typeName:     String,
  state:        CodeGenState
): Either[CodeGenError, CompileResult] =
  val fnName  = getResolvedName(binding, state)
  val rawArgs = compiledArgs.map(arg => (arg.op, arg.llvmType))
  val (stateWithAlias, aliasScopeTag, noaliasTag) =
    buildCallAliasMetadata(fnName, compiledArgs, state)

  if isNativeBinding(binding) then
    mml.mmlclib.codegen.emitter.abis.NativeAbiPlan
      .classify(fnReturnType, rawArgs.map(_._2), stateWithAlias)
      .map { plan =>
        val (reg, emitted) = plan.emitCall(
          fnName,
          rawArgs.map(_._1),
          stateWithAlias,
          aliasScopeTag,
          noaliasTag
        )
        CompileResult(reg, emitted, false, typeName)
      }
  else
    val args = rawArgs.map { case (value, typ) => (typ, value) }
    if fnReturnType == "void" then
      val line = emitCall(none, none, fnName, args, aliasScopeTag, noaliasTag)
      CompileResult(0, stateWithAlias.emit(line), false, typeName).asRight
    else
      val reg  = stateWithAlias.nextRegister
      val line = emitCall(reg.some, fnReturnType.some, fnName, args, aliasScopeTag, noaliasTag)
      CompileResult(reg, stateWithAlias.withRegister(reg + 1).emit(line), false, typeName).asRight

private val StaticNullEnvClosure = """^\{ ptr @([^,\s]+), ptr null \}$""".r

private def staticNullEnvClosureTarget(closure: String): Option[String] =
  closure match
    case StaticNullEnvClosure(fnName) => fnName.some
    case _ => none

private def compileStaticNullEnvClosureCall(
  fnName:       String,
  compiledArgs: List[CompiledArg],
  fnReturnType: String,
  app:          App,
  state:        CodeGenState
): Either[CodeGenError, CompileResult] =
  val allArgs = compiledArgs.map(arg => (arg.llvmType, arg.op)) :+ ("ptr", "null")
  if fnReturnType == "void" then
    val callLine = emitCall(none, none, fnName, allArgs)
    CompileResult(0, state.emit(callLine), false, "Unit").asRight
  else
    val resultReg = state.nextRegister
    val callLine  = emitCall(resultReg.some, fnReturnType.some, fnName, allArgs)
    app.typeSpec.flatMap(getNominalTypeName(_).toOption) match
      case Some(typeName) =>
        CompileResult(
          resultReg,
          state.withRegister(resultReg + 1).emit(callLine),
          false,
          typeName
        ).asRight
      case None =>
        CodeGenError(CodeGenReason.MissingStaticClosureResultType, app.some).asLeft

private def sanitizeLabelPart(raw: String): String =
  raw.replace("%", "reg").replaceAll("[^A-Za-z0-9_\\.]", "_")

private def buildCallAliasMetadata(
  fnName:       String,
  compiledArgs: List[CompiledArg],
  state:        CodeGenState
): (CodeGenState, Option[String], Option[String]) =
  val labels = compiledArgs.zipWithIndex.map { case (arg, idx) =>
    val labelOp = sanitizeLabelPart(arg.op)
    s"$fnName.arg$idx.$labelOp"
  }
  buildAliasTags(labels, state)

private def buildAliasTags(
  labels: List[String],
  state:  CodeGenState
): (CodeGenState, Option[String], Option[String]) =
  if labels.isEmpty || !state.emitAliasScopes then (state, none, none)
  else
    val (stateWithScopes, scopeIds) = labels.foldLeft((state, List.empty[Int])) {
      case ((s, acc), label) =>
        val (s1, id) = s.ensureAliasScopeNode(label)
        (s1, id :: acc)
    }
    val scopeIdList   = scopeIds.reverse
    val aliasScopeTag = s"!{${scopeIdList.map(id => s"!$id").mkString(", ")}}"
    val otherScopeIds = stateWithScopes.aliasScopeIds.values.filterNot(scopeIdList.toSet).toList
    val sortedNoalias = otherScopeIds.sorted.map(id => s"!$id")
    val noaliasTagOpt =
      if sortedNoalias.isEmpty then none else s"!{${sortedNoalias.mkString(", ")}}".some
    (stateWithScopes, aliasScopeTag.some, noaliasTagOpt)

/** Registers holding a closure's entry and environment. Extract them once even when a loop calls
  * the closure many times.
  */
private[emitter] final case class ClosureTarget(entry: Int, environment: Int):

  /** Pass the environment after the evaluated arguments. Returns the result register, which a void
    * call does not have.
    */
  def emitCall(
    returnType: String,
    arguments:  List[(String, String)],
    state:      CodeGenState
  ): (Option[Int], CodeGenState) =
    val operands = arguments :+ ("ptr" -> s"%$environment")
    val result   = Option.when(returnType != "void")(state.nextRegister)
    val line     = emitIndirectCall(result, result.map(_ => returnType), s"%$entry", operands)
    val next     = result.fold(state)(reg => state.withRegister(reg + 1))
    (result, next.emit(line))

private[emitter] object ClosureTarget:

  def extract(value: String, state: CodeGenState): (ClosureTarget, CodeGenState) =
    val entry       = state.nextRegister
    val environment = entry + 1
    val prepared = state
      .withRegister(environment + 1)
      .emit(emitExtractValue(entry, "{ ptr, ptr }", value, 0))
      .emit(emitExtractValue(environment, "{ ptr, ptr }", value, 1))
    (ClosureTarget(entry, environment), prepared)

/** Calls a function value using its closure entry and environment. A constant null-environment pair
  * can call its entry symbol directly, but still passes the closure ABI's environment operand.
  */
def compileIndirectCall(
  fnRef:         Ref,
  allArgs:       List[Expr],
  app:           App,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry],
  compileExpr:   ExprCompiler
): Either[CodeGenError, CompileResult] =

  val expectedArity = fnRef.typeSpec
    .flatMap(resolveToTypeFn(_, state.resolvables))
    .map(_.paramTypes.length)
  val arityCheck = expectedArity.filter(_ != allArgs.size).fold(().asRight[CodeGenError]) { arity =>
    CodeGenError(CodeGenReason.IndirectCallArity(fnRef, arity, allArgs.size), app.some).asLeft[Unit]
  }

  for
    _ <- arityCheck
    args <- compileArgs(allArgs, state, functionScope, compileExpr)
    fnReturnType <- app.typeSpec
      .toRight(CodeGenError(CodeGenReason.MissingIndirectReturnType(fnRef), app.some))
      .flatMap(getLlvmType(_, args.state))
    callee <- resolveIndirectCallee(fnRef, args.state, functionScope, compileExpr)
    closure          = callee.operandStr
    stateAfterCallee = callee.state
    exitBlock        = callee.exitBlock.orElse(args.exitBlock)
    result <-
      staticNullEnvClosureTarget(closure) match

        case Some(fnName) =>
          compileStaticNullEnvClosureCall(
            fnName,
            args.operands,
            fnReturnType,
            app,
            stateAfterCallee
          ).map(result => result.copy(exitBlock = result.exitBlock.orElse(exitBlock)))

        case None =>
          val (target, prepared) = ClosureTarget.extract(closure, stateAfterCallee)
          val arguments          = args.operands.map(arg => arg.llvmType -> arg.op)
          val (register, called) = target.emitCall(fnReturnType, arguments, prepared)
          register match

            case Some(result) =>
              app.typeSpec
                .flatMap(getNominalTypeName(_).toOption)
                .toRight(CodeGenError(CodeGenReason.MissingIndirectResultType, app.some))
                .map(CompileResult(result, called, false, _, exitBlock = exitBlock))

            case None =>
              CompileResult(0, called, false, "Unit", exitBlock = exitBlock).asRight
  yield result

/** Uses ordinary reference emission so identity checks, field loads, and on-demand adapters also
  * apply when obtaining a callee value.
  */
private def resolveIndirectCallee(
  fnRef:         Ref,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry],
  compileExpr:   ExprCompiler
): Either[CodeGenError, CompileResult] =
  val calleeExpr = Expr(fnRef.source, List(fnRef), typeSpec = fnRef.typeSpec)
  compileExpr(calleeExpr, state, functionScope)
