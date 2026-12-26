package mml.mmlclib.semantic

import cats.effect.IO
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{ApplicationQueries, DestructionTargets, TypeQueries}
import mml.mmlclib.codegen.CompilationMode
import mml.mmlclib.compiler.PreCodegenValidator
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.test.ast.termReference

class ByNameTests extends BaseEffFunSuite:

  private def binding(module: Module, name: String): Bnd =
    module.members.collectFirst { case b: Bnd if b.name == name => b }.getOrElse(fail(name))

  private def elaborated(source: String): IO[Module] =
    semStateNotFailed(source).map: state =>
      ByNameElaborator.rewriteModule(state.withModule(state.sourceModule)).module

  test("only whole by-name arguments forward the existing thunk by ID"):
    val source = """
      fn inner(=> p: Int) = p;;
      fn outer(=> x: Int) = inner (x) + inner (x + 1);;
    """
    elaborated(source).map: module =>
      val outer = binding(module, "outer")
      val inner = binding(module, "inner")
      val id    = resolvedBindingId(module, "outer", "x")
      val arguments = ApplicationQueries
        .applications(outer.value)
        .map(ApplicationQueries.application)
        .collect:
          case (r: Ref, List(arg)) if r.resolvedId == inner.id => arg
      assertEquals(arguments.size, 2)
      assertEquals(arguments.head.terms.collect { case ref: Ref => ref.resolvedId }, List(Some(id)))
      val wrappers = arguments.last.terms.collect { case lambda: Lambda => lambda }
      assertEquals(wrappers.map(_.params.size), List(0))
      val reads = TermTraversal.collect(wrappers.head.body) {
        case ref: Ref if ref.resolvedId.contains(id) => ref
      }
      assertEquals(reads.size, 1)

  test("nested by-name reads and shadowing eager inputs use distinct parameter IDs"):
    val source = """
      fn run(=> p: Int) =
        let read = { p; };
        let identity = { p: Int -> p; };
        identity (read ());
      ;
    """
    elaborated(source).map: module =>
      val value = binding(module, "run").value
      val ids = TermTraversal
        .collect(value) { case l: Lambda => l.params.filter(_.name == "p").flatMap(_.id) }
        .flatten
      assertEquals(ids.distinct.size, 2)
      val reads = ApplicationQueries
        .applications(value)
        .filter: app =>
          app.fn match
            case r: Ref => r.resolvedId.exists(ids.contains)
            case _ => false
      assertEquals(reads.map(_.source.spanOpt.map(_.start.index)), List(Some(source.indexOf("p;"))))
      assert(reads.head.arg.terms.exists(_.isInstanceOf[LiteralUnit]))
      val refs = TermTraversal.collect(value) { case r: Ref if r.name == "p" => r.resolvedId }
      assertEquals(refs.flatten.sorted, ids.sorted)
      assertEquals(termReference(reads.head.fn).flatMap(_.resolvedId), ids.headOption)

  test("and evaluates the left directly and wraps a compound right exactly once"):
    elaborated("fn both(x: Bool, => y: Bool) = (x and y) and (not y);;").map: module =>
      val andId = BindingIds.declaration("stdlib", OpMangling.mangleOp("and", 2))
      val apps  = ApplicationQueries.applications(binding(module, "both").value)
      val args = apps
        .map(ApplicationQueries.application)
        .collect:
          case (ref: Ref, args) if ref.resolvedId.contains(andId) => args
      assertEquals(args.size, 2)
      assertEquals(args.map(_.head.terms.exists(_.isInstanceOf[Lambda])), List(false, false))
      assertEquals(args.map(_.last.terms.count(_.isInstanceOf[Lambda])), List(1, 0))

  for
    (decl, actual) <- List(("=> ", ""), ("", "=> "))
    annotation <- List("", ": Int")
  do
    test(s"protocol mode mismatch for '${actual}x$annotation' against '${decl}x'"):
      semState(s"""
        protocol Delay 'T = fn delay(${decl}x: 'T): 'T; ;
        instance Delay Int = fn delay(${actual}x$annotation) = x;; ;
      """).map: result =>
        val modes = result.errors.collect:
          case SemanticError.ProtocolErrorFound(ProtocolError.EvaluationMismatch(_, mode), _) =>
            mode
        assertEquals(modes, List(if decl.isEmpty then Evaluation.Eager else Evaluation.ByName))

  for
    (expected, actual) <- List(("=> ", ""), ("", "=> "))
    (label, use) <- List(
      "assignment" -> "let value: Callback = target;",
      "higher order" -> "fn apply(f: Callback) = f true;; let result = apply target;",
      "generic" -> (s"fn apply(f: ${expected}'T -> Bool, x: 'T) = f x;; " +
        "let result = apply target true;"),
      "lambda" -> s"let value: Callback = { ${actual}x -> x; };"
    )
  do
    test(s"$label rejects a '${actual}Bool' input where '${expected}Bool' is expected"):
      val code = s"""
        type Callback = ${expected}Bool -> Bool;
        fn target(${actual}x: Bool) = x;;
        $use
      """
      parseNotFailed(code).map: parsed =>
        // Resolve callback aliases against the checked index while input modes are intact.
        val result = TypeChecker.rewriteModule(prepareForTypeChecking(code, parsed))

        def mode(tpe: Type): Option[String] =
          TypeQueries
            .canonical(tpe, result.module.resolvables)
            .collect:
              case fn: TypeFn => fn.parameters.head.evaluation.prefix

        val mismatches = result.errors.collect:
          case SemanticError.TypeCheckingError(error: TypeError.TypeMismatch) =>
            (mode(error.expected), mode(error.actual))
          case SemanticError.TypeCheckingError(error: TypeError.GenericInferenceFailed) =>
            error.failure match
              case GenericInference.Failure.IncompatibleTypes(wanted, supplied) =>
                (mode(wanted), mode(supplied))
              case _ => (None, None)

        assert(mismatches.contains((Some(expected), Some(actual))), result.errors.toString)

  private def instancesOf(module: Module, template: Bnd): List[Bnd] =
    val id = template.id.getOrElse(fail("Missing template ID"))
    module.members.collect:
      case b: Bnd
          if ApplicationQueries
            .lambdaInitializer(b.value)
            .exists(_.meta.flatMap(_.templateId).contains(id)) =>
        b

  test("specialization distinguishes eager and by-name callbacks"):
    semStateNotFailed("""
      fn id(~x: 'T): 'T = x;;
      fn eager(x: Bool) = x;;
      fn deferred(=> x: Bool) = x;;
      let a = id eager;
      let b = id deferred;
    """).map: state =>
      val template  = binding(state.module, "id")
      val instances = instancesOf(state.module, template)
      assertEquals(instances.flatMap(_.id).distinct.size, 2)

  test("a Boolean operand requires an explicit invocation of an ordinary function"):
    semState("fn test() = true;; let result = true and test;").flatMap: result =>
      assert(result.errors.exists(_.isInstanceOf[SemanticError.TypeCheckingError]))
      semNotFailed("fn test() = true;; let result = true and (test ());").void

  for (label, code) <- List(
      "unused" -> "pub fn inspect(=> text: String) = println text;;",
      "allocating" -> ("pub fn inspect(=> text: String) = println text;; " +
        "fn local() = inspect (to_str 1);;"),
      "alias" -> "type Check = => Bool -> Bool; pub fn inspect(f: Check) = f true;;",
      "returned" -> "fn test(=> b: Bool) = b;; pub fn inspect() = test;;",
      "global" -> "fn test(=> b: Bool) = b;; pub let inspect = test;",
      "field" -> "struct Box { call: => Bool -> Bool }; pub fn inspect(box: Box) = box.call true;;"
    )
  do
    test(s"only library output rejects a by-name export through $label"):
      semStateNotFailed(code + " pub fn main() = ();;").map: state =>
        val library = PreCodegenValidator.validate(CompilationMode.Library)(state)
        val errors = library.errors.collect:
          case SemanticError.TypeCheckingError(e: TypeError.ByNameExport) => e
        assertEquals(
          errors.map(_.binding.id).toList,
          List(binding(state.sourceModule, "inspect").id)
        )
        assertEquals(PreCodegenValidator.validate(CompilationMode.Exe)(state).errors, Vector.empty)

  test("an eager native library interface may call a private by-name helper"):
    semStateNotFailed("fn check(=> x: Bool) = x;; pub fn run(x: Bool) = check x;;").map: state =>
      assertEquals(
        PreCodegenValidator.validate(CompilationMode.Library)(state).errors,
        Vector.empty
      )

  private val consume = """
    fn take(~s: String) = println s;;
    fn consume(=> ~s: String) = take s;;
    let greeting = "hi";
  """

  List("greeting", "\"hi\"").foreach: argument =>
    test(s"an indirect result from $argument cannot prove ownership at a consuming use"):
      semState(consume + s"pub fn main() = consume $argument;;").map: result =>
        assert(
          result.errors.exists:
            case SemanticError.InvalidExpression(_, OwnershipError.BorrowedSink, _) => true
            case _ => false
          ,
          result.errors.toString
        )

  test("mixed static and allocating results retain the indirect ownership check"):
    semState("""
      let greeting = "hi";
      fn inspect(=> text: String) = println text;;
      pub fn main() = inspect greeting; inspect (to_str 42);;
    """).map: result =>
      assertEquals(
        result.errors.collect { case e: SemanticError.InvalidExpression => e.reason },
        List(OwnershipError.ResultOwnershipMismatch)
      )

  test("a wrapper cannot return a captured borrow"):
    semState("""
      fn inspect(=> text: String) = println text;;
      pub fn main() = let s = to_str 42; inspect s;;
    """).map: result =>
      assert(
        result.errors.exists(_.isInstanceOf[SemanticError.BorrowEscapeViaReturn]),
        result.errors.toString
      )

  test("an earlier deferred field read cannot outlive a later move"):
    val prefix = "fn use(=> size: Int, ~s: String) = size;; "
    val source = prefix + "fn run() = let text = to_str 42; use text.length text;;"
    semState(source).flatMap: result =>
      val moves = result.errors.collect { case error: SemanticError.UseAfterMove => error }
      assertEquals(moves.size, 1, result.errors.toString)
      val move = moves.head
      assertEquals(move.ownerId, Some(resolvedBindingId(result.module, "run", "text")))
      assertEquals(move.source.spanOpt.map(_.start.index), Some(source.indexOf("text.length")))
      assertEquals(move.movedAt.spanOpt.map(_.start.index), Some(source.lastIndexOf("text;;")))
      semNotFailed(
        prefix + "fn run() = let text = to_str 42; let n = text.length; use n text;;"
      ).void

  test("a partial application cannot return a wrapper borrowing a local"):
    semState("""
      fn add(=> x: Int, y: Int) = x + y;;
      fn make(text: String) = add text.length;;
    """).map: result =>
      assert(
        result.errors.exists(_.isInstanceOf[SemanticError.BorrowClosureEscapeViaReturn]),
        result.errors.toString
      )

  test("a genuine consuming capture alongside a deferred input remains single-use"):
    val source = """
      fn take(~s: String) = println s;;
      pub fn main() =
        let p = { ~s: String, => n: Int, x: Int -> take s; n + x; } (to_str 42) 1;
        println (to_str (p 2));
        println (to_str (p 3));
      ;
    """
    semState(source).map: result =>
      val moves = result.errors.collect { case error: SemanticError.UseAfterMove => error }
      assertEquals(moves.size, 1, result.errors.toString)
      val move = moves.head
      assertEquals(move.ownerId, Some(resolvedBindingId(result.module, "main", "p")))
      assertEquals(move.ref.spanOpt.map(_.start.index), Some(source.indexOf("p 3")))
      assertEquals(move.movedAt.spanOpt.map(_.start.index), Some(source.indexOf("p 2")))

  test("a consuming deferred parameter cannot transfer a borrowed string"):
    semState(consume + "pub fn main() = let s = to_str 42; consume s;;").map: result =>
      assert(
        result.errors.exists(_.isInstanceOf[SemanticError.BorrowEscapeViaReturn]),
        result.errors.toString
      )

  test("checked generic templates keep their modes while executable signatures are eager"):
    semStateNotFailed("""
      fn apply(f: => 'T -> Bool, => x: 'T) = f x;;
      fn skip(=> x: Bool) = true;;
      let result = apply skip false;
    """).map: state =>
      val template = binding(state.module, "apply")
      def hasMode(tpe: Type): Boolean = TypeTraversal.exists(tpe):
        case fn: TypeFn => fn.parameters.exists(_.evaluation == Evaluation.ByName)
        case _ => false
      assert(template.typeSpec.exists(hasMode))
      val instances = instancesOf(state.module, template)
      assertEquals(instances.size, 1)
      assert(!instances.head.typeSpec.exists(hasMode))
      val modes = TermTraversal.collect(instances.head.value) { case l: Lambda =>
        l.params.map(_.evaluation)
      }
      assert(modes.flatten.forall(_ == Evaluation.Eager))

  test("library validation visits aliases once and excludes declaration-only imports"):
    val source = """
      type Callback = Callback -> Bool;
      pub fn inspect(f: Callback) = true;;
      pub fn external(f: => Bool -> Bool): Bool = @metal:ffi;;
    """
    semStateNotFailed(source).map: state =>
      assertEquals(
        PreCodegenValidator.validate(CompilationMode.Library)(state).errors,
        Vector.empty
      )

  test("library validation checks a public specialization before erasing modes"):
    val code = "pub fn choose(=> x: 'T): Int = 1;; pub fn run() = choose 2;;"
    semStateNotFailed(code).map: state =>
      val library = PreCodegenValidator.validate(CompilationMode.Library)(state)
      val exports = library.errors.collect:
        case SemanticError.TypeCheckingError(e: TypeError.ByNameExport) => e.binding
      val template = binding(state.sourceModule, "choose")
      assertEquals(exports.size, 1)
      assertEquals(exports.map(_.id).toList, instancesOf(state.sourceModule, template).map(_.id))

  test("a nested export diagnostic points to the callback input"):
    val code = "pub fn inspect(n: Int, f: => Bool -> Bool) = f true;;"
    semStateNotFailed(code).map: state =>
      val library = PreCodegenValidator.validate(CompilationMode.Library)(state)
      val starts = library.errors
        .flatMap(mml.mmlclib.errors.diagnosticSources)
        .flatMap(_.spanOpt.map(_.start.index))
      assertEquals(starts.toList, List(code.indexOf("Bool")))

  private def calls(value: Term, id: String): List[App] =
    ApplicationQueries
      .applications(value)
      .filter: app =>
        termReference(ApplicationQueries.application(app)._1).flatMap(_.resolvedId).contains(id)

  test("the final ascribed parameter keeps both modes and is forced twice from one wrapper"):
    val code = """
      fn read() = 21;;
      let result = (({ x: Int, => y: Int -> x + y + y; }): Int -> => Int -> Int) 2 (read ());
    """
    semStateNotFailed(code).map: state =>
      val source = state.sourceModule
      val inner = TermTraversal.collect(binding(source, "result").value):
        case l: Lambda if l.params.map(_.name) == List("y") => l
      assertEquals(inner.size, 1)
      val y = inner.head.params.head
      assertEquals(y.evaluation, Evaluation.ByName)
      val signature = inner.head.typeSpec.collect { case fn: TypeFn => fn }
      assertEquals(signature.map(_.parameters.head.evaluation), Some(Evaluation.ByName))

      val lowered  = ByNameElaborator.rewriteModule(state.withModule(source)).module
      val value    = binding(lowered, "result").value
      val wrappers = TermTraversal.collect(value) { case l: Lambda if l.params.isEmpty => l }
      assertEquals(wrappers.size, 1)
      val read = binding(source, "read").id.getOrElse(fail("Missing read ID"))
      assertEquals(calls(wrappers.head.body, read).size, 1)
      val reads = calls(value, y.id.getOrElse(fail("Missing parameter ID")))
      assertEquals(reads.size, 2)
      assert(reads.forall(_.arg.terms.exists(_.isInstanceOf[LiteralUnit])))

  test("generated wrappers capture the initializer and caller IDs but leave globals uncaptured"):
    val code = """
      fn force(=> p: Bool) = p;;
      let flag = false;
      let init = { x: Bool -> force x; } true;
      fn shadow() = let x = false; { x: Bool, => y: Bool -> y; } true x;;
      fn global() = force flag;;
    """
    semStateNotFailed(code).map: state =>
      val lowered = ByNameElaborator.rewriteModule(state.withModule(state.sourceModule))
      val module  = CaptureAnalyzer.rewriteModule(lowered).module

      def captures(name: String): List[String] =
        val wrappers = TermTraversal.collect(binding(module, name).value):
          case l: Lambda if l.params.isEmpty && !l.source.isFromSource => l
        assertEquals(wrappers.size, 1)
        wrappers.head.captures.flatMap(_.ref.resolvedId)

      def firstX(name: String): String =
        TermTraversal
          .collect(binding(module, name).value) { case l: Lambda => l.params }
          .flatten
          .find(_.name == "x")
          .flatMap(_.id)
          .getOrElse(fail("Missing x"))

      assertEquals(captures("init"), List(firstX("init")))
      assertEquals(captures("shadow"), List(firstX("shadow")))
      assertEquals(captures("global"), Nil)

  test("the recursive call forwards both incoming wrappers unchanged"):
    val code = """
      fn loop(=> pred: Bool, => body: Unit): Unit =
        if pred then body; loop pred body; else ();;
      ;
    """
    elaborated(code).map: module =>
      val loop      = binding(module, "loop")
      val recursive = calls(loop.value, loop.id.getOrElse(fail("Missing loop ID")))
      assertEquals(recursive.size, 1)
      val arguments = ApplicationQueries.application(recursive.head)._2
      val expected  = List("pred", "body").map(resolvedBindingId(module, "loop", _))
      assertEquals(arguments.map(termReference(_).flatMap(_.resolvedId)), expected.map(Some(_)))

  test("clones stay inside wrappers and only owned string results receive cleanup"):
    IO.blocking(java.nio.file.Files.readString(java.nio.file.Path.of("tests/mem/by-name.mml")))
      .flatMap(source => semNotFailed(source))
      .map: module =>
        val string  = typeReference("String", module.resolvables)
        val cloneId = cloneBindingFor(string, module).flatMap(_.id).getOrElse(fail("Missing clone"))
        val freeId = DestructionTargets
          .forType(string, module.resolvables)
          .getOrElse(fail("Missing destructor"))
        def body(name: String): Expr   = binding(module, name).value
        def id(name:   String): String = binding(module, name).id.getOrElse(fail(name))

        assertEquals(calls(body("inspect_static"), freeId).size, 0)
        assertEquals(calls(body("inspect"), freeId).size, 1)
        assertEquals(calls(body("take"), freeId).size, 1)
        assertEquals(calls(body("twice"), id("take")).size, 2)
        assertEquals(calls(body("twice"), resolvedBindingId(module, "twice", "text")).size, 2)
        assertEquals(calls(body("skip"), resolvedBindingId(module, "skip", "text")).size, 0)
        val main     = body("main")
        val wrappers = TermTraversal.collect(main) { case l: Lambda if l.params.isEmpty => l }
        assertEquals(calls(main, cloneId).size, 4)
        assertEquals(wrappers.count(l => calls(l.body, cloneId).size == 1), 4)
