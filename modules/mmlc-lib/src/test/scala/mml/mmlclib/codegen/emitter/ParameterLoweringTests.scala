package mml.mmlclib.codegen.emitter

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.DeclarationQueries
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.test.ast.{callRootReference, collectModuleTerms, onlyUserLambda}
import mml.mmlclib.util.error.print.diagnosticMessage

class ParameterLoweringTests extends BaseEffFunSuite:

  private val source = SourceOrigin.Synth
  private val unit   = TypeRef(source, "Unit")
  private val int    = TypeRef(source, "Int")

  private def parameter(name: String, tpe: Type): FnParam =
    FnParam(source, Name.synth(name), typeSpec = tpe.some, id = s"id-$name".some)

  private def lambda(params: FnParam*): Lambda =
    Lambda(source, params.toList, Expr(source, List(LiteralUnit(source, unit.some))), Nil)

  private def value[A](result: Either[CodeGenError, A]): A =
    result match
      case Right(result) => result
      case Left(error) => fail(diagnosticMessage(error))

  test("Unit erasure retains source identity and runtime register positions") {
    val params = List(
      parameter("u", unit),
      parameter("x", int),
      parameter("v", unit),
      parameter("y", int),
      parameter("w", unit)
    )
    val lowered =
      value(ParameterLowering.from(lambda(params*), List("void", "i32", "void", "i32", "void")))
    val scope = value(lowered.scope(List(8, 9)))
    assertEquals(lowered.sourceIndices, List(1, 3))
    assertEquals(lowered.declarations(ResolvablesIndex()), "i32 %0, i32 %1")
    assertEquals(scope.keySet, params.flatMap(_.id).toSet)
    assertEquals(scope("id-x"), ScopeEntry(8, "Int"))
    assertEquals(scope("id-y"), ScopeEntry(9, "Int"))
    val result =
      value(compileTerm(Ref(source, "renamed", resolvedId = params.head.id), CodeGenState(), scope))
    assertEquals(result.typeName, "Unit")
    assert(result.isLiteral)
    assertEquals(result.state.output, Nil)
    assertEquals(result.state.nextRegister, 0)
  }

  test("nullary signatures do not invent a lexical Unit parameter") {
    val lowered = value(ParameterLowering.from(lambda(), List("void")))
    assertEquals(lowered.parameters, Nil)
    assertEquals(value(lowered.scope(Nil)), Map.empty[String, ScopeEntry])
    assertEquals(lowered.declarations(ResolvablesIndex()), "")
  }

  test("parameter and register count mismatches return codegen errors") {
    val body     = lambda(parameter("u", unit))
    val mismatch = ParameterLowering.from(body, Nil).swap.toOption
    assertEquals(mismatch.flatMap(_.node), body.some)
    val lowered = value(ParameterLowering.from(body, List("void")))
    assert(lowered.scope(List(0)).isLeft)
    assert(ParameterLowering.from(lambda(), List("i32")).isLeft)
  }

  test("computed parameter types take precedence and absent types are diagnosed") {
    val inferred = parameter("x", int).copy(typeAsc = unit.some)
    val lowered  = value(ParameterLowering.from(lambda(inferred), List("i32")))
    assertEquals(value(lowered.scope(List(2)))("id-x"), ScopeEntry(2, "Int"))
    val ascribed = inferred.copy(typeSpec = none, typeAsc = int.some)
    val fallback = value(ParameterLowering.from(lambda(ascribed), List("i32")))
    assertEquals(value(fallback.scope(List(2)))("id-x"), ScopeEntry(2, "Int"))
    val missing = inferred.copy(typeSpec = none, typeAsc = none)
    val invalid = value(ParameterLowering.from(lambda(missing), List("i32")))
    assertEquals(invalid.scope(List(2)).swap.toOption.flatMap(_.node), missing.some)
  }

  test("missing and unresolved IDs cannot select a same-named value or callee") {
    val local = parameter("u", unit)
    val state = CodeGenState(resolvables = ResolvablesIndex().updated(local))
    val references = List(
      Ref(source, "u", typeSpec = unit.some, resolvedId = local.id),
      Ref(source, "u", typeSpec = unit.some),
      Ref(source, "u", typeSpec = unit.some, resolvedId = "absent".some)
    )
    references.foreach { ref =>
      val unrelated = Map("u" -> ScopeEntry(1, "Int"))
      val call      = App(source, ref, Expr(source, List(LiteralUnit(source, unit.some))))
      List(compileTerm(ref, state, unrelated), compileApp(call, state, unrelated)).foreach:
        result =>
          val error = result.swap.toOption
          assertEquals(error.flatMap(_.node), ref.some)
          assertEquals(error.map(_.reason), CodeGenReason.MissingLocalBinding(ref).some)
    }
  }

  test("a proven callable target still requires its local binding"):
    semNotFailed("fn run(): Int = let f = { x: Int -> x; }; f 42;;").map: module =>
      val id = resolvedBindingId(module, "run", "f")
      val (call, ref) = collectModuleTerms(module) { case app: App => app }
        .flatMap(app => callRootReference(app).map(app -> _))
        .find(_._2.resolvedId.contains(id))
        .getOrElse(fail("Expected a call to f"))
      val targets = CallableTargetAnalysis.analyze(module)
      val target  = targets.target(ref).getOrElse(fail("Expected a proven target"))
      val initial = CodeGenState(resolvables = module.resolvables, callableTargetAnalysis = targets)
      val state   = initial.copy(knownCallableEntries = KnownCallableEntry.allocate(initial))
      val entry   = state.knownCallableEntries(target)
      assert(!entry.needsEnvironment)
      assertEquals(entry.definition.signature.paramTypes.size, 1)
      val binding = ScopeEntry.KnownCallable(id, target, "null")
      assert(compileApp(call, state, Map(id -> binding)).isRight)
      val missing = compileApp(call, state, Map("f" -> binding)).swap.toOption
      assertEquals(missing.map(_.reason), CodeGenReason.MissingLocalBinding(ref).some)

  /** Provides the physical layout and LLVM type registration for isolated closure emission. */
  private def captureFixture(
    module: Module,
    lambda: Lambda
  ): (ClosureEnvironmentLayout, CodeGenState) =
    val id       = lambda.meta.flatMap(_.envLayoutId).getOrElse(fail("Missing environment"))
    val concrete = DeclarationQueries.executableModule(module)
    val targets  = CallableTargetAnalysis.analyze(concrete)
    val plans    = value(ClosureEnvironmentLayout.analyze(concrete, targets))
    val plan     = plans(id)
    val struct   = s"struct.${plan.layout.name}"
    val initial = CodeGenState(
      resolvables            = module.resolvables.updatedAllTypes(plans.values.map(_.layout)),
      closureEnvironments    = plans,
      callableTargetAnalysis = targets
    )
    val fields = plan.layout.fields.toList.map(field => value(getLlvmType(field.typeSpec, initial)))
    val state  = initial.withNativeType(struct, emitTypeDefinition(struct, fields))
    (plan, state.copy(knownCallableEntries = KnownCallableEntry.allocate(state)))

  test("same-named captures store distinct operands in layout order"):
    val code = """
      fn force(f: Unit -> Int): Int = f ();;
      fn run(a: Int, b: Int): Int = force { a + b; };;
    """
    semNotFailed(code).map: module =>
      val original        = onlyUserLambda(module).getOrElse(fail("Expected one closure"))
      val (plan, initial) = captureFixture(module, original)
      val slots = plan.captures.map: slot =>
        slot.copy(capture = Capture.CapturedRef(slot.capture.ref.copy(name = "same")))
      val scope = slots
        .zip(List(11, 22))
        .map: (slot, n) =>
          val key = slot.capture.ref.resolvedId.getOrElse(fail("Missing capture ID"))
          key -> ScopeEntry(n, "Int", isLiteral = true)
        .toMap
      assertEquals(scope.size, 2)
      val id = plan.layout.id.getOrElse(fail("Missing layout ID"))
      val state = initial.copy(
        closureEnvironments = initial.closureEnvironments.updated(id, plan.copy(captures = slots))
      )
      val closure = original.copy(captures = slots.map(_.capture))
      val emitted = value(compileTerm(closure, state, scope))
      val stores = emitted.state.output.reverse
        .map(_.trim)
        .collect:
          case s"store i32 $operand, ${_}" => operand
      assertEquals(stores, List("11", "22"))

  test("a storage-free Unit capture still requires its lexical ID"):
    val code = """
      fn force(f: Unit -> Unit): Unit = f ();;
      fn run(u: Unit): Unit = force { u; };;
    """
    semNotFailed(code).map: module =>
      val closure       = onlyUserLambda(module).getOrElse(fail("Expected one closure"))
      val (plan, state) = captureFixture(module, closure)
      assertEquals(plan.captures.map(_.storage), List(CaptureStorage.UnitValue))
      val ref   = plan.captures.head.capture.ref
      val entry = ScopeEntry(0, "Unit", isLiteral = true)
      val key   = ref.resolvedId.getOrElse(fail("Missing capture ID"))
      assert(compileTerm(closure, state, Map(key -> entry)).isRight)
      val error = compileTerm(closure, state, Map(ref.name -> entry)).swap.toOption
      assertEquals(error.map(_.reason), CodeGenReason.MissingLocalBinding(ref).some)

  test("a partial application still requires its statically known local callee"):
    val code = """
      fn run(dummy: Int): Int -> Int =
        let add = { x: Int, y: Int -> x + y; };
        add dummy;
      ;
    """
    semNotFailed(code).map: module =>
      val partials = collectModuleTerms(module):
        case lambda: Lambda if lambda.meta.exists(_.isPartialApplication) => lambda

      val closure =
        partials.find(_.captures.nonEmpty).getOrElse(fail("Expected a partial application"))
      val (plan, state) = captureFixture(module, closure)
      val callee = plan.captures
        .collectFirst:
          case PlannedCapture(capture, _, CaptureStorage.Static(_)) => capture.ref
        .getOrElse(fail("Expected a static callee"))
      assertEquals(callee.resolvedId, resolvedBindingId(module, "run", "add").some)
      val payload = plan.runtimeCaptures
        .flatMap: slot =>
          slot.capture.ref.resolvedId.map(_ -> ScopeEntry(7, "Int", isLiteral = true))
        .toMap
      val error = compileTerm(closure, state, payload).swap.toOption
      assertEquals(error.map(_.reason), CodeGenReason.MissingLocalBinding(callee).some)
