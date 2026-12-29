package mml.mmlclib.semantic

import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{DeclarationQueries, IntrinsicBody, TypeQueries}
import mml.mmlclib.errors.diagnosticSources
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.util.error.print.diagnosticMessage

class IntrinsicArrayTests extends BaseEffFunSuite:

  private def specializedOperations(module: Module): List[ArrayOp] =
    module.members.collect {
      case b: Bnd if !DeclarationQueries.isGenericFunction(b) =>
        IntrinsicBody.operation(b)
    }.flatten

  test("brackets denote a literal argument with or without whitespace") {
    parseNotFailed("let a = f[1]; let b = f [2]; let c = f // comment\n [3];").map { module =>
      val arguments = module.members.collect { case b: Bnd => b.value.terms }
      assertEquals(arguments.size, 3)
      arguments.foreach {
        case List(_: Ref, literal: Sequence) => assertEquals(literal.elements.size, 1)
        case other => fail(s"Expected a literal argument, got $other")
      }
    }
  }

  for (op, name, projection, args, input) <- List(
      (ArrayOp.Get, "array_get", "xs.[0]", "xs 0", "Array Int -> Int"),
      (ArrayOp.Set, "array_set", "xs.[0] = x", "xs 0 x", "Array Int -> Int -> Int"),
      (ArrayOp.UnsafeGet, "array_unsafe_get", "xs.![0]", "xs 0", "Array Int -> Int"),
      (ArrayOp.UnsafeSet, "array_unsafe_set", "xs.![0] = x", "xs 0 x", "Array Int -> Int -> Int")
    )
  do
    test(s"$op resolves by operation and element type even when a parameter shadows $name") {
      val source = s"""
        type Numbers = Array Int;
        fn projected(xs: Numbers, x: Int) = $projection;;
        fn direct(xs: Array Int32, x: Int32) = $name $args;;
        fn other(xs: Array Bool, x: Bool) = $projection;;
        fn shadow(xs: Numbers, x: Int, $name: $input -> Bool): Bool =
          let y = $projection;
          $name $args;
        ;
      """
      semStateNotFailed(source).map { state =>
        val module   = state.sourceModule
        val index    = module.resolvables
        val template = DeclarationIds.standardBinding(name)
        def references(owner: String): List[Ref] =
          val binding = module.members.collectFirst { case b: Bnd if b.name == owner => b }
          TermTraversal.collect(binding.getOrElse(fail(s"Missing $owner")).value) { case ref: Ref =>
            ref
          }

        def target(owner: String, element: String): String =
          val calls = references(owner).filter(_.sourceId.contains(template))
          assertEquals(calls.size, 1, owner)
          val id = calls.head.resolvedId.getOrElse(fail(s"Unresolved $op in $owner"))
          val binding = index
            .lookup(id)
            .collect { case b: Bnd => b }
            .getOrElse(fail(s"Missing specialization $id"))
          assertEquals(IntrinsicBody.operation(binding), Some(op))
          val receiver = binding.typeSpec
            .collect { case fn: TypeFn => fn.paramTypes.head }
            .flatMap(TypeQueries.asArray(_, index))
            .getOrElse(fail("Expected an array parameter"))
          assert(TypeCompatibility.same(receiver.element, typeReference(element, index), index))
          id

        val projected = target("projected", "Int")
        assertEquals(target("direct", "Int"), projected)
        assertEquals(target("shadow", "Int"), projected)
        assertNotEquals(target("other", "Bool"), projected)
        val local   = resolvedBindingId(module, "shadow", name)
        val written = references("shadow").filter(r => r.name == name && r.source.isFromSource)
        assertEquals(written.map(_.resolvedId), List(Some(local)))
      }
    }

  test("checked indexing and explicit calls share specializations through aliases") {
    semNotFailed("""
      type Numbers = Array Int;
      fn first(xs: Numbers): Int = xs.[0];;
      fn get(xs: Array Int32): Int = array_get Int xs 0;;
      fn size(xs: Numbers): Int = length Int xs;;
      fn example(): Bool =
        let xs = [1, 2];
        xs.[0] = 1 + 2;
        array_set xs 1 (length xs);
        first xs == get xs;
      ;
    """).map { module =>
      val operations = specializedOperations(module)
      assertEquals(operations.count(_ == ArrayOp.Get), 1)
      assertEquals(operations.count(_ == ArrayOp.Set), 1)
      assertEquals(operations.count(_ == ArrayOp.Length), 1)
      assert(!operations.contains(ArrayOp.UnsafeGet))
      assert(!operations.contains(ArrayOp.UnsafeSet))
    }
  }

  test("length is a generic function and ordinary length fields still resolve") {
    semNotFailed("""
      struct Label { length: Int };
      fn size(xs: Array String): Int =
        let count: Array String -> Int = length;
        count xs;
      ;
      fn shadow(length: Bool -> Bool): Bool = length true;;
      fn fields(text: String, label: Label): Int = text.length + label.length;;
    """).map { module =>
      assertEquals(specializedOperations(module).count(_ == ArrayOp.Length), 1)
    }
  }

  test("unchecked projections and explicit calls share only the unchecked operations") {
    semNotFailed("""
      fn read_slot(xs: Array Int): Int = array_unsafe_get xs 0;;
      fn write_slot(xs: Array Int): Unit = array_unsafe_set xs 0 1;;
      fn example(xs: Array Int, i: Int): Bool =
        xs.![i + 1] = read_slot xs + 2;
        write_slot xs;
        xs.![i + 1] == 3;
      ;
    """).map { module =>
      val operations = specializedOperations(module)
      assertEquals(operations.count(_ == ArrayOp.UnsafeGet), 1)
      assertEquals(operations.count(_ == ArrayOp.UnsafeSet), 1)
      assert(!operations.contains(ArrayOp.Get))
      assert(!operations.contains(ArrayOp.Set))
    }
  }

  for projection <- List(".[0]", ".![0]") do
    test(s"calling a function selected by $projection needs no grouping") {
      semNotFailed(s"""
        fn id(x: Int): Int = x;;
        fn projected(): Int = let fs = [id]; fs$projection 2;;
        fn explicit(): Int = let fs = [id]; (array_get fs 0) 2;;
      """).void
    }

  for body <- List("0", "array_new") do
    test(s"library helper registration is independent of the parameter body $body") {
      val param = s"fn sample(array_new: Int): Int = $body;;"
      for
        _ <- semNotFailed(param)
        result <- semVisibleState(s"fn array_new(): Int = 1;; $param")
      yield
        val names = result.errors.collect { case e: SemanticError.DuplicateName => e.name }
        assertEquals(names, List("array_new"))
    }

  for (position, source) <- List(
      "literal" -> "fn bad(): Array Int = [let x = 1; let x = 2; x];;",
      "index" -> "fn bad(xs: Array Int): Int = xs.[let x = 1; let x = 2; x];;",
      "value" -> "fn bad(xs: Array Int): Unit = xs.[0] = let x = 1; let x = 2; x;;",
      "receiver" -> "fn bad(xs: Array Int): Int = (let x = 1; let x = 2; xs).[0];;"
    )
  do
    test(s"duplicate declarations inside the $position identify both local names") {
      semVisibleState(source).map { result =>
        val spans = result.errors
          .collect {
            case duplicate: SemanticError.DuplicateName if duplicate.name == "x" => duplicate
          }
          .flatMap(diagnosticSources)
          .flatMap(_.spanOpt)
        val starts = "let x".r.findAllMatchIn(source).map(_.start + 4).toList
        assertEquals(spans.map(s => (s.start.index, s.end.index)), starts.map(i => (i, i + 1)))
      }
    }

  test("names in separate literal elements may shadow an outer name") {
    semNotFailed("fn ok(x: Int): Array Int = [let x = 1; x, let x = 2; x];;").void
  }

  test("nested literals and empty construction use the expected element type") {
    semNotFailed("""
      fn empty(): Array String = [];;
      fn values(): Array (Array Int) = [[1], [2]];;
      fn test(): Int =
        let xs: Array Int = array_empty ();
        let ys = array_empty Int ();
        (values ()).[0].[0] + length xs + length ys;
      ;
    """).void
  }

  test("array instance prerequisites depend on the element even before the first call") {
    val protocol = "protocol Sized 'T where 'T: Clone = fn size(x: 'T): Int; ;"
    def instance(element: String): String =
      s"$protocol instance Sized (Array $element) = fn size(x) = length x;; ;"

    val nested = "type Row = Array String; " + instance("Row")
    for
      _ <- semNotFailed(instance("Int"))
      _ <- semNotFailed(nested)
      _ <- semNotFailed(nested + " fn go(xs: Array Row): Int = size xs;;")
      invalid <- semVisibleState(instance("(Int -> Int)"))
    yield
      val missing = invalid.errors.collect {
        case SemanticError.ProtocolErrorFound(
              ProtocolError.MissingPrerequisiteInstance(_, required),
              _
            ) =>
          required.resolvedId
      }
      assertEquals(missing, List(Some(CloneTargets.protocolId)))
  }

  private val tokenTypes = "type Token = @metal:repr { n: Int }; type Tokens = Array Token;"

  for (declarations, tpe) <- List(
      "" -> "Array Int",
      "" -> "Array (Int -> Int)",
      tokenTypes -> "Tokens"
    )
  do
    test(s"source instances cannot override intrinsic Clone for $tpe") {
      val declaration = s"instance Clone ($tpe) = op ^(xs) = [];; ;"
      val source = s"""
        $declarations
        $declaration
        fn dup(value: 'T): 'T where 'T: Clone = ^value;;
        fn direct(xs: $tpe): $tpe = ^xs;;
        fn constrained(xs: $tpe): $tpe = dup xs;;
      """
      semState(source).map { state =>
        val sites = state.errors.collect {
          case SemanticError.ProtocolErrorFound(ProtocolError.ReservedArrayClone(instance), _) =>
            instance.concreteType.spanOpt.map(s => source.slice(s.start.index, s.end.index))
        }
        assertEquals(sites, List(Some(s"($tpe)")))
      }
    }

  test("user-defined element Clone works for an array alias") {
    semNotFailed(s"""
      $tokenTypes
      instance Clone Token = op ^(x) = Token x.n;; ;
      fn dup(value: 'T): 'T where 'T: Clone = ^value;;
      fn direct(xs: Tokens): Tokens = ^xs;;
      fn constrained(xs: Tokens): Tokens = dup xs;;
    """).void
  }

  test("the initializer parameter is contextual and the element type is inferred") {
    semNotFailed("""
      fn example(): Int =
        let xs = array_init 3 { i -> i };
        xs.[0];
      ;
    """).void
  }

  /** Selects the operation and cause of a failed array inference. */
  private object ArrayInference:
    def unapply(error: SemanticError): Option[(ArrayOp, GenericInference.Failure)] =
      error match
        case SemanticError.TypeCheckingError(
              TypeError.ArrayInferenceFailed(_, operation, failure, _)
            ) =>
          Some(operation -> failure)
        case _ => None

  /** The source text that each error marks, in error order. */
  private def diagnosticSites(source: String, errors: List[SemanticError]): List[String] =
    errors
      .flatMap(diagnosticSources)
      .flatMap(_.spanOpt)
      .map(span => source.slice(span.start.index, span.end.index))

  /** Registers the test `reject <label>`. The valid source must compile without errors. The invalid
    * source must have exactly one diagnostic accepted by `matches`, and it must mark `site`. Other
    * diagnostics are ignored. Choose sources that differ only in the property under test.
    */
  private def rejects(
    label:   String,
    invalid: String,
    site:    String,
    valid:   String
  )(matches: PartialFunction[SemanticError, Boolean]): Unit =
    test(s"reject $label") {
      for
        _ <- semNotFailed(valid)
        result <- semVisibleState(invalid)
      yield
        val sites = diagnosticSites(invalid, result.errors.filter(matches.lift(_).contains(true)))
        assertEquals(sites, List(site), result.errors.toString)
    }

  for (name, source) <- List(
      "a missing type argument" -> "let xs: Array = [1];",
      "an extra type argument" -> "let xs: Array Int Int = [1];",
      "a nested error" -> "let xs: Array (Array) = [[1]];",
      "an empty literal" -> "let xs: Array = [];",
      "an ascribed literal" -> "let xs = [1]: Array;",
      "a return annotation" -> "fn bad(): Array = [1];;"
    )
  do
    test(s"array inference reports only the invalid annotation for $name") {
      semVisibleState(source).map { result =>
        val reasons = result.errors.collect { case SemanticError.ParseTypeErrorFound(error, _) =>
          error.reason
        }
        assertEquals(
          reasons.count(_.isInstanceOf[SyntaxError.ArrayArity]),
          1,
          result.errors.toString
        )
        assertEquals(result.errors.size, 1, result.errors.toString)
      }
    }

  test("an unresolved array element type cannot become an inferred element type") {
    semVisibleState("let xs: Array NoSuch = [1];").map { result =>
      assertEquals(result.errors.size, 1, result.errors.toString)
      assert(result.errors.exists(_.isInstanceOf[SemanticError.UndefinedTypeRef]))
    }
  }

  for
    (access, resultType) <- List(
      "xs.[false]" -> "Int",
      "xs.![false]" -> "Int",
      "xs.[false] = 1" -> "Unit",
      "xs.![false] = 1" -> "Unit",
      "array_get xs false" -> "Int",
      "array_set xs false 1" -> "Unit"
    )
    annotation <- List("", s": $resultType")
  do
    test(s"report only the invalid index in example(xs)$annotation = $access") {
      val source = s"fn example(xs: Array Int)$annotation = $access;;"
      for
        _ <- semNotFailed(source.replace("false", "0"))
        result <- semVisibleState(source)
      yield
        val mismatches = result.errors.collect {
          case error @ SemanticError.TypeCheckingError(_: TypeError.TypeMismatch) => error
        }
        assertEquals(diagnosticSites(source, mismatches), List("false"))
        assertEquals(result.errors.size, 1, result.errors.toString)
        assert(!diagnosticMessage(result.errors.head).contains("'T"))
    }

  for (element, expression) <- List(
      "Array Int" -> "xs.[false].[0]",
      "Array Int" -> "xs.![false].![0]",
      "Array Int" -> "length xs.[false]",
      "Array Int" -> "array_get (array_get xs false) 0",
      "Int" -> "[xs.[false]]",
      "Int" -> "[[xs.[false]]]"
    )
  do
    test(s"an invalid index leaves the element type of $expression known") {
      val source = s"fn example(xs: Array ($element)) = $expression;;"
      for
        _ <- semNotFailed(source.replace("false", "0"))
        result <- semVisibleState(source)
      yield assertEquals(
        result.errors.map(diagnosticMessage),
        List("Type mismatch: expected Int, got Bool")
      )
    }

  private val untypedEmpty =
    "An empty array needs an array type annotation or an explicit element type."

  for (source, site, message) <- List(
      ("fn f(): Int = [];;", "[]", "Array operation expected Array 'T, got Int."),
      ("fn f() = [];;", "[]", untypedEmpty),
      ("fn f() = array_empty ();;", "array_empty ()", untypedEmpty),
      ("fn f(xs: Array Int): Int = xs.[0] 1;;", "xs.[0] 1", "Int32 is not callable.")
    )
  do
    test(s"$source reports its cause") {
      semVisibleState(source).map { result =>
        assertEquals(result.errors.map(diagnosticMessage), List(message))
        assertEquals(diagnosticSites(source, result.errors), List(site))
      }
    }

  test("an untyped empty array is reported before the operator that it leaves without a type") {
    val source = "fn f(): Bool = length [] == 0;;"
    semVisibleState(source).map { result =>
      assertEquals(result.errors.headOption.map(diagnosticMessage), Some(untypedEmpty))
      assertEquals(diagnosticSites(source, result.errors.take(1)), List("[]"))
    }
  }

  for (name, expression, site) <- List(
      ("a generic call", "length (row true)", "true"),
      ("an array literal", "[row true]", "true"),
      ("nested literals", "[[1], row true]", "true"),
      ("a callback", "array_init 2 { i -> row true }", "true"),
      ("an operator", "[] == [1]", "=="),
      ("a generic call, undefined", "length missing", "missing"),
      ("a nested call, undefined", "length (row missing)", "missing")
    )
  do
    test(s"a wrong operand of $name is the only error") {
      val source = s"""
        fn row(n: Int): Array Int = [n];;
        fn example() = $expression;;
      """
      semVisibleState(source).map { result =>
        assertEquals(diagnosticSites(source, result.errors), List(site), result.errors.toString)
      }
    }

  for (name, operand, site) <- List(
      ("call", "(row true)", "true"),
      ("literal", """[1, "x"]""", """[1, "x"]""")
    )
  do
    test(s"a type parameter that a wrong $name cannot supply keeps its own error") {
      val source = s"""
        fn row(n: Int): Array Int = [n];;
        fn convert(xs: Array 'T): Array 'U = ???;;
        fn example() = convert $operand;;
      """
      semVisibleState(source).map { result =>
        val sites = diagnosticSites(source, result.errors)
        assertEquals(sites.toSet, Set("convert", site), result.errors.toString)
        assertEquals(sites.size, 2)
        val missing = result.errors.collect {
          case SemanticError.TypeCheckingError(
                TypeError.GenericInferenceFailed(
                  _,
                  GenericInference.Failure.MissingArguments(parameters),
                  _
                )
              ) =>
            parameters.map(_.name)
        }
        assertEquals(missing, List(List("'U")))
      }
    }

  test("two wrong operands of a generic call have one error each") {
    val source = """
      fn row(n: Int): Array Int = [n];;
      fn pair(a: 'T, b: 'U): 'T = a;;
      fn example() = pair (row true) (row "s");;
    """
    semVisibleState(source).map { result =>
      assertEquals(diagnosticSites(source, result.errors), List("true", "\"s\""))
    }
  }

  test("a missing array Clone names the element type that must support it") {
    val source = """
      fn dup(x: 'T): 'T where 'T: Clone = ^x;;
      fn inc(x: Int): Int = x + 1;;
      fn test(): Array (Array (Int -> Int)) = dup [[inc]];;
    """
    semVisibleState(source).map { result =>
      val messages = result.errors.map(diagnosticMessage)
      assert(
        messages.exists(_.endsWith("its element type (Int) -> Int must support Clone")),
        messages
      )
    }
  }

  for callback <- List("{ i -> [i] }", "{ i -> true }", "{ i: Int -> true }") do
    test(s"array_init reports only the conflicting result of $callback") {
      semVisibleState(s"fn test(): Array String = array_init 2 $callback;;").map { result =>
        assertEquals(result.errors.size, 1, result.errors.toString)
        assert(result.errors.exists {
          case SemanticError.TypeCheckingError(_: TypeError.GenericInferenceFailed) => true
          case _ => false
        })
      }
    }

  for access <- List("fs.[0]", "fs.![0]", "(array_get fs 0)") do
    test(s"a correct annotation on the callee ($access) adds no error to a wrong argument") {
      def source(argument: String) = s"""
        fn inc(i: Int): Int = i + 1;;
        fn sample(): Int = let fs = [inc]; ($access: Int -> Int) $argument;;
      """
      for
        _ <- semNotFailed(source("1"))
        result <- semVisibleState(source("true"))
      yield assertEquals(result.errors.size, 1, result.errors.toString)
    }

  for (access, control) <- List(
      "missing.[0]" -> "[1].[0]",
      "missing.![0]" -> "[1].![0]",
      "[missing]" -> "[1]",
      "[missing].[0]" -> "[1].[0]"
    )
  do
    test(s"a missing operand in $access needs no additional array annotation") {
      val source = s"fn example() = $access;;"
      for
        _ <- semNotFailed(s"fn example() = $control;;")
        raw <- semState(source)
        result <- semVisibleState(source)
      yield
        assert(raw.errors.exists {
          case ArrayInference(_, _: GenericInference.Failure.MissingArguments) => true
          case _ => false
        })
        val names = result.errors.collect { case SemanticError.UndefinedRef(ref, _, _) =>
          ref.name
        }
        assertEquals(names, List("missing"))
        assertEquals(result.errors.size, 1, result.errors.toString)
    }

  for (access, expected) <- List(
      "missing.[false]" -> List("missing", "false"),
      "missing.![false] = other" -> List("missing", "false", "other")
    )
  do
    test(s"report independent operand errors in $access") {
      val source = s"fn example() = $access;;"
      semVisibleState(source).map { result =>
        assertEquals(diagnosticSites(source, result.errors).sorted, expected.sorted)
      }
    }

  test("an unknown index cannot explain a missing element type") {
    semVisibleState("fn example() = [].[missing];;").map { result =>
      assert(result.errors.exists {
        case ArrayInference(ArrayOp.Empty, _) => true
        case _ => false
      })
      assert(result.errors.exists(_.isInstanceOf[SemanticError.UndefinedRef]))
    }
  }

  test("a wrong index cannot hide an independently wrong replacement type") {
    semVisibleState("fn bad(xs: Array Int): Unit = xs.[false] = true;;").map { result =>
      assertEquals(result.errors.size, 2, result.errors.toString)
      assert(result.errors.exists {
        case SemanticError.TypeCheckingError(_: TypeError.TypeMismatch) => true
        case _ => false
      })
      assert(result.errors.exists {
        case ArrayInference(ArrayOp.Set, _: GenericInference.Failure.ConflictingArgument) => true
        case _ => false
      })
    }
  }

  private def countProtocol(name: String, element: String): String = s"""
    protocol $name 'T =
      fn count(owner: 'T, xs: Array $element): Int;
    ;
    instance $name Int =
      fn count(owner, xs) = length xs;;
    ;
  """

  for (element, literal, written) <- List(
      ("Int", "[]", "(array_empty ())"),
      ("'T", "[]", "(array_empty ())"),
      ("(Array Int)", "[[]]", "[(array_empty ())]")
    )
  do
    test(s"protocol selection supplies the element type of $literal for Array $element") {
      semNotFailed(s"""
        ${countProtocol("Count", element)}
        fn inferred(): Int = count 1 $literal;;
        fn explicit(): Int = count 1 $written;;
      """).map { module =>
        assertEquals(specializedOperations(module).count(_ == ArrayOp.Empty), 1)
      }
    }

  private val counts = countProtocol("Count", "Int") + countProtocol("CountFlags", "Bool")

  rejects(
    "ambiguous array element type in a protocol call",
    counts + "fn bad(): Int = count 1 [];;",
    "count",
    counts + "fn ok(): Int = count 1 ([]: Array Int);;"
  ) { case SemanticError.ProtocolErrorFound(ProtocolError.AmbiguousSelection(_, choices), _) =>
    choices.size == 2 &&
    choices.flatMap(_.protocolName).toSet == Set("Count", "CountFlags")
  }

  rejects(
    "a conflicting element type during protocol selection",
    countProtocol("Count", "Int") + "fn bad(): Int = count 1 [1, true];;",
    "[1, true]",
    countProtocol("Count", "Int") + "fn ok(): Int = count 1 [1, 2];;"
  ) { case ArrayInference(ArrayOp.Literal, _: GenericInference.Failure.ConflictingArgument) =>
    true
  }

  test("an unused array alias cannot change the element type inferred for a cloned literal") {
    val alias   = "type Known = Array Int;"
    val literal = "fn go(): Array Int = ^[];;"
    val written = "fn go(): Array Int = ^(array_empty ());;"
    for
      _ <- semNotFailed(literal)
      _ <- semNotFailed(s"$alias $literal")
      _ <- semNotFailed(s"$literal $alias")
      _ <- semNotFailed(s"$alias $written")
      _ <- semNotFailed(s"$written $alias")
    yield ()
  }

  rejects("empty without context", "let xs = [];", "[]", "let xs: Array Int = [];") {
    case ArrayInference(ArrayOp.Empty, _: GenericInference.Failure.MissingArguments) =>
      true
  }

  rejects("heterogeneous literal", "let xs = [1, true];", "[1, true]", "let xs = [1, 2];") {
    case ArrayInference(ArrayOp.Literal, _: GenericInference.Failure.ConflictingArgument) =>
      true
  }

  rejects(
    "borrowed by-name initializer",
    "fn make(s: String): Array String = array_new 2 s;;",
    "array_new 2 s",
    "fn make(s: String): Array String = array_new 2 (^s);;"
  ) { case SemanticError.InvalidExpression(_, OwnershipError.InvalidArrayInitializer, _) =>
    true
  }

  rejects(
    "clone of function elements",
    "fn dup(xs: Array (Int -> Int)): Array (Int -> Int) = ^xs;;",
    "^",
    "fn dup(xs: Array Int): Array Int = ^xs;;"
  ) { case SemanticError.ProtocolErrorFound(_: ProtocolError.MissingInstance, _) =>
    true
  }

  for (annotation, count) <- List("Array" -> 0, "Array Int Int" -> 2) do
    rejects(
      s"$count array type arguments",
      s"let xs: $annotation = [1];",
      annotation,
      "let xs: Array Int = [1];"
    ) { case SemanticError.ParseTypeErrorFound(error, _) =>
      error.reason == SyntaxError.ArrayArity(count)
    }

  rejects(
    "incompatible array elements",
    "fn example(~xs: Array Int): Array Float = xs;;",
    "example",
    "fn example(~xs: Array Int): Array Int = xs;;"
  ) { case SemanticError.TypeCheckingError(_: TypeError.TypeMismatch) =>
    true
  }

  rejects(
    "array length as a field",
    "fn size(xs: Array Int): Int = xs.length;;",
    "xs.length",
    "fn size(xs: Array Int): Int = length xs;;"
  ) { case SemanticError.TypeCheckingError(_: TypeError.InvalidSelection) =>
    true
  }

  rejects(
    "the old array length function",
    "fn size(xs: Array Int): Int = array_length xs;;",
    "array_length",
    "fn size(xs: Array Int): Int = length xs;;"
  ) { case SemanticError.UndefinedRef(ref, _, _) =>
    ref.name == "array_length"
  }

  rejects(
    "private array storage",
    "fn example(xs: Array Int) = xs.data;;",
    "xs.data",
    "fn example(xs: Array Int) = length xs;;"
  ) { case SemanticError.TypeCheckingError(_: TypeError.InvalidSelection) =>
    true
  }

  rejects(
    "fabricated array storage",
    "fn example(p: Int32Ptr) = Array 1 p;;",
    "Array",
    "struct Header { length: Int, data: Int32Ptr }; fn example(p: Int32Ptr) = Header 1 p;;"
  ) { case SemanticError.UndefinedRef(ref, _, _) =>
    ref.name == "Array"
  }

  for declaration <- List(
      "struct Array { n: Int };",
      "type Array = Int;",
      "type Array = @metal:repr[t=i32];"
    )
  do
    rejects(
      s"reserved type name in $declaration",
      declaration,
      "Array",
      declaration.replace("Array", "Items")
    ) { case SemanticError.MemberErrorFound(error, _) =>
      error.reason == SyntaxError.ReservedArrayName
    }

    test(s"a declaration after $declaration still reports independent errors") {
      val source = s"$declaration fn go(x: Int): Int = x + missing;;"
      semVisibleState(source).map { result =>
        val uses = result.errors.collect { case SemanticError.UndefinedRef(ref, _, _) => ref.name }
        assertEquals(uses, List("missing"))
      }
    }

  for declaration <- List(
      "struct Box { xs: Array Int Int };",
      "type Row = Array Int Int;",
      "fn size(xs: Array Int Int): Int = length xs;;"
    )
  do
    rejects(
      s"extra array element type in $declaration",
      declaration,
      "Array Int Int",
      declaration.replace("Int Int", "Int")
    ) { case SemanticError.ParseTypeErrorFound(error, _) =>
      error.reason == SyntaxError.ArrayArity(2)
    }

  for explicit <- List("", "(Array Int) ") do
    val init = s"array_init ${explicit}3"
    rejects(
      s"wrong index type for $init",
      s"fn example(): Array (Array Int) = $init { i: Bool -> [i] };;",
      "array_init",
      s"fn example(): Array (Array Int) = $init { i -> [i] };;"
    ) {
      case SemanticError.TypeCheckingError(
            TypeError.GenericInferenceFailed(_, _: GenericInference.Failure.IncompatibleTypes, _)
          ) =>
        true
    }

  test("a wide initializer literal preserves the contextual type of its repeated parameter") {
    val row = List.fill(256)("i").mkString("[", ", ", "]")
    def example(param: String) =
      s"fn rows(): Array (Array Int) = array_init 1 { $param -> $row };;"
    for
      _ <- semNotFailed(example("i"))
      _ <- semNotFailed(example("i: Int"))
    yield ()
  }

  test("calls inside a literal supply parameter evidence to the enclosing lambda") {
    semNotFailed("""
      fn number(i: Int): Int = i;;
      let f = { i -> [i, number i, i] };
    """).void
  }

  for size <- List(1, 16, 128, 256) do
    test(s"a flat literal of $size integers infers one array type") {
      val elements = List.tabulate(size)(_.toString).mkString(", ")
      semNotFailed(s"fn sample(): Int = let xs = [$elements]; xs.[0];;").void
    }

  test("a mixed literal reports its conflicting types without blaming individual operands") {
    val source = "fn example(): Array Int = [1, true, 3];;"
    semVisibleState(source).map { result =>
      assertEquals(
        diagnosticSites(source, result.errors),
        List("[1, true, 3]"),
        result.errors.map(diagnosticMessage).mkString("\n")
      )
      val message = diagnosticMessage(result.errors.head)
      assert(message.contains("array element"))
      assert(message.contains("Int") && message.contains("Bool"))
      assert(!message.contains("__array_literal"))
    }
  }

  for access <- List("xs.[0] = true", "xs.![0] = true") do
    test(s"a wrong replacement in $access does not invalidate the receiver") {
      val source = s"fn example(xs: Array Int) = $access;;"
      for
        _ <- semNotFailed(source.replace("true", "1"))
        result <- semVisibleState(source)
      yield
        assertEquals(
          diagnosticSites(source, result.errors),
          List(access),
          result.errors.map(diagnosticMessage).mkString("\n")
        )
        assertEquals(result.errors.size, 1, result.errors.toString)
        assert(!diagnosticMessage(result.errors.head).contains("'T"))
    }

  for (name, declarations, field) <- List(
      ("an array", "", "Array String"),
      ("an array of scalars", "", "Array Int"),
      ("an alias of an array", "type Names = Array String;", "Names"),
      ("a struct with an array", "struct Box { items: Array String };", "Box")
    )
  do
    test(s"a native struct field cannot hold $name") {
      val source = s"""
        $declarations
        type Holder = @metal:repr { count: Int, held: $field };
        type Outer = @metal:repr { holder: Holder };
        fn hold(): Holder = @metal:ffi;;
        pub fn main(): Unit = let h = hold (); println (int_to_str h.count);;
      """
      semVisibleState(source).map { state =>
        assertEquals(diagnosticSites(source, state.errors), List(field))
        val message = state.errors.map(diagnosticMessage).mkString
        assert(message.contains("'held'") && message.contains("'Holder'"), message)
      }
    }

  test("a native struct can hold a pointer, and a native function can exchange arrays") {
    semNotFailed("""
      type View = @metal:repr { count: Int, data: RawPtr };
      fn view(xs: Array String): View = @metal:ffi;;
      fn names(v: View): Array String = @metal:ffi;;
      pub fn main(): Unit =
        let xs = ["a"];
        let v = view xs;
        println (int_to_str (v.count + length (names v)));
      ;
    """)
  }

  for alias <- List("type Rec = Array Rec;", "type Rec = Array Row; type Row = Rec;") do
    test(s"reject a recursive element type in $alias") {
      semState(s"$alias struct Obj { data: Rec }; fn dup(xs: Rec): Rec = ^xs;;").map { state =>
        assert(state.errors.exists {
          case SemanticError.TypeCheckingError(_: TypeError.RecursiveArrayAlias) => true
          case _ => false
        })
      }
    }
