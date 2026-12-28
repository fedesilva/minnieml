package mml.mmlclib.codegen.emitter

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.codegen.emitter.expression.{CompiledArg, compileCallableCall, getResolvedName}

/** Lower explicit destruction operands once, preserving field order and target ABI. */
def compileDestruction(
  node:  Destruction,
  state: CodeGenState,
  scope: Map[String, ScopeEntry]
): Either[CodeGenError, CompileResult] =
  compileExpr(node.operand, state, scope).flatMap { operand =>
    node match
      case d: DestroyClosure =>
        destroyClosureValue(operand.operandStr, d.targetId, operand.state, d)
          .map(st => CompileResult(0, st, false, "Unit", exitBlock = operand.exitBlock))
      case d: DisarmClosureEnvironment =>
        operand.state.resolvables.lookup(d.targetId) match
          case Some(binding: Bnd) =>
            val name     = getResolvedName(binding, operand.state)
            val declared = operand.state.withFunctionDeclaration(name, "void", List("ptr"))
            val updated  = declared.emit(s"  store ptr @$name, ptr ${operand.operandStr}")
            CompileResult(0, updated, false, "Unit", exitBlock = operand.exitBlock).asRight
          case _ => CodeGenError(CodeGenReason.MissingRawEnvironmentDestructor, d.some).asLeft
      case _: DispatchClosureDestructor =>
        val st        = operand.state
        val ptr       = operand.operandStr
        val cmp       = st.nextRegister
        val dtor      = cmp + 1
        val freeLabel = s"closure_free_${cmp}_dtor"
        val endLabel  = s"closure_free_${cmp}_end"
        val result = st
          .withRegister(dtor + 1)
          .emit(s"  %$cmp = icmp eq ptr $ptr, null")
          .emit(s"  br i1 %$cmp, label %$endLabel, label %$freeLabel")
          .emit(s"$freeLabel:")
          .emit(s"  %$dtor = load ptr, ptr $ptr")
          .emit(s"  call void %$dtor(ptr $ptr)")
          .emit(s"  br label %$endLabel")
          .emit(s"$endLabel:")
        CompileResult(0, result, false, "Unit", exitBlock = endLabel.some).asRight
      case d: DestroyClosureEnvironment =>
        operand.state.resolvables.lookupType(d.layoutId) match
          case Some(layout: TypeStruct) =>
            d.fields
              .foldLeft(operand.state.asRight[CodeGenError]) { (result, cleanup) =>
                result.flatMap { st =>
                  layout.fields.zipWithIndex.find(_._1.id.contains(cleanup.fieldId)) match
                    case Some((field, index)) =>
                      getLlvmType(field.typeSpec, st).flatMap { llvmType =>
                        val gep   = st.nextRegister
                        val value = gep + 1
                        val loaded = st
                          .withRegister(value + 1)
                          .emit(
                            emitGetElementPtr(
                              gep,
                              s"%struct.${layout.name}",
                              "ptr",
                              operand.operandStr,
                              List(("i32", "0"), ("i32", index.toString))
                            )
                          )
                          .emit(s"  %$value = load $llvmType, ptr %$gep")
                        cleanup match
                          case _: FieldCleanup.Closure =>
                            val environmentOnly = loaded.closureEnvironments
                              .get(d.layoutId)
                              .flatMap(_.storage(cleanup.fieldId))
                              .exists(_.isInstanceOf[CaptureStorage.Environment])
                            if environmentOnly then
                              callDestructor(cleanup.targetId, s"%$value", "ptr", loaded, d)
                            else destroyClosureValue(s"%$value", cleanup.targetId, loaded, d)
                          case _: FieldCleanup.Value =>
                            callDestructor(cleanup.targetId, s"%$value", llvmType, loaded, d)
                      }
                    case None => CodeGenError(CodeGenReason.MissingDestructionField, d.some).asLeft
                }
              }
              .flatMap { st =>
                callDestructor("stdlib::bnd::mml_free_raw", operand.operandStr, "ptr", st, d)
                  .map(done => CompileResult(0, done, false, "Unit", exitBlock = operand.exitBlock))
              }
          case _ => CodeGenError(CodeGenReason.MissingClosureLayout, d.some).asLeft
  }

/** Destroys the environment held in the second field of a function value. */
private[emitter] def destroyClosureValue(
  value:    String,
  targetId: String,
  state:    CodeGenState,
  node:     Term
): Either[CodeGenError, CodeGenState] =
  val reg = state.nextRegister
  val extracted = state
    .withRegister(reg + 1)
    .emit(emitExtractValue(reg, "{ ptr, ptr }", value, 1))
  callDestructor(targetId, s"%$reg", "ptr", extracted, node)

/** Calls a destructor by binding ID. Errors refer to the node that requires the destruction. */
private[emitter] def callDestructor(
  targetId: String,
  value:    String,
  llvmType: String,
  state:    CodeGenState,
  node:     Term
): Either[CodeGenError, CodeGenState] =
  state.resolvables.lookup(targetId) match
    case Some(binding: Bnd) =>
      for
        signature <- binding.typeSpec
          .flatMap(resolveToTypeFn(_, state.resolvables))
          .toRight(CodeGenError(CodeGenReason.MissingDestructionTargetType, node.some))
        result <- compileCallableCall(
          Ref(node.source, binding.name, resolvedId = targetId.some, typeSpec = binding.typeSpec),
          List(CompiledArg(value, llvmType, signature.paramTypes.head.some)),
          signature.returnType.some,
          state
        )
      yield result.state
    case _ => CodeGenError(CodeGenReason.MissingDestructionTarget, node.some).asLeft
