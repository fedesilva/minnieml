package mml.mmlclib.compiler

import cats.effect.IO
import mml.mmlclib.ast.{LinkEntry, Module}
import mml.mmlclib.codegen.ClangTarget
import mml.mmlclib.errors.{CompilationError, CompilerWarning, DiagnosticStore}
import mml.mmlclib.parser.{ParserError, SourceInfo}
import mml.mmlclib.semantic.{BindingIdSupply, ProtocolRegistry, SemanticError}

final case class Timing(stage: String, name: String, durationNanos: Long)

final case class Counter(stage: String, name: String, value: Long)

case class CompilerState(
  module:         Module,
  sourceInfo:     SourceInfo,
  config:         CompilerConfig,
  diagnostics:    DiagnosticStore,
  warnings:       Vector[CompilerWarning],
  timings:        Vector[Timing],
  counters:       Vector[Counter]     = Vector.empty,
  entryPoint:     Option[String]      = None,
  canEmitCode:    Boolean             = false,
  llvmIr:         Option[String]      = None,
  nativeResult:   Option[Int]         = None,
  resolvedTriple: Option[String]      = None,
  clangTarget:    Option[ClangTarget] = None,
  bindingIds:     BindingIdSupply     = BindingIdSupply(),
  linkEntries:    List[LinkEntry]     = Nil,
  protocols:      ProtocolRegistry    = ProtocolRegistry.empty,
  checkedModule:  Option[Module]      = None
):
  /** Checked source and specialized signatures before executable lowering. */
  def sourceModule: Module = checkedModule.getOrElse(module)

  def errors: Vector[CompilationError] = diagnostics.errors

  def visibleErrors: Vector[CompilationError] = diagnostics.visibleErrors

  def addErrors(newErrors: List[CompilationError]): CompilerState =
    copy(diagnostics = DiagnosticStore.reportAll(newErrors).runS(diagnostics).value)

  def addError(error: CompilationError): CompilerState =
    copy(diagnostics = diagnostics.emit(error)._1)

  def addWarnings(newWarnings: List[CompilerWarning]): CompilerState =
    copy(warnings = warnings ++ newWarnings)

  def addWarning(warning: CompilerWarning): CompilerState =
    copy(warnings = warnings :+ warning)

  def withModule(newModule: Module): CompilerState =
    copy(module = newModule)

  def withSourceInfo(info: SourceInfo): CompilerState =
    copy(sourceInfo = info)

  def withConfig(newConfig: CompilerConfig): CompilerState =
    copy(config = newConfig)

  def withEntryPoint(name: String): CompilerState =
    copy(entryPoint = Some(name))

  def withCanEmitCode(can: Boolean): CompilerState =
    copy(canEmitCode = can)

  def withLlvmIr(ir: String): CompilerState =
    copy(llvmIr = Some(ir))

  def withNativeResult(code: Int): CompilerState =
    copy(nativeResult = Some(code))

  def withResolvedTriple(triple: String): CompilerState =
    copy(resolvedTriple = Some(triple))

  def addTiming(stage: String, name: String, durationNanos: Long): CompilerState =
    copy(timings = timings :+ Timing(stage, name, durationNanos))

  def addCounter(stage: String, name: String, value: Long): CompilerState =
    copy(counters = counters :+ Counter(stage, name, value))

  def addCounters(newCounters: List[Counter]): CompilerState =
    copy(counters = counters ++ newCounters)

  def semanticErrors: Vector[SemanticError] =
    errors.collect { case err: SemanticError => err }

  def parserErrors: Vector[ParserError] =
    errors.collect { case err: ParserError => err }

  def hasErrors: Boolean =
    errors.nonEmpty

object CompilerState:
  def empty(module: Module, sourceInfo: SourceInfo, config: CompilerConfig): CompilerState =
    CompilerState(
      module      = module,
      sourceInfo  = sourceInfo,
      config      = config,
      diagnostics = DiagnosticStore(),
      warnings    = Vector.empty,
      timings     = Vector.empty,
      counters    = Vector.empty
    )

  def timed[A](
    stage: String,
    name:  String
  )(
    f: CompilerState => (CompilerState, A)
  ): CompilerState => (CompilerState, A) =
    state =>
      val start       = System.nanoTime()
      val (next, res) = f(state)
      val duration    = System.nanoTime() - start
      (next.addTiming(stage, name, duration), res)

  def timePhase(
    stage: String,
    name:  String
  )(
    f: CompilerState => CompilerState
  ): CompilerState => CompilerState =
    state =>
      val start    = System.nanoTime()
      val next     = f(state)
      val duration = System.nanoTime() - start
      next.addTiming(stage, name, duration)

  def timePhaseIO(
    stage: String,
    name:  String
  )(
    f: CompilerState => IO[CompilerState]
  ): CompilerState => IO[CompilerState] =
    state =>
      val start = System.nanoTime()
      f(state).map { next =>
        val duration = System.nanoTime() - start
        next.addTiming(stage, name, duration)
      }
