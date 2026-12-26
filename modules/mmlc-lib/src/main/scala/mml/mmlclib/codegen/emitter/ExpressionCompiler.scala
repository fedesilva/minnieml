package mml.mmlclib.codegen.emitter

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{ApplicationQueries, DestructionTargets}
import mml.mmlclib.codegen.emitter.alias.AliasScopeEmitter
import mml.mmlclib.codegen.emitter.expression.*
import mml.mmlclib.codegen.emitter.tbaa.TbaaEmitter

/** Emits a term in value position. A reference to a known local callable materializes its closure
  * adapter here because the consumer needs an operand. Fully applied calls can bypass that step
  * through compileApp.
  *
  * @param term
  *   the term to compile
  * @param state
  *   the current code generation state
  * @param functionScope
  *   local bindings available in this body, as runtime operands or known callable targets
  * @return
  *   Either a CodeGenError or a CompileResult for the term.
  */
def compileTerm(
  term:          Term,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry] = Map.empty
): Either[CodeGenError, CompileResult] = {
  term match {
    case lit: LiteralInt =>
      compileNumericLiteral(lit, state, lit.value.toString)

    case lit: LiteralFloat =>
      compileNumericLiteral(lit, state, floatingPointHex(lit.value.toDouble))

    case lit: LiteralDouble =>
      compileNumericLiteral(lit, state, floatingPointHex(lit.value))

    case lit: LiteralUnit =>
      // Unit is a zero-sized type, just return a dummy result
      val typeName = lit.typeSpec.flatMap(getNominalTypeName(_).toOption).getOrElse("Unit")
      CompileResult(0, state, true, typeName).asRight

    case lit: LiteralBool =>
      val typeName     = lit.typeSpec.flatMap(getNominalTypeName(_).toOption).getOrElse("Bool")
      val literalValue = if lit.value then 1 else 0
      CompileResult(literalValue, state, true, typeName).asRight

    case hole: Hole =>
      compileHole(hole, state)

    case lit: LiteralString =>
      compileLiteralString(lit, state)

    case ref: Ref if ref.qualifier.isDefined =>
      compileSelectionRef(ref, state, functionScope)

    case ref: Ref if isDirectCallableRef(ref, state) =>
      compileCallableValue(ref, state)

    case ref: Ref =>
      ref.resolvedId.flatMap(functionScope.get) match

        case Some(ScopeEntry.KnownCallable(id, _, _)) if !ref.resolvedId.contains(id) =>
          CodeGenError(CodeGenReason.KnownCallableIdentityMismatch, ref.some).asLeft

        case Some(ScopeEntry.Callable(id, _)) if !ref.resolvedId.contains(id) =>
          CodeGenError(CodeGenReason.LocalCallableIdentityMismatch, ref.some).asLeft

        case Some(entry) => ScopeEntry.materialize(entry, state)

        case None =>
          ref.resolvedId.flatMap(state.resolvables.lookup) match
            case Some(binding: Bnd) => compileGlobalLoad(ref, binding, state)
            case _ => CodeGenError(CodeGenReason.MissingLocalBinding(ref), ref.some).asLeft

    case TermGroup(_, expr, _) =>
      compileExpr(expr, state, functionScope)

    case e: Expr =>
      compileExpr(e, state, functionScope)

    case app: App =>
      compileApp(app, state, functionScope)

    case binding: BindOwnership =>
      compileOwnershipBinding(binding, state, functionScope)

    case result: YieldOwnership =>
      CodeGenError(CodeGenReason.OwnershipResultWithoutBinding, result.some).asLeft

    case destruction: Destruction =>
      compileDestruction(destruction, state, functionScope)

    case cond: Cond =>
      compileCond(cond, state, functionScope, compileExpr)

    case impl @ NativeImpl(_, _, _, _, _, _) => {
      // Native implementation should be handled at function declaration level (compileBndLambda).
      // If reached here, it implies it's being used as an expression, which is invalid.
      CodeGenError(CodeGenReason.NativeExpression, impl.some).asLeft
    }

    case lambda: Lambda =>
      compileLambdaLiteral(lambda, state, functionScope)

    case other =>
      CodeGenError(CodeGenReason.UnsupportedTerm(other), other.some).asLeft
  }
}

/** Checks lexical availability before a call or capture optimization can omit the operand. */
private def bindingAvailable(
  ref:   Ref,
  state: CodeGenState,
  scope: Map[String, ScopeEntry]
): Boolean =
  ref.resolvedId.exists(id =>
    scope.contains(id) || state.resolvables.lookup(id).exists(_.isInstanceOf[Bnd])
  )

/** Reads a resolved module binding. Unit produces a literal without loading storage. Other values
  * load from the declaration's emitted symbol.
  */
private def compileGlobalLoad(
  ref:     Ref,
  binding: Bnd,
  state:   CodeGenState
): Either[CodeGenError, CompileResult] =
  for
    tpe <- ref.typeSpec.toRight(CodeGenError(CodeGenReason.MissingGlobalType(ref), ref.some))
    llvmType <- getLlvmType(tpe, state)
    name <- getNominalTypeName(tpe)
      .leftMap(_ => CodeGenError(CodeGenReason.MissingGlobalNominalType(ref), ref.some))
  yield
    if llvmType == "void" then CompileResult(0, state, true, name)
    else
      val reg                    = state.nextRegister
      val symbol                 = getResolvedName(binding, state)
      val (tagged, tbaa)         = TbaaEmitter.getTbaaTag(tpe, state)
      val (next, alias, noalias) = AliasScopeEmitter.getAliasScopeTags(tpe, tagged)
      val load                   = emitLoad(reg, llvmType, s"@$symbol", tbaa, alias, noalias)

      CompileResult(reg, next.withRegister(reg + 1).emit(load), false, name)

/** Emits a lambda needed as a value and returns its closure pair, `{ entry pointer, environment }`.
  * Non-capturing lambdas use a null environment. The body is emitted separately with the closure
  * calling convention. A let binding can supply preAllocatedName and bindingParam so recursive
  * references find this same entry while its body is being compiled.
  */
private[emitter] def compileLambdaLiteral(
  lambda:           Lambda,
  state:            CodeGenState,
  functionScope:    Map[String, ScopeEntry],
  preAllocatedName: Option[(CodeGenState, String)] = None,
  bindingParam:     Option[FnParam]                = None
): Either[CodeGenError, CompileResult] =
  val typeFn = lambda.typeSpec match
    case Some(tf: TypeFn) => tf.asRight
    case other =>
      CodeGenError(CodeGenReason.InvalidLambdaType(other), lambda.some).asLeft

  typeFn.flatMap { tf =>
    val allocated = preAllocatedName.getOrElse(state.allocAnonFnName)
    val fnName = state.callableTargetAnalysis.lambdas
      .get(lambda)
      .flatMap(state.knownCallableEntries.get)
      .fold(allocated._2)(_.bodySymbol)
    val stateWithId = allocated._1
    for
      returnType <- getLlvmType(tf.returnType, stateWithId)
      paramTypes <- tf.paramTypes.traverse(getLlvmType(_, stateWithId))

      // Check for tail recursion in let-bound lambdas
      tailRecBody = for
        param <- bindingParam
        if lambda.meta.exists(_.isTailRecursive)
        body <- findTailRecBody(lambda, param)
      yield (param, body)

      result <- tailRecBody match
        case Some((param, body)) =>
          compileTailRecLambdaLiteral(
            lambda,
            stateWithId,
            fnName,
            returnType,
            paramTypes.toList,
            body,
            functionScope,
            param
          )
        case None =>
          compileRegularLambdaLiteral(
            lambda,
            stateWithId,
            fnName,
            returnType,
            paramTypes.toList,
            functionScope,
            bindingParam
          )
    yield result
  }

/** Compiles a tail-recursive let-bound lambda as a deferred LLVM function. */
private def compileTailRecLambdaLiteral(
  lambda:        Lambda,
  state:         CodeGenState,
  fnName:        String,
  returnType:    String,
  paramTypes:    List[String],
  body:          TailRecBody,
  functionScope: Map[String, ScopeEntry],
  bindingParam:  FnParam
): Either[CodeGenError, CompileResult] =
  if lambda.captures.nonEmpty then
    compileTailRecCapturingLambda(
      lambda,
      state,
      fnName,
      returnType,
      paramTypes,
      body,
      functionScope,
      bindingParam
    )
  else compileTailRecNonCapturing(lambda, state, fnName, returnType, paramTypes, body, bindingParam)

private def compileTailRecNonCapturing(
  lambda:       Lambda,
  state:        CodeGenState,
  fnName:       String,
  returnType:   String,
  paramTypes:   List[String],
  body:         TailRecBody,
  bindingParam: FnParam
): Either[CodeGenError, CompileResult] =
  val subState = state.copy(
    output              = List.empty,
    entryPrologueOutput = List.empty
  )
  compileTailRecursiveLambda(
    lambda,
    subState,
    returnType,
    paramTypes,
    fnName,
    body,
    linkage      = "internal ",
    entryAbi     = TailRecEntryAbi.PlainDirect,
    bindingParam = bindingParam.some
  ).flatMap { finalSubState =>
    val wrapperName = s"${fnName}__closure_entry"
    val fnBody      = finalSubState.output.reverse.mkString("\n")
    val mergedState = mergeDeferredBodyState(state, finalSubState).addDeferredDefinition(fnBody)
    compileClosureEntry(lambda, mergedState, wrapperName, returnType, paramTypes) {
      (bodyState, args) =>
        val operands   = args.map(arg => (arg.llvmType, arg.op))
        val reg        = bodyState.nextRegister
        val resultReg  = Option.when(returnType != "void")(reg)
        val resultType = Option.when(returnType != "void")(returnType)
        val line       = emitCall(resultReg, resultType, fnName, operands)
        CompileResult(
          reg,
          bodyState.withRegister(reg + (if resultReg.isDefined then 1 else 0)).emit(line),
          false,
          "Function"
        ).asRight
    }.map { emitted =>
      CompileResult(
        0,
        emitted,
        true,
        "Function",
        literalValue = s"{ ptr @$wrapperName, ptr null }".some
      )
    }
  }

private def compileTailRecCapturingLambda(
  lambda:        Lambda,
  state:         CodeGenState,
  fnName:        String,
  returnType:    String,
  paramTypes:    List[String],
  body:          TailRecBody,
  functionScope: Map[String, ScopeEntry],
  bindingParam:  FnParam
): Either[CodeGenError, CompileResult] =
  emitCallSiteEnv(lambda, state, fnName, functionScope).flatMap { envResult =>
    val siteState = envResult.siteState
    val subState = siteState.copy(
      output              = List.empty,
      entryPrologueOutput = List.empty
    )
    val capInfo = (envResult.envStruct, envResult.captureTypes)
    compileTailRecursiveLambda(
      lambda,
      subState,
      returnType,
      paramTypes,
      fnName,
      body,
      linkage      = "internal ",
      entryAbi     = TailRecEntryAbi.ClosureEntry,
      captureInfo  = capInfo.some,
      bindingParam = bindingParam.some
    ).map { finalSubState =>
      val fnBody = finalSubState.output.reverse.mkString("\n")
      val mergedState =
        mergeDeferredBodyState(siteState, finalSubState).addDeferredDefinition(fnBody)
      CompileResult(
        register = envResult.fpRegister,
        state    = mergedState,
        false,
        "Function",
        exitBlock = envResult.exitBlock
      )
    }
  }

/** Compiles a regular (non-tail-recursive) lambda literal as a deferred LLVM function. */
private def compileRegularLambdaLiteral(
  lambda:        Lambda,
  state:         CodeGenState,
  fnName:        String,
  returnType:    String,
  paramTypes:    List[String],
  functionScope: Map[String, ScopeEntry],
  bindingParam:  Option[FnParam]
): Either[CodeGenError, CompileResult] =
  ParameterLowering.from(lambda, paramTypes).flatMap { lowering =>
    if lambda.captures.isEmpty then
      val self = for
        id <- bindingParam.flatMap(_.id)
        entry <- functionScope.get(id)
      yield id -> entry

      compileNonCapturingLambda(lambda, state, fnName, returnType, lowering, self.toMap)
    else
      compileCapturingLambda(
        lambda,
        state,
        fnName,
        returnType,
        lowering,
        functionScope,
        bindingParam
      )
  }

/** Emits a non-capturing lambda directly with the closure ABI, so value-only lambdas need no
  * adapter. The emitted function ignores its environment parameter; this helper returns the
  * constant closure operand `{ ptr @fn, ptr null }` for use in the enclosing body.
  */
private def compileNonCapturingLambda(
  lambda:        Lambda,
  state:         CodeGenState,
  fnName:        String,
  returnType:    String,
  lowering:      ParameterLowering,
  functionScope: Map[String, ScopeEntry]
): Either[CodeGenError, CompileResult] =
  val envParamIdx    = lowering.runtimeCount
  val userParamDecls = lowering.declarations(state.resolvables)
  val allParamDecls =
    if userParamDecls.isEmpty then s"ptr %$envParamIdx"
    else s"$userParamDecls, ptr %$envParamIdx"
  val subState = state.copy(
    output                  = List.empty,
    entryPrologueOutput     = List.empty,
    nextRegister            = 0,
    insideLoopifiedFunction = false
  )
  val bodyState = subState.withRegister(envParamIdx + 1)

  for
    paramScope <- lowering.argumentScope
    bodyRes <- compileExpr(lambda.body, bodyState, functionScope ++ paramScope)
    retLine =
      if returnType == "void" then "  ret void"
      else s"  ret $returnType ${bodyRes.operandStr}"
    finalSubState = bodyRes.state.emit(retLine).emit("}")
    header        = s"define internal $returnType @$fnName($allParamDecls) #0 {"
    fnBody        = renderFunctionLines(header, finalSubState).mkString("\n")
    mergedState   = mergeDeferredBodyState(state, finalSubState).addDeferredDefinition(fnBody)
  yield CompileResult(
    register     = 0,
    state        = mergedState,
    isLiteral    = true,
    typeName     = "Function",
    literalValue = s"{ ptr @$fnName, ptr null }".some
  )

/** Carries the closure operand in the enclosing body and the layout needed to compile its entry.
  * fpRegister belongs to siteState; the deferred body uses envStruct and captureTypes to load its
  * own capture operands instead of reusing registers from the enclosing function. exitBlock retains
  * the continuation introduced by capture promotion.
  */
private case class EnvSetupResult(
  siteState:    CodeGenState,
  fpRegister:   Int,
  envStruct:    TypeStruct,
  captureTypes: List[(Capture, String)],
  exitBlock:    Option[String]
)

/** Makes the recursive self value from the current entry and its incoming environment. Reusing that
  * environment keeps captured state available without allocating or copying it on recursion.
  */
private[emitter] def emitRecursiveSelfClosure(
  fnName:       String,
  envParamIdx:  Int,
  state:        CodeGenState,
  bindingParam: Option[FnParam]
): (CodeGenState, Map[String, ScopeEntry]) =
  bindingParam match
    case None => (state, Map.empty)
    case Some(param) =>
      val selfFnReg = state.nextRegister
      val selfFpReg = selfFnReg + 1
      val insertFn =
        emitInsertValue(selfFnReg, "{ ptr, ptr }", "undef", "ptr", s"@$fnName", 0)
      val insertEnv =
        emitInsertValue(selfFpReg, "{ ptr, ptr }", s"%$selfFnReg", "ptr", s"%$envParamIdx", 1)
      val nextState =
        state.withRegister(selfFpReg + 1).emit(insertFn).emit(insertEnv)
      val selfScope = param.id.map(_ -> ScopeEntry(selfFpReg, "Function")).toMap
      (nextState, selfScope)

private def lambdaReferencesBinding(
  lambda:       Lambda,
  bindingParam: Option[FnParam]
): Either[CodeGenError, Boolean] =
  bindingParam match
    case None => false.asRight
    case Some(param) =>
      param.id match
        case None =>
          CodeGenError(CodeGenReason.MissingClosureBindingIdentity(param), lambda.some).asLeft
        case Some(targetId) => exprReferencesBinding(lambda.body, targetId).asRight

private def exprReferencesBinding(expr: Expr, targetId: String): Boolean =
  expr.terms.exists(termReferencesBinding(_, targetId))

private def termReferencesBinding(term: Term, targetId: String): Boolean =
  term match
    case ref: Ref =>
      ref.resolvedId.contains(targetId) || ref.qualifier.exists(termReferencesBinding(_, targetId))
    case expr: Expr =>
      exprReferencesBinding(expr, targetId)
    case app: App =>
      appFnReferencesBinding(app.fn, targetId) || exprReferencesBinding(app.arg, targetId)
    case lambda: Lambda if lambda.params.exists(_.id.contains(targetId)) =>
      false
    case lambda: Lambda =>
      exprReferencesBinding(lambda.body, targetId)
    case TermGroup(_, inner, _) =>
      exprReferencesBinding(inner, targetId)
    case Cond(_, cond, ifTrue, ifFalse, _, _) =>
      List(cond, ifTrue, ifFalse).exists(exprReferencesBinding(_, targetId))

    case binding: BindOwnership =>
      exprReferencesBinding(binding.initializer, targetId) ||
      (!List(binding.valueParam, binding.witnessParam).exists(_.id.contains(targetId)) &&
        exprReferencesBinding(binding.body, targetId))

    case result: YieldOwnership =>
      exprReferencesBinding(result.value, targetId) || exprReferencesBinding(result.owns, targetId)

    case Tuple(_, elements, _, _) =>
      elements.toList.exists(exprReferencesBinding(_, targetId))
    case invalid: InvalidExpression =>
      exprReferencesBinding(invalid.originalExpr, targetId)
    case _ =>
      false

private def appFnReferencesBinding(fn: Callee, targetId: String): Boolean =
  fn match
    case ref:    Ref => termReferencesBinding(ref, targetId)
    case app:    App => termReferencesBinding(app, targetId)
    case lambda: Lambda => termReferencesBinding(lambda, targetId)

/** Builds a closure using its physical environment plan. Ordinary captures store runtime values; a
  * PAP stores only the environment of a known callable, or omits its null-environment payload. The
  * receiving body combines loaded environments with known entries. Move lambdas allocate a heap
  * environment with a destructor; borrow lambdas use stack storage without a destructor field.
  */
private def emitCallSiteEnv(
  lambda:        Lambda,
  state:         CodeGenState,
  fnName:        String,
  functionScope: Map[String, ScopeEntry]
): Either[CodeGenError, EnvSetupResult] =
  for
    envStruct <- ClosureEnvironments
      .layout(lambda, state.resolvables)
      .leftMap(error => CodeGenError(CodeGenReason.ClosureLayout(error), error.lambda.some))
    plan <- envStruct.id
      .flatMap(state.closureEnvironments.get)
      .toRight(CodeGenError(CodeGenReason.MissingPhysicalEnvironment, lambda.some))
    // Unit and static callable captures have no operands, but still require a binding.
    _ <- plan.captures.traverse_ : slot =>
      val ref = slot.capture.ref
      Either.cond(
        bindingAvailable(ref, state, functionScope),
        (),
        CodeGenError(CodeGenReason.MissingLocalBinding(ref), ref.some)
      )
    evaluated <- plan.runtimeCaptures.foldLeftM((state, List.empty[CaptureOperand])):
      case ((current, operands), planned) =>
        val capture = planned.capture
        for
          field <- planned.storage.field
            .toRight(CodeGenError(CodeGenReason.MissingRuntimeCapture, lambda.some))
          llvmType <- getLlvmType(field.typeSpec, current)
          value <- planned.storage match
            case CaptureStorage.Environment(_, targetId) =>
              compileKnownEnvironment(capture.ref, targetId, current, functionScope)
            case _ => compileTerm(capture.ref, current, functionScope)
        yield (value.state, CaptureOperand(capture, llvmType, value.operandStr) :: operands)
    (captureState, reversedOperands) = evaluated
    envLayout <- state.layout.of(s"%struct.${envStruct.name}", state)
    destructor <- Option.when(lambda.isMove)(envStruct).traverse { layout =>
      layout.id
        .flatMap(DestructionTargets.forEnvironment(_, state.resolvables))
        .flatMap(state.resolvables.lookup)
        .collect { case binding: Bnd => binding }
        .toRight(CodeGenError(CodeGenReason.MissingEnvironmentDestructor, lambda.some))
    }
    result <- emitEnvironmentStorage(
      fnName,
      functionScope,
      envStruct,
      destructor,
      reversedOperands.reverse,
      envLayout.size,
      captureState
    )
  yield result

/** An evaluated capture before any clone, paired with its physical field type in layout order. */
private case class CaptureOperand(capture: Capture, llvmType: String, operand: String)

/** Carries the original or cloned operand with its emission state and optional control-flow exit.
  * Between stores the operand is the environment pointer and the last exit stays available.
  */
private case class CapturedValue(
  state:     CodeGenState,
  operand:   String,
  exitBlock: Option[String] = None
)

/** Allocates a closure environment and stores its operands in physical field order. Move captures
  * may require a clone before the store, with its own control-flow exit.
  */
private def emitEnvironmentStorage(
  fnName:        String,
  functionScope: Map[String, ScopeEntry],
  envStruct:     TypeStruct,
  destructor:    Option[Bnd],
  operands:      List[CaptureOperand],
  envSize:       Int,
  captureState:  CodeGenState
): Either[CodeGenError, EnvSetupResult] =

  val envTypeRef = s"%struct.${envStruct.name}"
  // Field offset: move envs have __dtor at field 0, borrow envs start captures at field 0
  val fieldOffset = destructor.fold(0)(_ => 1)

  // Allocate env: malloc for move, alloca for borrow
  val (siteStateAfterDtor, envPtrOp) = destructor match
    case Some(binding) =>
      val stateWithEnv = captureState
        .withFunctionDeclaration("malloc", "ptr", List("i64"))
        .withFunctionDeclaration("free", "void", List("ptr"))
      val mallocReg = stateWithEnv.nextRegister
      val mallocLine =
        emitCall(mallocReg.some, "ptr".some, "malloc", List(("i64", envSize.toString)))
      val afterMalloc = stateWithEnv.withRegister(mallocReg + 1).emit(mallocLine)

      val dtorGepReg = afterMalloc.nextRegister
      val dtorGepLine = emitGetElementPtr(
        dtorGepReg,
        envTypeRef,
        "ptr",
        s"%$mallocReg",
        List(("i32", "0"), ("i32", "0"))
      )
      val (stateWithDtorTag, dtorTag) =
        TbaaEmitter
          .getTbaaStructFieldTag(envStruct, 0, afterMalloc)
          .getOrElse((afterMalloc, ""))
      val dtorStoreLine = emitStore(
        s"@${captureState.mangleName(binding.name)}",
        "ptr",
        s"%$dtorGepReg",
        Option.when(dtorTag.nonEmpty)(dtorTag)
      )
      val afterDtor =
        stateWithDtorTag.withRegister(dtorGepReg + 1).emit(dtorGepLine).emit(dtorStoreLine)
      (afterDtor, s"%$mallocReg")
    case None =>
      // Borrow: stack-allocate env, no dtor
      if captureState.insideLoopifiedFunction then
        // Named registers remain valid when storage precedes earlier numeric capture loads.
        val envPtr = s"%closure.env.${captureState.nextRegister}"
        val afterAlloca = captureState
          .withRegister(captureState.nextRegister + 1)
          .emitEntryPrologue(s"  $envPtr = alloca $envTypeRef")
        (afterAlloca, envPtr)
      else
        val allocaReg = captureState.nextRegister
        val afterAlloca = captureState
          .withRegister(allocaReg + 1)
          .emit(s"  %$allocaReg = alloca $envTypeRef")
        (afterAlloca, s"%$allocaReg")

  val prepared = CapturedValue(siteStateAfterDtor, envPtrOp)
  operands.zipWithIndex
    .foldLeftM(prepared):
      case (previous, (CaptureOperand(cap, llvmType, operand), idx)) =>
        prepareCapturedValue(
          cap,
          llvmType,
          operand,
          previous.state,
          functionScope
        ).map: value =>
          val gepReg = value.state.nextRegister
          val gepLine = emitGetElementPtr(
            gepReg,
            envTypeRef,
            "ptr",
            envPtrOp,
            List(("i32", "0"), ("i32", (idx + fieldOffset).toString))
          )
          val (stateWithFieldTag, fieldTag) =
            TbaaEmitter
              .getTbaaStructFieldTag(envStruct, idx + fieldOffset, value.state)
              .getOrElse((value.state, ""))
          val storeLine = emitStore(
            value.operand,
            llvmType,
            s"%$gepReg",
            Option.when(fieldTag.nonEmpty)(fieldTag)
          )
          CapturedValue(
            stateWithFieldTag.withRegister(gepReg + 1).emit(gepLine).emit(storeLine),
            envPtrOp,
            value.exitBlock.orElse(previous.exitBlock)
          )
    .map: captures =>
      val fp0Reg = captures.state.nextRegister
      val fp1Reg = fp0Reg + 1
      val insertFn =
        emitInsertValue(fp0Reg, "{ ptr, ptr }", "undef", "ptr", s"@$fnName", 0)
      val insertEnv =
        emitInsertValue(fp1Reg, "{ ptr, ptr }", s"%$fp0Reg", "ptr", envPtrOp, 1)
      val siteState =
        captures.state.withRegister(fp1Reg + 1).emit(insertFn).emit(insertEnv)

      val captureTypes = operands.map(value => value.capture -> value.llvmType)
      EnvSetupResult(siteState, fp1Reg, envStruct, captureTypes, captures.exitBlock)

/** Prepare the operand stored in an environment slot. Clone literal captures and the borrowed
  * branch of a conditional capture at creation. Other operands pass through unchanged.
  */
private def prepareCapturedValue(
  capture:  Capture,
  llvmType: String,
  operand:  String,
  state:    CodeGenState,
  scope:    Map[String, ScopeEntry]
): Either[CodeGenError, CapturedValue] =

  def cloneValue(id: String, current: CodeGenState): Either[CodeGenError, CapturedValue] =
    for
      binding <- current.resolvables
        .lookup(id)
        .collect { case value: Bnd => value }
        .toRight(CodeGenError(CodeGenReason.MissingCaptureCloneTarget, capture.ref.some))
      // Pass the evaluated capture to the clone under its resolved binding ID.
      input     = capture.ref.copy(qualifier = None)
      value     = ScopeEntry(0, llvmType, isLiteral = true, literalValue = operand.some)
      arguments = scope ++ input.resolvedId.map(_ -> value)
      call = App(
        input.source,
        Ref(input.source, binding.name, resolvedId = binding.id, typeSpec = binding.typeSpec),
        Expr(input.source, List(input), typeSpec   = input.typeSpec),
        typeSpec = input.typeSpec
      )
      result <- compileApp(call, current, arguments)
    yield CapturedValue(result.state, result.operandStr, result.exitBlock)

  capture match

    case Capture.CapturedLiteral(_, id) => cloneValue(id, state)

    case Capture.CapturedConditional(_, witness, id) =>
      if witness.resolvedId.flatMap(scope.get).isEmpty then
        CodeGenError(CodeGenReason.CaptureWitnessOutOfScope, witness.some).asLeft
      else
        compileTerm(witness, state, scope).flatMap: condition =>
          val ownedLabel = s"capture_owned${condition.state.nextRegister}"
          val cloneLabel = s"capture_clone${condition.state.nextRegister + 1}"
          val mergeLabel = s"capture_merge${condition.state.nextRegister + 2}"
          val branch = condition.state
            .withRegister(condition.state.nextRegister + 3)
            .emit(s"  br i1 ${condition.operandStr}, label %$ownedLabel, label %$cloneLabel")
            .emit(s"$ownedLabel:")
            .emit(s"  br label %$mergeLabel")
            .emit(s"$cloneLabel:")
          cloneValue(id, branch).map: cloned =>
            val result = cloned.state.nextRegister
            val merged = cloned.state
              .emit(s"  br label %$mergeLabel")
              .emit(s"$mergeLabel:")
              .emit(
                s"  %$result = phi $llvmType [ $operand, %$ownedLabel ], " +
                  s"[ ${cloned.operand}, %$cloneLabel ]"
              )
              .withRegister(result + 1)
            CapturedValue(merged, s"%$result", mergeLabel.some)

    case _ => CapturedValue(state, operand).asRight

/** Capturing lambda: allocate env at call site, load captures in deferred function body. */
private def compileCapturingLambda(
  lambda:        Lambda,
  state:         CodeGenState,
  fnName:        String,
  returnType:    String,
  lowering:      ParameterLowering,
  functionScope: Map[String, ScopeEntry],
  bindingParam:  Option[FnParam]
): Either[CodeGenError, CompileResult] =
  emitCallSiteEnv(lambda, state, fnName, functionScope).flatMap { envResult =>
    val envParamIdx    = lowering.runtimeCount
    val siteState      = envResult.siteState
    val userParamDecls = lowering.declarations(siteState.resolvables)
    val envParamDecl   = formatClosureEnvParam(envResult.envStruct, envParamIdx, siteState)
    val allParamDecls =
      if userParamDecls.isEmpty then envParamDecl
      else s"$userParamDecls, $envParamDecl"

    val subState = siteState.copy(
      output                  = List.empty,
      entryPrologueOutput     = List.empty,
      nextRegister            = 0,
      insideLoopifiedFunction = false
    )
    val initialBodyState = subState.withRegister(envParamIdx + 1)

    val captureFieldOffset = if lambda.isMove then 1 else 0
    val (bodyState, captureScope) =
      emitCaptureLoads(
        envResult.envStruct,
        envParamIdx,
        envResult.captureTypes,
        initialBodyState,
        captureFieldOffset
      )
    for
      paramScope <- lowering.argumentScope
      referencesSelf <- lambdaReferencesBinding(lambda, bindingParam)
      (bodyStateWithSelf, selfScope) =
        if referencesSelf then
          emitRecursiveSelfClosure(fnName, envParamIdx, bodyState, bindingParam)
        else (bodyState, Map.empty)
      environmentScope = lambda.meta
        .flatMap(_.environmentParam)
        .flatMap(_.id)
        .map(_ -> ScopeEntry(envParamIdx, "RawPtr"))
        .toMap
      allScope = paramScope ++ captureScope ++ selfScope ++ environmentScope
      bodyRes <- compileExpr(lambda.body, bodyStateWithSelf, allScope)
      retLine =
        if returnType == "void" then "  ret void"
        else s"  ret $returnType ${bodyRes.operandStr}"
      finalSubState = bodyRes.state.emit(retLine).emit("}")
      header        = s"define internal $returnType @$fnName($allParamDecls) #0 {"
      fnBody        = renderFunctionLines(header, finalSubState).mkString("\n")
      mergedState = mergeDeferredBodyState(siteState, finalSubState)
        .addDeferredDefinition(fnBody)
    yield CompileResult(
      register = envResult.fpRegister,
      state    = mergedState,
      false,
      "Function",
      exitBlock = envResult.exitBlock
    )
  }

/** Resumes the enclosing body's output and register sequence while retaining module additions made
  * by a deferred body. In particular, dropping its adapter registry would make later value uses
  * emit duplicate adapters instead of reusing the existing entry.
  */
private def mergeDeferredBodyState(parent: CodeGenState, sub: CodeGenState): CodeGenState =
  sub.copy(
    output                  = parent.output,
    entryPrologueOutput     = parent.entryPrologueOutput,
    nextRegister            = parent.nextRegister,
    insideLoopifiedFunction = parent.insideLoopifiedFunction
  )

private def compileSelectionRef(
  ref:           Ref,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry]
): Either[CodeGenError, CompileResult] =
  ref.qualifier match
    case None =>
      CodeGenError(CodeGenReason.MissingSelectionQualifier(ref), ref.some).asLeft
    case Some(qualifier) =>
      compileTerm(qualifier, state, functionScope).flatMap { qualifierRes =>
        val baseTypeSpec = qualifier.typeSpec
        baseTypeSpec match
          case Some(baseType) =>
            resolveTypeStruct(baseType, state.resolvables) match
              case Some(structDef) =>
                val fieldIndex = ref.resolvedId match
                  case Some(id) => structDef.fields.indexWhere(_.id.contains(id))
                  // Native struct fields have names but no declaration IDs.
                  case None => structDef.fields.indexWhere(f => f.id.isEmpty && f.name == ref.name)
                if fieldIndex < 0 then
                  CodeGenError(CodeGenReason.UnknownSelectionField(ref), ref.some).asLeft
                else
                  val structTypeE = getLlvmType(baseType, qualifierRes.state)
                  val fieldType   = structDef.fields(fieldIndex).typeSpec
                  structTypeE.flatMap { structLlvmType =>
                    val baseValue = qualifierRes.operandStr
                    val fieldReg  = qualifierRes.state.nextRegister
                    val line =
                      emitExtractValue(fieldReg, structLlvmType, baseValue, fieldIndex)
                    getNominalTypeName(fieldType) match
                      case Right(typeName) =>
                        CompileResult(
                          fieldReg,
                          qualifierRes.state.withRegister(fieldReg + 1).emit(line),
                          false,
                          typeName,
                          qualifierRes.exitBlock
                        ).asRight
                      case Left(_) =>
                        CodeGenError(CodeGenReason.MissingSelectedFieldType(ref), ref.some).asLeft
                  }
              case None =>
                CodeGenError(CodeGenReason.NonStructSelection(ref), ref.some).asLeft
          case None =>
            CodeGenError(CodeGenReason.MissingSelectionBaseType(ref), ref.some).asLeft
      }

/** Compiles an expression.
  *
  * Dispatches based on the structure of the expression:
  *   - A single-term expression is compiled directly.
  *   - A binary operation (with exactly three terms: left, operator, right) is handled via
  *     compileBinaryOp.
  *   - A unary operation (with two terms: operator and argument) is handled via compileUnaryOp.
  *
  * @param expr
  *   the expression to compile
  * @param state
  *   the current code generation state
  * @param functionScope
  *   local bindings available in this body, as runtime operands or known callable targets
  * @return
  *   Either a CodeGenError or a CompileResult for the expression.
  */
def compileExpr(
  expr:          Expr,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry] = Map.empty
): Either[CodeGenError, CompileResult] = {
  expr.terms match {
    case List(term) =>
      compileTerm(term, state, functionScope)
    case List(left, op: Ref, right) if op.resolvedId.flatMap(state.resolvables.lookup).exists {
          case bnd: Bnd => bnd.meta.exists(_.arity == CallableArity.Binary)
          case _ => false
        } =>
      compileBinaryOp(op, left, right, state, functionScope)
    case List(op: Ref, arg) if op.resolvedId.flatMap(state.resolvables.lookup).exists {
          case bnd: Bnd => bnd.meta.exists(_.arity == CallableArity.Unary)
          case _ => false
        } =>
      compileUnaryOp(op, arg, state, functionScope)
    case _ =>
      CodeGenError(CodeGenReason.InvalidExpressionStructure, expr.some).asLeft
  }
}

/** Compiles a binary operation by evaluating both sides and then applying the operation.
  *
  * @param opRef
  *   the operator reference containing AST resolution information
  * @param left
  *   the left operand term
  * @param right
  *   the right operand term
  * @param state
  *   the current code generation state
  * @param functionScope
  *   local bindings available in this body, as runtime operands or known callable targets
  * @return
  *   Either a CodeGenError or a CompileResult with the updated state.
  */
def compileBinaryOp(
  opRef:         Ref,
  left:          Term,
  right:         Term,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry] = Map.empty
): Either[CodeGenError, CompileResult] =
  for
    leftCompileResult <- compileTerm(left, state, functionScope)
    rightCompileResult <- compileTerm(right, leftCompileResult.state, functionScope)
    result <- applyBinaryOp(opRef, left, leftCompileResult, rightCompileResult)
  yield result

/** Compiles a unary operation by evaluating the argument and then applying the operation.
  *
  * @param opRef
  *   the operator reference containing AST resolution information
  * @param arg
  *   the operand term
  * @param state
  *   the current code generation state
  * @param functionScope
  *   local bindings available in this body, as runtime operands or known callable targets
  * @return
  *   Either a CodeGenError or a CompileResult with the updated state.
  */
def compileUnaryOp(
  opRef:         Ref,
  arg:           Term,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry] = Map.empty
): Either[CodeGenError, CompileResult] =
  for
    argCompileResult <- compileTerm(arg, state, functionScope)
    result <- applyUnaryOp(opRef, arg, argCompileResult)
  yield result

/** Chooses call emission after collecting the full source argument list from nested applications. A
  * known local target with matching source arity calls its plain entry without an environment.
  * Arity includes Unit arguments even though they produce no LLVM operands. Other function values
  * use their closure entry and environment; resolved module callables retain their direct path.
  *
  * @param app
  *   the function application to compile
  * @param state
  *   the current code generation state
  * @param functionScope
  *   local bindings available in this body, as runtime operands or known callable targets
  * @return
  *   Either a CodeGenError or a CompileResult for the function application.
  */
def compileApp(
  app:           App,
  state:         CodeGenState,
  functionScope: Map[String, ScopeEntry] = Map.empty
): Either[CodeGenError, CompileResult] =
  val (fnOrLambda, allArgs) = ApplicationQueries.application(app)

  fnOrLambda match
    case lambda: Lambda =>
      compileLambdaApp(lambda, allArgs, state, functionScope, compileExpr)

    // A known entry can bypass operand emission, so check lexical scope before dispatch.
    case ref: Ref if ref.qualifier.isEmpty && !bindingAvailable(ref, state, functionScope) =>
      CodeGenError(CodeGenReason.MissingLocalBinding(ref), ref.some).asLeft

    case ref: Ref
        if ScopeEntry
          .callable(ref, functionScope)
          .exists(_.signature.paramTypes.size == allArgs.size) =>
      ScopeEntry
        .callable(ref, functionScope)
        .toRight(CodeGenError(CodeGenReason.MissingLocalCallableTarget, ref.some))
        .flatMap(compileLocalCallableCall(_, allArgs, state, functionScope))

    case ref: Ref
        if state.callableTargetAnalysis
          .target(ref)
          .flatMap(state.knownCallableEntries.get)
          .exists(_.definition.signature.paramTypes.size == allArgs.size) =>
      state.callableTargetAnalysis
        .target(ref)
        .toRight(CodeGenError(CodeGenReason.MissingProvenCallableTarget, ref.some))
        .flatMap(compileKnownCallableCall(_, ref, allArgs, state, functionScope))

    case ref: Ref =>
      val hasFunctionType =
        ref.typeSpec.exists(t => resolveToTypeFn(t, state.resolvables).isDefined)
      // Direct call only applies to refs that resolve to emitted callable symbols.
      // First-class function values, including globals stored as { fn_ptr, env_ptr }, must use
      // the shared indirect-call path.
      val isIndirect = hasFunctionType && !isDirectCallableRef(ref, state)
      if isIndirect then compileIndirectCall(ref, allArgs, app, state, functionScope, compileExpr)
      else
        getNativeOpTemplate(ref.resolvedId.flatMap(state.resolvables.lookup)) match
          case Some(tpl) =>
            compileNativeOp(ref, tpl, allArgs, app, state, functionScope, compileExpr)
          case None if isNullaryWithUnitArgs(ref, allArgs, state.resolvables) =>
            compileNullaryCall(ref, app, state)
          case None =>
            compileRegularCall(ref, allArgs, app, state, functionScope, compileExpr)
