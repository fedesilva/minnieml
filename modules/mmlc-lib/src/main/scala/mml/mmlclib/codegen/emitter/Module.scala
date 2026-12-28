package mml.mmlclib.codegen.emitter

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{ApplicationQueries, MemoryFunctions, NativeTypeQueries}
import mml.mmlclib.codegen.emitter.abis.NativeAbiPlan
import mml.mmlclib.codegen.emitter.alias.AliasScopeEmitter
import mml.mmlclib.codegen.emitter.tbaa.TbaaEmitter
import mml.mmlclib.codegen.{EntryPoint, TargetAbi, TargetAttributes}
import mml.mmlclib.errors.CompilerWarning

/** Holds the emitted module text and warnings accumulated while emitting its members. */
case class EmitResult(ir: String, warnings: List[CompilerWarning])

/** Emits the final typed module after semantic transformations have resolved bindings and captures.
  * Local callable analysis runs before member emission because later uses determine whether an
  * earlier binding gets a plain entry. targetAbi controls native calls; targetAttributes supplies
  * the data layout and CPU attributes for the emitted module.
  *
  * @param entryPoint
  *   the mangled entry function name when producing a binary
  */
def emitModule(
  module:           Module,
  entryPoint:       Option[String],
  targetTriple:     String,
  targetAbi:        TargetAbi,
  targetAttributes: TargetAttributes,
  emitAliasScopes:  Boolean,
  sanitizeAddress:  Boolean
): Either[CodeGenError, EmitResult] = {
  if targetAbi == TargetAbi.Default && targetTriple.nonEmpty then
    return CodeGenError(CodeGenReason.UnsupportedTargetAbi(targetTriple)).asLeft

  unloweredByName(module) match
    case Some(node) => return CodeGenError(CodeGenReason.UnloweredByName, node.some).asLeft
    case None => ()

  val targets = CallableTargetAnalysis.analyze(module)
  val locals  = LocalCallableAnalysis.analyze(module, targets)
  ClosureEnvironmentLayout.analyze(module, targets).flatMap { environments =>
    emitPlannedModule(
      module,
      entryPoint,
      targetTriple,
      targetAbi,
      targetAttributes,
      emitAliasScopes,
      sanitizeAddress,
      targets,
      locals,
      environments
    )
  }
}

/** Finds the first executable parameter or call that still requires deferred evaluation. Emitting
  * such a call as an ordinary application would run its argument unconditionally. Each App supplies
  * one argument to the first remaining input of its callee.
  */
private def unloweredByName(module: Module): Option[AstNode] =

  def visit(term: Term): Option[AstNode] =
    val pending = term match
      case lambda:  Lambda => lambda.params.find(_.evaluation == Evaluation.ByName)
      case binding: BindOwnership =>
        // Mixed ownership can replace an immediate lambda application with BindOwnership.
        // The value parameter retains the argument's mode. The witness tracks ownership.
        Option.when(binding.valueParam.evaluation == Evaluation.ByName)(binding.valueParam)
      case app: App =>
        ApplicationQueries
          .signature(app.fn, module.resolvables)
          .collect:
            case fn if fn.parameters.head.evaluation == Evaluation.ByName => app
      case _ => none

    pending.orElse(TermTraversal.children(term).iterator.flatMap(visit).nextOption())

  module.members.iterator.collect { case bnd: Bnd => bnd.value }.flatMap(visit).nextOption()

private def emitPlannedModule(
  module:           Module,
  entryPoint:       Option[String],
  targetTriple:     String,
  targetAbi:        TargetAbi,
  targetAttributes: TargetAttributes,
  emitAliasScopes:  Boolean,
  sanitizeAddress:  Boolean,
  targets:          CallableTargetAnalysis,
  locals:           LocalCallableAnalysis,
  environments:     Map[String, ClosureEnvironmentLayout]
): Either[CodeGenError, EmitResult] = {
  // Intrinsic arrays have no native TypeDef. Every element type uses the same LLVM header.
  val plannedState = CodeGenState(
    callableTargetAnalysis = targets,
    closureEnvironments    = environments,
    nativeTypes            = Map(ArrayHeader.name -> ArrayHeader.definition),
    nextAnonFnId           = targets.definitions.size,
    localCallableAnalysis  = locals,
    moduleName             = module.name,
    targetAbi              = targetAbi,
    layout                 = TargetLayout(targetAttributes.dataLayout),
    resolvables            = module.resolvables.updatedAllTypes(environments.values.map(_.layout)),
    emitAliasScopes        = emitAliasScopes
  ).withModuleHeader(module.name, targetTriple)

  val initialState =
    plannedState.copy(knownCallableEntries = KnownCallableEntry.allocate(plannedState))

  // Collect all TypeDef members with native type specifications
  val typeDefs = module.members.collect {
    case td: TypeDef if td.typeSpec.exists(_.isInstanceOf[NativeType]) =>
      td
  }

  val typeStructs = module.members.collect { case ts: TypeStruct =>
    ts.id.flatMap(environments.get).fold(ts)(_.layout)
  }

  // Each named native struct gets its own LLVM definition and type-based alias analysis
  // (TBAA) identity, even when another struct has the same layout.
  val stateWithTypes = typeDefs.foldLeft(initialState.asRight[CodeGenError]) { (stateE, typeDef) =>
    stateE.flatMap { state =>
      typeDef.typeSpec match {
        // Only emit definitions for native structs
        case Some(nativeStruct: NativeStruct) =>
          nativeTypeToLlvmDef(typeDef.name, nativeStruct, state).flatMap { llvmTypeDef =>
            val stateWithType = state.copy(
              nativeTypes = state.nativeTypes + (s"struct.${typeDef.name}" -> llvmTypeDef)
            )
            // Register TBAA struct node for this type
            TbaaEmitter.ensureTbaaStructForTypeDef(typeDef, stateWithType)
          }
        // Other native types (primitives, pointers) are ignored here
        case _ => state.asRight
      }
    }
  }

  val stateWithStructTypes =
    typeStructs.foldLeft(stateWithTypes) { (stateE, typeStruct) =>
      stateE.flatMap { state =>
        val fieldResults = typeStruct.fields.toList.map { field =>
          getLlvmType(field.typeSpec, state).map((field.name, _))
        }
        val errors = fieldResults.collect { case Left(err) => err }
        if errors.nonEmpty then
          Left(
            CodeGenError(CodeGenReason.StructFieldErrors(errors))
          )
        else
          val llvmFields  = fieldResults.collect { case Right((_, t)) => t }
          val llvmTypeDef = emitTypeDefinition(s"struct.${typeStruct.name}", llvmFields)
          val stateWithType = state.copy(
            nativeTypes = state.nativeTypes + (s"struct.${typeStruct.name}" -> llvmTypeDef)
          )
          TbaaEmitter.ensureTbaaStructForTypeStruct(typeStruct, stateWithType)
      }
    }

  // Process all members using the state that includes type definitions
  val processedState = stateWithStructTypes.flatMap { stateWithTypeDefs =>
    module.members
      .foldLeft(stateWithTypeDefs.asRight[CodeGenError]) { (stateE, member) =>
        stateE.flatMap { state =>
          member match {
            case bnd: Bnd => emitBinding(bnd, state)
            case _ => state.asRight
          }
        }
      }
  }

  // Add synthesized main if entry point is provided
  val stateWithMain = processedState.flatMap { state =>
    entryPoint match
      case Some(ep) => emitSynthesizedMain(ep, module, state)
      case None => state.asRight
  }

  // Construct the final output with all components in the proper order
  stateWithMain.map { finalState =>
    val attributes =
      (List(targetAttributes.llvm) ++ Option.when(sanitizeAddress)("sanitize_address"))
        .filter(_.nonEmpty)
        .mkString(" ")
    // Assemble the full output in the correct order
    val output = new StringBuilder()

    // 1. Module header
    finalState.moduleHeader.foreach(output.append)
    output.append(s"target datalayout = \"${targetAttributes.dataLayout}\"\n\n")

    // 2. Type definitions
    if finalState.nativeTypes.nonEmpty then
      output.append("; Native type definitions\n")
      finalState.nativeTypes.values.foreach(typeDef => output.append(typeDef).append('\n'))
      output.append('\n')

    // 3. String constants
    if finalState.stringConstants.nonEmpty then
      output.append("; String constants\n")
      finalState.stringConstants.values.foreach { constant =>
        output.append(
          s"@${constant.name} = private constant [${constant.byteLength} x i8] " +
            s"c\"${constant.escapedBytes}\", align 1\n"
        )
      }
      output.append('\n')

    // 4. Function declarations
    if finalState.functionDeclarations.nonEmpty then
      output.append("; External functions\n")
      finalState.functionDeclarations.values.foreach(decl => output.append(decl).append('\n'))
      output.append('\n')

    // 5. Function definitions and other code
    output.append(finalState.output.reverse.mkString("\n"))

    // 5b. Deferred definitions (expression-position lambdas)
    if finalState.deferredDefinitions.nonEmpty then
      output.append("\n")
      finalState.deferredDefinitions.reverse.foreach(d => output.append(d).append("\n"))

    // 6. Attributes
    if attributes.nonEmpty then output.append(s"\nattributes #0 = { $attributes }")
    output.append(s"\nattributes #1 = { inlinehint $attributes }\n")

    // 6. Global initializers
    if finalState.initializers.nonEmpty then
      // Optimization can reorder constructors that share a priority. An initializer can read an
      // earlier global, so one constructor runs all of them in source order.
      val calls = finalState.initializers.reverse.map(name => s"  call void @$name()")
      output.append(
        s"""
           |define internal void @_init_globals() #0 {
           |${calls.mkString("\n")}
           |  ret void
           |}
           |
           |@llvm.global_ctors = appending global [1 x { i32, void ()*, i8* }] [
           |  { i32, void ()*, i8* } { i32 65535, void ()* @_init_globals, i8* null }
           |]
           |""".stripMargin
      )

    // 7. TBAA Metadata
    if finalState.aliasScopeOutput.nonEmpty then
      output.append("\n; Alias Scope Metadata\n")
      output.append(finalState.aliasScopeOutput.reverse.mkString("\n"))
      output.append('\n')

    if finalState.tbaaOutput.nonEmpty then
      output.append("\n; TBAA Metadata\n")
      output.append(finalState.tbaaOutput.reverse.mkString("\n"))
      output.append('\n')

    // Return IR and any accumulated warnings
    EmitResult(output.toString(), finalState.warnings.reverse)
  }
}

/** Emits a binding (variable declaration) or function/operator.
  *
  * Lambda bindings go through function emission. Other bindings use static values or initializer
  * functions, except Unit literals, which need no storage.
  *
  * @param bnd
  *   the binding to emit
  * @param state
  *   the current code generation state (before emitting the binding)
  * @return
  *   Either a CodeGenError or the updated CodeGenState.
  */
private def emitBinding(bnd: Bnd, state: CodeGenState): Either[CodeGenError, CodeGenState] = {
  // Check if this is a function/operator (Bnd with Lambda)
  bnd.value.terms match {
    case List(lambda: Lambda) if bnd.meta.isDefined =>
      // This is a function or operator with meta - emit as function
      emitBndLambda(bnd, lambda, state)
    case List(lambda: Lambda) =>
      // Lambda without meta (e.g., from eta-expansion of partial application)
      // Emit as a function using the Bnd's name
      emitBndLambda(bnd, lambda, state)
    case _ =>
      // Regular value binding
      emitValueBinding(bnd, state)
  }
}

/** Emits a Bnd(Lambda) as a function definition.
  */
private def emitBndLambda(
  bnd:    Bnd,
  lambda: Lambda,
  state:  CodeGenState
): Either[CodeGenError, CodeGenState] = {
  val fnName = bnd.name
  val fnTypeE = bnd.typeSpec
    .collect { case t: TypeFn => t }
    .toRight(
      CodeGenError(CodeGenReason.MissingFunctionType(bnd), Some(bnd))
    )

  fnTypeE.flatMap { fnType =>
    val returnTypeE = getLlvmType(fnType.returnType, state)
    val paramTypesE = fnType.paramTypes.traverse(getLlvmType(_, state))

    (returnTypeE, paramTypesE).tupled.flatMap { case (returnType, paramTypes) =>
      // Filter out void/Unit params - they can't be passed in LLVM
      val filteredParamTypes = paramTypes.filter(_ != "void")

      lambda.body.terms match {
        case List(native: NativeImpl)
            if native.nativeTpl.isDefined && bnd.visibility != Visibility.Public =>
          state.asRight

        case List(native: NativeImpl) if native.nativeTpl.isEmpty =>
          NativeAbiPlan.classify(returnType, filteredParamTypes, state).map { plan =>
            val abiReturnType   = plan.returnType
            val finalParamTypes = plan.parameterTypes

            // Add noalias for functions that allocate and return a pointer type
            // Check both the NativeImpl memEffect (stdlib) and the return type's own
            // memEffect (user-defined types like @metal:repr[t=*i8, mem=heap])
            val returnNativeType =
              NativeTypeQueries.resolveNativeType(fnType.returnType, state.resolvables)

            val isAllocatingPointerReturn = returnNativeType.exists { nativeType =>
              NativeTypeQueries.isPointerNativeType(nativeType) &&
              (native.memEffect
                .contains(MemEffect.Alloc) || nativeType.memEffect.contains(MemEffect.Alloc))
            }

            val finalReturnType =
              if isAllocatingPointerReturn then s"noalias $abiReturnType"
              else abiReturnType

            val declaredName = native.nativeSymbol.getOrElse(fnName)
            state.withFunctionDeclaration(declaredName, finalReturnType, finalParamTypes)
          }

        case _ =>
          val emittedName = state.mangleName(fnName)
          val linkage     = bindingLinkage(bnd.visibility)
          compileBndLambda(
            bnd,
            lambda,
            state,
            returnType,
            paramTypes.toList,
            emittedName,
            linkage
          )
      }
    }
  }
}

/** Emit a module value with the binding's visibility. Int, Bool and String literals have static
  * initializers. Other stored values, including floating-point literals, are written by module
  * initializer functions. Unit initializers run for their effects and require no storage.
  */
private def emitValueBinding(bnd: Bnd, state: CodeGenState): Either[CodeGenError, CodeGenState] =
  val name = state.mangleName(bnd.name)

  def emitStatic(
    current:     CodeGenState,
    value:       String,
    missingType: => CodeGenReason
  ): Either[CodeGenError, CodeGenState] =
    for
      spec <- bnd.typeSpec.toRight(CodeGenError(missingType, bnd.some))
      typ <- getLlvmType(spec, current)
    yield current.emit(emitGlobalVariable(name, typ, bnd.visibility, value.some))

  bnd.value.terms match
    case List(lit: LiteralString) =>
      val (current, bytes) = state.addStringConstant(lit.value)
      val value            = s"{ i32 ${bytes.byteLength}, ptr @${bytes.name} }"
      emitStatic(current, value, CodeGenReason.MissingStringBindingType(bnd))

    case List(lit: LiteralInt) =>
      emitStatic(state, lit.value.toString, CodeGenReason.MissingIntBindingType(bnd))

    case List(lit: LiteralBool) =>
      emitStatic(state, lit.value.toString, CodeGenReason.MissingBoolBindingType(bnd))

    case List(_: LiteralUnit) => state.asRight

    case _ =>
      val initFnName = s"_init_global_$name"

      for
        // Report expression errors first. Only the initializer body may contain instructions.
        _ <- compileExpr(bnd.value, state)
        spec <- bnd.typeSpec.toRight(CodeGenError(CodeGenReason.MissingBindingType(bnd), bnd.some))
        typ <- getLlvmType(spec, state)

        declared =
          if typ == "void" then state
          else state.emit(emitGlobalVariable(name, typ, bnd.visibility, None))
        entry = declared
          .emit(s"define internal void @$initFnName() #0 {")
          .emit("entry:")
        result <- compileExpr(bnd.value, entry.withRegister(0))
      yield
        val initialized =
          if typ == "void" then result.state
          else
            val (current, alias, noalias) = AliasScopeEmitter.getAliasScopeTags(spec, result.state)
            current.emit(
              emitStore(result.operandStr, typ, s"@$name", aliasScope = alias, noalias = noalias)
            )
        initialized
          .emit("  ret void")
          .emit("}")
          .emit("")
          .addInitializer(initFnName)

/** Emits the C entry point. If the source `main` takes arguments, the wrapper copies them into an
  * `Array String` that `main` borrows. After the call, the wrapper flushes output and destroys any
  * argument array. It returns zero for Unit or the integer result as a 32-bit exit status.
  */
private def emitSynthesizedMain(
  entryPoint: String,
  module:     Module,
  state:      CodeGenState
): Either[CodeGenError, CodeGenState] =
  val returnType = mainReturnType(module, state)
  val returnsInt = returnType != "void"
  val arguments =
    EntryPoint.find(module).flatMap((_, lambda) => EntryPoint.arguments(lambda, module))
  for
    conversion <- arguments.traverse { array =>
      for
        plan <- NativeAbiPlan.classify(ArrayHeader.llvmType, List("i32", "ptr"), state)
        free <- MemoryFunctions
          .free(array, module.resolvables)
          .toRight(CodeGenError(CodeGenReason.MissingDestructionTarget, array.some))
      yield (plan, state.mangleName(free.name))
    }
    flushPlan <- NativeAbiPlan.classify("void", Nil, state)
  yield
    val entry = flushPlan
      .declare("mml_sys_flush", state)
      .withRegister(2)
      .emit("define i32 @main(i32 %0, ptr %1) #0 {")
      .emit("entry:")
    val (userArgs, beforeCall) =
      conversion match
        case Some((plan, _)) =>
          val (reg, emitted) = plan.emitCall(
            "mml_args_to_array",
            List("%0", "%1"),
            plan.declare("mml_args_to_array", entry)
          )
          (List((plan.result.sourceType, s"%$reg")), emitted)
        case None => (Nil, entry)
    val resultReg = beforeCall.nextRegister
    val called =
      if returnsInt then
        beforeCall
          .withRegister(resultReg + 1)
          .emit(emitCall(resultReg.some, returnType.some, entryPoint, userArgs))
      else beforeCall.emit(emitCall(none, none, entryPoint, userArgs))
    val flushed = flushPlan.emitCall("mml_sys_flush", Nil, called)._2
    val cleaned = conversion.fold(flushed) { case (_, free) =>
      flushed.emit(emitCall(none, none, free, userArgs))
    }
    val exited =
      if returnType == "i64" then
        val exitReg = cleaned.nextRegister
        cleaned
          .withRegister(exitReg + 1)
          .emit(s"  %$exitReg = trunc i64 %$resultReg to i32")
          .emit(s"  ret i32 %$exitReg")
      else if returnsInt then cleaned.emit(s"  ret i32 %$resultReg")
      else cleaned.emit("  ret i32 0")
    exited.emit("}").emit("")

/** Returns the validated LLVM result type of the entry point. */
private def mainReturnType(module: Module, state: CodeGenState): String =
  EntryPoint
    .find(module)
    .flatMap { (bnd, _) =>
      bnd.typeSpec.flatMap {
        case fnType: TypeFn => getLlvmType(fnType.returnType, state).toOption
        case TypeScheme(_, _, bodyType: TypeFn) =>
          getLlvmType(bodyType.returnType, state).toOption
        case _ => none
      }
    }
    .getOrElse("void")
