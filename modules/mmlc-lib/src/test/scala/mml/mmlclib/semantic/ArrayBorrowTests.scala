package mml.mmlclib.semantic

import cats.effect.IO
import mml.mmlclib.ast.Module
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.util.error.print.diagnosticMessage

import scala.concurrent.duration.*

class ArrayBorrowTests extends BaseEffFunSuite:

  private def rejected(source: String, expected: OwnershipError) =
    semState(source).map { state =>
      val errors = state.errors.collect { case OwnershipProblem(_, problem) =>
        problem
      }
      assert(errors.contains(expected), s"Expected $expected, found ${state.errors}")
    }

  /** Checks a valid program whose analysis is quick only if it shares work between calls. Repeating
    * the work takes minutes, or never ends. The limit leaves room for a slow machine.
    */
  private def analyzedInTime(source: String): IO[Module] =
    semNotFailed(source).timeoutAndForget(20.seconds)

  /** The start and end of each reported error of one kind. */
  private def ranges(errors: List[SemanticError], problem: OwnershipError) =
    errors
      .collect { case OwnershipProblem(expr, `problem`) =>
        expr
      }
      .map(_.spanOpt.map(span => (span.start.index, span.end.index)))

  /** Checks where errors of one kind start. The source may have errors of other kinds. */
  private def reportsAt(source: String, problem: OwnershipError, uses: List[Int]) =
    semVisibleState(source).map { result =>
      val starts = ranges(result.errors, problem).map(_.map(_._1))
      assertEquals(starts, uses.map(Some(_)), result.errors.toString)
    }

  /** Checks the full range of each error and accepts no error of another kind. */
  private def reportsOnly(source: String, problem: OwnershipError, expected: List[(Int, Int)]) =
    semVisibleState(source).map { result =>
      val found = ranges(result.errors, problem)
      assertEquals(found.sorted, expected.sorted.map(Some(_)), result.errors.toString)
      assertEquals(result.errors.size, expected.size)
    }

  for (name, source) <- List(
      "direct return" -> "fn first(xs: Array String): String = xs.[0];;",
      "alias" -> "fn first(xs: Array String): String = let x = xs.[0]; x;;",
      "through PAP" -> "fn first(xs: Array String): String = let get = array_get xs; get 0;;",
      "global" -> """let xs = ["x"]; let x = xs.[0];""",
      "element pointer" -> "fn ptr(xs: Array String): CharPtr = xs.[0].data;;",
      "scalar struct" -> "struct Cell { n: Int }; fn read(xs: Array Cell): Cell = xs.[0];;",
      "owning slot" -> "fn copy(xs: Array String): Unit = xs.[0] = xs.[1];;"
    )
  do
    test(s"borrow cannot escape via $name") {
      rejected(source, OwnershipError.ElementEscape)
    }

  for (name, body) <- List(
      "different index" -> """let x = xs.[0]; xs.[1] = "y"; println x;""",
      "unchecked" -> """let x = xs.![0]; xs.![0] = "x"; println x;""",
      "array alias" -> """let a = xs; let x = xs.[0]; a.[1] = "x"; println x;""",
      "argument" -> """use xs.[0] (replace xs);""",
      "transitive write" -> """let x = xs.[0]; forward xs; println x;""",
      "callee order" -> """after xs.[0] xs;""",
      "PAP" -> """let x = xs.[0]; let write = array_set xs 1; write "x"; println x;""",
      "callback" -> """let x = xs.[0]; let n = run { replace xs; }; println x;""",
      "captured borrow" -> """let x = xs.[0]; let later = { println x; }; forward xs; later ();""",
      "recursive write" -> """let x = xs.[0]; repeat xs 3; println x;"""
    )
  do
    test(s"write invalidates earlier read via $name") {
      rejected(
        s"""
        fn use(x: String, n: Int): Unit = println x;;
        fn replace(xs: Array String): Int = xs.[0] = "new"; 1;;
        fn forward(xs: Array String): Unit = let n = replace xs; ();;
        fn after(x: String, xs: Array String): Unit = forward xs; println x;;
        fn run(f: Unit -> Int): Int = f ();;
        fn repeat(xs: Array String, n: Int): Unit =
          if n > 0 then repeat xs (n - 1); else forward xs;;
        ;
        fn example(xs: Array String): Unit = $body;
      """,
        OwnershipError.InvalidatedElement
      )
    }

  for (name, prefix, read, write) <- List(
      ("a module alias", """let xs = ["old"]; let ys = xs;""", "xs", "ys"),
      ("an alias chain", """let xs = ["old"]; let mid = xs; let ys = mid;""", "ys", "xs"),
      (
        "a field of a module binding",
        """struct Box { words: Array String }; let box = Box ["old"]; let ys = box.words;""",
        "ys",
        "box.words"
      )
    )
  do
    test(s"replacement through $name invalidates the same element") {
      rejected(
        s"""
        $prefix
        fn run(): Unit =
          let old = $read.[0];
          $write.[0] = "changed";
          println old;
        ;
      """,
        OwnershipError.InvalidatedElement
      )
    }

  test("a cloned global has independent elements") {
    semNotFailed("""
      let xs = ["old"];
      let ys = ^xs;
      fn run(): Unit =
        let old = xs.[0];
        ys.[0] = "changed";
        println old;
      ;
    """).void
  }

  private val cleanupEffect = """
    type Item = @metal:repr[mem=heap, free=drop_item] { tag: Int };
    let words = ["old"];
    fn drop_item(item: Item): Unit = words.[0] = "changed";;
    fn helper(): Unit = let items = [Item 1]; ();;
  """

  test("implicit array cleanup propagates element destructor writes to the caller") {
    rejected(
      cleanupEffect + """
        fn run(): Unit = let old = words.[0]; helper (); println old;;
      """,
      OwnershipError.InvalidatedElement
    )
  }

  test("a borrow can end before cleanup and a fresh one can begin afterward") {
    semNotFailed(cleanupEffect + """
      fn run(): Unit =
        let old = words.[0];
        println old;
        helper ();
        println words.[0];
      ;
    """).void
  }

  test("a write to the parent invalidates the row") {
    rejected(
      """
      fn example(rows: Array (Array Int)): Int =
        let row = rows.[0];
        rows.[0] = [1];
        length row;
      ;
    """,
      OwnershipError.InvalidatedElement
    )
  }

  test("copies, unrelated arrays, fresh reads and reads before writes remain valid") {
    semNotFailed("""
      fn before(x: String, xs: Array String): Unit = println x; xs.[0] = "changed";;
      fn valid(xs: Array String, ys: Array String, rows: Array (Array Int)): String =
        let x = xs.[0];
        let other = ys.[0];
        let n = x.length;
        let row = rows.[0];
        row.[0] = 9;
        before x xs;
        println other;
        println (to_str (n + length row));
        let current = xs.[0];
        ^current;
      ;
    """).void
  }

  test("array_init requires independently owned strings") {
    rejected(
      """
      fn bad(s: String): Array String = array_init 2 { i -> s };;
    """,
      OwnershipError.InvalidArrayInitializer
    )
  }

  test("an array write can change the consuming contract of a callable slot") {
    rejected(
      """
      fn text_length(s: String): Int = s.length;;
      fn take(~s: String): Int = s.length;;
      fn rewrite(fs: Array (String -> Int)): Unit = fs.[0] = take;;
      fn example(): Int =
        let fs = [text_length];
        rewrite fs;
        let f = fs.[0];
        let s = int_to_str 8;
        f s;
      ;
    """,
      OwnershipError.ParameterOwnershipMismatch
    )
  }

  test("compatible callable slots retain their borrowing contract") {
    semNotFailed("""
      fn text_length(s: String): Int = s.length;;
      fn twice(s: String): Int = s.length * 2;;
      fn example(): Int =
        let fs = [text_length];
        fs.[0] = twice;
        let f = fs.[0];
        let s = int_to_str 8;
        f s + s.length;
      ;
    """).void
  }

  for call <- List("array_init", "tabulate") do
    val functions = """
      fn tabulate(n: Int, f: Int -> 'T): Array 'T = array_init n f;;
      fn consume(~s: String): Unit = println s;;
    """

    test(s"$call requires a reusable initializer even when every result is owned") {
      def example(use: String): String = functions + s"""
        fn example(): Array String =
          let s = int_to_str 3;
          $call 3 ~{ i -> $use s; int_to_str i };
        ;
      """
      for
        _ <- rejected(example("consume"), OwnershipError.InvalidArrayInitializer)
        _ <- semNotFailed(example("println"))
      yield ()
    }

    test(s"$call requires an owned result even when the initializer is reusable") {
      def example(value: String): String =
        functions + s"fn example(): Array String = $call 3 { i -> $value };;"
      for
        _ <- rejected(example("\"hello\""), OwnershipError.InvalidArrayInitializer)
        _ <- semNotFailed(example("int_to_str i"))
      yield ()
    }

  test("unused local functions cannot return a borrow") {
    rejected(
      """
      fn outer(xs: Array String): Int =
        let f = { i: Int -> xs.[i] };
        1;
      ;
    """,
      OwnershipError.ElementEscape
    )
  }

  test("a scalar field copied before replacement loses the element dependency") {
    semNotFailed("""
      struct Cell { n: Int };
      fn example(xs: Array Cell): Int =
        let count = xs.[0].n;
        xs.[0] = Cell 42;
        count;
      ;
    """).void
  }

  for (name, body) <- List(
      "a parameter" -> "array_init 2 { i -> cell }",
      "a deferred parameter" -> "array_new 2 cell",
      "a deferred local" -> "let c = Cell 1; array_new 2 c",
      "an indirect capture" -> "let c = Cell 1; let f = { c }; array_init 2 { i -> f () }",
      "a global" -> "array_new 2 shared"
    )
  do
    test(s"an initializer cannot reuse an externally owned aggregate via $name") {
      rejected(
        s"""
        struct Cell { n: Int };
        let shared = Cell 1;
        fn example(cell: Cell): Array Cell = $body;;
      """,
        OwnershipError.InvalidArrayInitializer
      )
    }

  test("deferred constructors and clones produce independent scalar-only aggregates") {
    semNotFailed("""
      struct Cell { n: Int };
      fn example(cell: Cell): Int =
        let xs = array_new 2 (Cell cell.n);
        let ys = array_new 2 (^cell);
        length xs + length ys;
      ;
    """).void
  }

  test("an invalid by-name initializer points to its written call") {
    val source = """struct Cell { n: Int };
fn example(cell: Cell): Array Cell =
  array_new 2 cell;
;"""
    reportsAt(source, OwnershipError.InvalidArrayInitializer, List(source.indexOf("array_new")))
  }

  test("a write through another field preserves the first field") {
    semNotFailed("""
      struct Both { left: Array String, right: Array String };
      fn example(b: Both): Unit =
        let old = b.left.[0];
        b.right.[0] = "new";
        println old;
      ;
    """).void
  }

  test("a branch-local owner cannot release storage before the selected element is used") {
    rejected(
      """
      fn example(b: Bool, other: String): Unit =
        let s = if b then
          let xs = [int_to_str 1];
          xs.[0];
        else other;;
        println s;
      ;
    """,
      OwnershipError.ElementEscape
    )
  }

  test("a recursive helper can exchange its array arguments") {
    rejected(
      """
      fn swap(xs: Array String, ys: Array String, n: Int): Unit =
        if n > 0 then swap ys xs (n - 1); else xs.[0] = "a";;
      ;
      fn example(xs: Array String, ys: Array String): Unit =
        let old = ys.[0];
        swap xs ys 1;
        println old;
      ;
    """,
      OwnershipError.InvalidatedElement
    )
  }

  private def exchange(body: String): String = s"""
    fn swap(xs: Array String, ys: Array String, old: String, n: Int): Unit =
      if n > 0 then swap ys xs old (n - 1); else $body;;
    ;
    fn example(xs: Array String, ys: Array String): Unit =
      let old = ys.[0];
      swap xs ys old 1;
    ;
  """

  test("a recursive call checks incoming elements after exchanging their owners") {
    rejected(exchange("""xs.[0] = "a"; println old"""), OwnershipError.InvalidatedElement)
  }

  test("a recursive call can use an incoming element before replacing its slot") {
    semNotFailed(exchange("""println old; xs.[0] = "a"""")).void
  }

  test("a recursive edge can introduce the first borrow of a parameter") {
    rejected(
      """
      fn step(xs: Array String, old: String, n: Int): Unit =
        if n > 0 then step xs xs.[0] (n - 1);
        else xs.[0] = "a"; println old;;
      ;
      fn run(xs: Array String): Unit = step xs "start" 1;;
    """,
      OwnershipError.InvalidatedElement
    )
  }

  test("a fresh borrow on each recursive edge survives the preceding write") {
    semNotFailed("""
      fn renew(xs: Array String, old: String, n: Int): Unit =
        println old;
        xs.[0] = "changed";
        if n > 0 then renew xs xs.[0] (n - 1); else ();;
      ;
      fn run(xs: Array String): Unit = let old = xs.[0]; renew xs old 1;;
    """).void
  }

  test("descending through recursive array fields reaches a stable write summary") {
    semNotFailed("""
      struct Node { children: Array Node, words: Array String };
      fn descend(node: Node, n: Int): Unit =
        if n > 0 then
          let child = node.children.[0];
          descend child (n - 1);
        else node.words.[0] = "changed";;
      ;
    """).void
  }

  test("mutual recursion preserves incoming borrows across exchanged arguments") {
    rejected(
      """
      fn a(xs: Array String, ys: Array String, old: String, n: Int): Unit =
        if n > 0 then b ys xs old (n - 1);
        else xs.[0] = "a"; println old;;
      ;
      fn b(xs: Array String, ys: Array String, old: String, n: Int): Unit = a xs ys old n;;
      fn run(xs: Array String, ys: Array String): Unit =
        let old = ys.[0];
        a xs ys old 1;
      ;
    """,
      OwnershipError.InvalidatedElement
    )
  }

  test("Clone checks the source element across mutations through globals") {
    rejected(
      """
      type Item = @metal:repr { n: Int };
      let items = [Item 1];
      instance Clone Item =
        op ^(x) = items.[0] = Item 2; Item x.n;;
      ;
      fn example(): Array Item = ^items;;
    """,
      OwnershipError.InvalidatedElement
    )
  }

  test("two calls to the same factory own different storage") {
    semNotFailed("""
      fn make(): Array String = let a = ["a"]; a;;
      fn example(): Unit =
        let left = make ();
        let right = make ();
        let saved = left.[0];
        right.[0] = "b";
        println saved;
      ;
    """).void
  }

  test("moving the array into a closure ends its element loans") {
    rejected(
      """
      fn example(): Unit =
        let xs = ["x"];
        let old = xs.[0];
        let f = ~{ length xs };
        println old;
      ;
    """,
      OwnershipError.InvalidatedElement
    )
  }

  // A parenthesized callee carries its own range. An ungrouped call includes its last argument.
  for (read, directSite) <- List(
      "fs.[0]" -> "fs.[0] 12",
      "fs.![0]" -> "fs.![0] 12",
      "array_get fs 0" -> "array_get fs 0 12",
      "array_unsafe_get fs 0" -> "array_unsafe_get fs 0 12",
      "(array_get fs 0)" -> "(array_get fs 0)",
      "(array_unsafe_get fs 0)" -> "(array_unsafe_get fs 0)"
    )
  do
    test(s"report one ownership error per call through $read") {
      def source(body: String): String = s"""
        fn consume(~s: String): Unit = println s;;
        fn check(): Unit =
          let s = int_to_str 3;
          let fs = [~{ i: Int -> $body }];
          $read 12;
          let f = $read;
          f 13; f 14;
        ;
      """
      val invalid = source("consume s")
      val calls   = List(directSite, "f 13", "f 14")
      val sites = calls.map { call =>
        val start = invalid.indexOf(call)
        (start, start + call.length)
      }
      for
        _ <- semNotFailed(source("println s"))
        _ <- reportsOnly(invalid, OwnershipError.CallRequiresOwnership, sites)
      yield ()
    }

  test("a callable read with an unknown consuming contract cannot be invoked") {
    rejected(
      """
      fn apply(fs: Array (String -> Int), s: String): Int =
        let f = fs.[0];
        f s;
      ;
    """,
      OwnershipError.ParameterOwnershipMismatch
    )
  }

  private val knownFunction   = "fn borrow(s: String): Int = s.length;;"
  private val applyFunction   = """
    fn apply(fs: Array (String -> Int), s: String): Int =
      let f = fs.[0];
      f s + s.length;
    ;
  """
  private val callWithLiteral = "fn call(s: String): Int = let fs = [borrow]; apply fs s;;"

  for (name, source) <- List(
      "an uncalled helper" -> applyFunction,
      "a public parameter" -> s"pub $applyFunction $callWithLiteral",
      "a forwarded public parameter" -> s"""
        $applyFunction
        $callWithLiteral
        pub fn run(fs: Array (String -> Int), s: String): Int = apply fs s;;
      """,
      "a native result" -> s"""
        $applyFunction
        fn values(): Array (String -> Int) = @metal:ffi;;
        fn run(s: String): Int = let fs = values (); apply fs s;;
      """,
      "a public callback stored in a literal" -> s"""
        $applyFunction
        pub fn run(cb: String -> Int, s: String): Int = let fs = [cb]; apply fs s;;
        fn call(s: String): Int = run borrow s;;
      """
    )
  do
    test(s"an unrelated literal cannot prove the consuming contract of $name") {
      rejected(
        s"""
        $knownFunction
        fn unrelated(): Int = let fs = [borrow]; length fs;;
        $source
      """,
        OwnershipError.ParameterOwnershipMismatch
      )
    }

  test("known callable slots retain their contract through a private helper") {
    semNotFailed(s"$knownFunction $applyFunction $callWithLiteral").void
  }

  test("known callable slots retain their contract through nested arrays and fields") {
    semNotFailed(s"""
      $knownFunction
      struct Box { fs: Array (String -> Int) };
      fn run(s: String): Int =
        let boxes = [Box [borrow]];
        let box = boxes.[0];
        let f = box.fs.[0];
        f s + s.length;
      ;
    """).void
  }

  for (name, statements) <- List(
      "two slots" -> "let xs = [c, c]; length xs",
      "an alias" -> "let d = c; let xs = [d]; c.n",
      "replacement" -> "let xs = [Cell 0]; xs.![0] = c; c.n"
    )
  do
    test(s"an aggregate without cleanup still moves into the array via $name") {
      rejected(
        s"struct Cell { n: Int }; fn example(): Int = let c = Cell 1; $statements;;",
        OwnershipError.MovedIntoArray
      )
    }

  test("an ordinary parameter cannot supply an owned aggregate slot") {
    rejected(
      "struct Cell { n: Int }; fn example(c: Cell): Array Cell = [c];;",
      OwnershipError.BorrowedSink
    )
  }

  test("a consuming helper cannot store a borrowed scalar-only aggregate in a literal") {
    val prefix  = "struct Cell { n: Int }; fn wrap(~c: Cell): Array Cell = [c];; "
    val invalid = prefix + "fn test(c: Cell): Array Cell = wrap c;;"
    for
      _ <- rejected(invalid, OwnershipError.BorrowedSink)
      _ <- semNotFailed(prefix + "fn test(~c: Cell): Array Cell = wrap c;;")
      _ <- semNotFailed(prefix + "fn test(c: Cell): Array Cell = wrap (^c);;")
    yield ()
  }

  for initializer <- List("array_new 2 (wrap c)", "array_init 2 { i -> wrap c }") do
    test(s"$initializer requires an independent result through a consuming identity") {
      def program(argument: String): String =
        val make = initializer.replace("wrap c", s"wrap $argument")
        s"""
          struct Cell { n: Int };
          fn wrap(~x: Cell): Cell = x;;
          fn test(c: Cell): Array Cell = $make;;
        """

      for
        _ <- rejected(program("c"), OwnershipError.InvalidArrayInitializer)
        _ <- semNotFailed(program("(^c)"))
        _ <- semNotFailed(program("(Cell c.n)"))
      yield ()
    }

  test("an eager operand can lose an owner or a borrow to a later argument") {
    val definitions = """
      struct Cell { n: Int };
      fn pair(a: Cell, b: Int): Int = a.n + b;;
      fn put(~c: Cell): Int = let xs = [c]; length xs;;
      fn test(): Int = let c = Cell 1;
    """
    val moved       = definitions + "pair c (put c);;"
    val loan        = definitions + "let xs = [c]; pair xs.[0] (xs.[0] = Cell 2; 2);;"
    val ownerSite   = moved.indexOf("c (put")
    val loanSite    = loan.indexOf("xs.[0]")
    for
      _ <- reportsOnly(moved, OwnershipError.MovedIntoArray, List((ownerSite, ownerSite + 1)))
      _ <- reportsOnly(
        loan,
        OwnershipError.InvalidatedElement,
        List((loanSite, loanSite + "xs.[0]".length))
      )
      _ <- semNotFailed(definitions + "pair c (put (Cell 2));;")
      _ <- semNotFailed(definitions + "pair c (put (^c));;")
    yield ()
  }

  test("later eager operands stay live while preceding stages produce the callee") {
    val prefix = """
      struct Cell { n: Int };
      fn get(c: Cell): Int = c.n;;
      fn change(xs: Array Cell): Cell -> Int = xs.[0] = Cell 2; get;;
      fn store(~c: Cell): Cell -> Int = let xs = [c]; get;;
      fn example(xs: Array Cell): Int =
    """
    val moved  = prefix + "let c = Cell 1; store c c;;"
    val direct = prefix + "change xs xs.[0];;"
    val named  = prefix + "let old = xs.[0]; change xs old;;"
    for
      _ <- reportsAt(direct, OwnershipError.InvalidatedElement, List(direct.lastIndexOf("xs.[0]")))
      _ <- reportsAt(named, OwnershipError.InvalidatedElement, List(named.lastIndexOf("old")))
      _ <- reportsOnly(
        moved,
        OwnershipError.MovedIntoArray,
        List((moved.lastIndexOf("c;;"), moved.lastIndexOf("c;;") + 1))
      )
      _ <- semNotFailed(prefix + "let c = Cell 1; store c (^c);;")
      _ <- semNotFailed(prefix + "let f = change xs; f xs.[0];;")
      _ <- semNotFailed(prefix + "change xs (^(xs.[0]));;")
      _ <- semNotFailed(prefix + "let ys = [Cell 1]; change xs ys.[0];;")
    yield ()
  }

  test("a moved by-name operand is reported once at its written use") {
    val prefix = "struct Cell { n: Int }; fn example(): Int = let c = Cell 1; let xs = [c]; "
    val source = prefix + "let ys = array_new 2 c; length ys;;"
    for
      _ <- reportsAt(source, OwnershipError.MovedIntoArray, List(source.lastIndexOf("c;")))
      _ <- semNotFailed(prefix + "let ys = array_new 2 (Cell 2); length ys;;")
    yield ()
  }

  test("each written use of an expired borrow retains its own error") {
    val prefix = "struct Cell { n: Int }; fn example(xs: Array Cell): Int = "
    val source = prefix + "let old = xs.[0]; xs.[0] = Cell 2; old.n + old.n;;"
    val uses   = List(source.indexOf("old.n"), source.lastIndexOf("old.n"))
    reportsAt(source, OwnershipError.InvalidatedElement, uses)
  }

  test("clones of expired elements and a fresh read stay valid beside the expired uses") {
    def program(read: String) = s"""
      fn example(): Unit =
        let names = ["Fede", "Silva"];
        let x = ${read}names.[0];
        let y = ${read}names.[1];
        names.[0] = "coco";
        println x;
        println y;
        println names.[0];
      ;
    """
    val source = program("")
    val uses   = List("println x", "println y").map(use => source.indexOf(use) + "println ".length)
    reportsAt(source, OwnershipError.InvalidatedElement, uses) >> semNotFailed(program("^"))
  }

  private val twoArrays = """let xs = [int_to_str 1, "b"]; let ys = [int_to_str 2, "d"];"""

  for (name, declarations, borrow, change) <- List(
      (
        "moving the array into a consuming call",
        "fn sink(~xs: Array String): Unit = println xs.[0];;",
        s"$twoArrays let x = xs.[0];",
        "sink xs;"
      ),
      (
        "moving the array into a literal",
        "",
        s"$twoArrays let x = xs.[0];",
        "let rows = [xs];"
      ),
      (
        "moving the array into a struct",
        "struct Box { words: Array String };",
        s"$twoArrays let x = xs.[0];",
        "let box = Box xs;"
      ),
      (
        "moving the array into a slot",
        "",
        s"let rows = [[int_to_str 0]]; $twoArrays let x = xs.[0];",
        "rows.[0] = xs;"
      ),
      (
        "a write in one branch",
        "",
        s"$twoArrays let x = xs.[0];",
        "if flag then xs.[1] = \"y\"; else ();;"
      ),
      (
        "a write through the first conditional alias",
        "",
        s"$twoArrays let x = xs.[0]; let a = if flag then xs; else ys;;",
        "a.[1] = \"y\";"
      ),
      (
        "a write through the second conditional alias",
        "",
        s"$twoArrays let x = ys.[0]; let a = if flag then xs; else ys;;",
        "a.[1] = \"y\";"
      ),
      (
        "a native call that receives the array",
        "fn touch(xs: Array String): Unit = @metal:ffi;;",
        s"$twoArrays let x = xs.[0];",
        "touch xs;"
      ),
      (
        "replacing the struct that holds a borrowed field",
        "struct Named { name: String };",
        "let xs = [Named (int_to_str 1)]; let x = xs.[0].name;",
        "xs.[0] = Named (int_to_str 2);"
      ),
      (
        "calling a partially applied setter",
        "",
        s"$twoArrays let x = xs.[0]; let write = array_set xs 1;",
        "write \"y\";"
      )
    )
  do
    test(s"$name ends a borrow but allows its earlier use") {
      def program(body: String) =
        s"$declarations fn example(flag: Bool): Unit = $borrow $body println \"end\";;"
      val source = program(s"$change println x;")
      val use    = source.lastIndexOf("println x;") + "println ".length
      reportsAt(source, OwnershipError.InvalidatedElement, List(use)) >>
        semNotFailed(program(s"println x; $change"))
    }

  test("a callback that reads the array leaves its borrows valid") {
    semNotFailed("""
      fn peek(xs: Array String): Int = println xs.[1]; 1;;
      fn run(f: Unit -> Int): Int = f ();;
      fn example(xs: Array String): Unit =
        let x = xs.[0];
        let n = run { peek xs };
        println x;
      ;
    """)
  }

  for (name, arguments, borrowed) <- List(
      ("the same arrays", "xs ys", "xs"),
      ("exchanged arrays", "ys xs", "ys")
    )
  do
    test(s"a borrow used after a recursive call with $name expires inside the callee") {
      def program(owner: String) = s"""
        fn step(xs: Array String, ys: Array String, old: String, n: Int): Unit =
          if n > 0 then step $arguments old (n - 1); println old;
          else xs.[0] = "a";
          ;
        ;
        fn example(xs: Array String, ys: Array String, zs: Array String): Unit =
          let old = $owner.[0];
          step xs ys old 1;
        ;
      """
      val source = program(borrowed)
      val use    = source.indexOf("println old") + "println ".length
      reportsAt(source, OwnershipError.InvalidatedElement, List(use)) >>
        semNotFailed(program("zs"))
    }

  for (name, body) <- List(
      "a literal" -> "let fs = [constant, int_to_str]; let t = fs.[1] 7;",
      "a later write" ->
        "let fs = [constant]; rewrite fs; let f = fs.[0]; let t = f 7;"
    )
  do
    test(s"callable slots must agree on result ownership across $name") {
      rejected(
        s"""
        fn constant(n: Int): String = "literal";;
        fn rewrite(fs: Array (Int -> String)): Unit = fs.[0] = int_to_str;;
        fn example(): Unit = $body println t;;
      """,
        OwnershipError.ResultOwnershipMismatch
      )
    }

  test("a write inside the callee invalidates its own input at the first subsequent use") {
    val source = """
      struct Cell { n: Int };
      fn change(xs: Array Cell, c: Cell): Int = xs.[0] = Cell 2; c.n;;
      fn example(xs: Array Cell): Int = change xs xs.[0];;
    """
    for
      _ <- reportsAt(source, OwnershipError.InvalidatedElement, List(source.indexOf("c.n")))
      _ <- semNotFailed(source.replace("change xs xs.[0]", "change xs (^(xs.[0]))"))
    yield ()
  }

  test("a direct lambda borrows each ordinary parameter even when its argument is fresh") {
    val prefix = "struct Cell { n: Int }; fn test(): Array Cell = "
    for
      _ <- rejected(prefix + "{ c: Cell -> [c] } (Cell 1);;", OwnershipError.BorrowedSink)
      _ <- rejected(
        prefix + "{ a: Cell, b: Int -> [a] } (Cell 1) 2;;",
        OwnershipError.BorrowedSink
      )
      _ <- semNotFailed(prefix + "{ ~c: Cell -> [c] } (Cell 1);;")
      _ <- semNotFailed(prefix + "{ c: Cell -> [^c] } (Cell 1);;")
    yield ()
  }

  for setter <- List("array_set", "array_unsafe_set") do
    test(s"a partial $setter reports each borrowed replacement at the invocation") {
      val header = """
        struct Cell { n: Int };
        fn test(xs: Array Cell, c: Cell): Unit =
      """
      val prefix = header + s"let put = $setter xs 0; "
      val bad    = "put c"
      val good   = "put (^c)"
      def check(first: String, last: String) =
        val source = prefix + s"$first; $good; $last;;"
        val sites  = bad.r.findAllMatchIn(source).toList.map(m => (m.start, m.end))
        reportsOnly(source, OwnershipError.BorrowedSink, sites)

      val direct = s"$setter xs 0 c"
      for
        _ <- check(bad, bad)
        _ <- check(bad, good)
        _ <- check(good, bad)
        _ <- reportsOnly(
          header + direct + ";;",
          OwnershipError.BorrowedSink,
          List((header.length, header.length + direct.length))
        )
        _ <- semNotFailed(prefix + "();;")
        _ <- semNotFailed(prefix + s"$good; $good;;")
      yield ()
    }

  test("an array-building helper preserves the caller's aggregate identity") {
    val prefix = """
      struct Cell { n: Int };
      fn pair(~a: Cell, ~b: Cell): Array Cell = [a, b];;
      fn test(): Array Cell = let c = Cell 1;
    """
    for
      _ <- rejected(prefix + "pair c c;;", OwnershipError.MovedIntoArray)
      _ <- semNotFailed(prefix + "pair (^c) c;;")
    yield ()
  }

  test("an unrelated array leaves ordinary scalar-only struct calls unchanged") {
    val source = """
      struct Cell { n: Int };
      fn consume(~c: Cell): Unit = ();;
      fn test(): Int = let c = Cell 1; consume c; c.n;;
    """
    for
      _ <- semNotFailed(source)
      _ <- semNotFailed(source + "fn other() = [123];;")
      _ <- semNotFailed(source + "fn other() = [\"x\"];;")
      _ <- rejected(
        source.replace("consume c", "let xs = store c") + "fn store(~c: Cell) = [c];;",
        OwnershipError.MovedIntoArray
      )
    yield ()
  }

  test("scalar call chains coexist with unrelated array operations") {
    val chain = (1 to 24)
      .map { n =>
        val call = s"f${n - 1} x"
        s"fn f$n(x: Int): Int = if x == 0 then $call + 1; else $call + 2;; ;"
      }
      .mkString("\n")
    val program = s"""
      fn f0(x: Int): Int = 0;;
      $chain
      fn other() = ["x"];;
    """
    semNotFailed(program).void
  }

  test("scalar signatures still propagate writes to global arrays") {
    rejected(
      """
      struct Cell { n: Int };
      let cells = [Cell 1];
      fn edit(n: Int): Int = cells.[0] = Cell n; n;;
      fn forward(n: Int): Int = edit n;;
      fn example(): Int =
        let old = cells.[0];
        let n = forward 2;
        old.n + n;
      ;
    """,
      OwnershipError.InvalidatedElement
    )
  }

  test("clones and consuming parameters supply independent aggregate slots") {
    semNotFailed("""
      struct Cell { n: Int };
      fn example(~c: Cell): Array Cell = [^c, ^c, c];;
    """).void
  }

  test("each factory call can supply a separate aggregate without cleanup") {
    semNotFailed("""
      struct Cell { n: Int };
      fn make(): Cell = let c = Cell 1; c;;
      fn example(): Int =
        let a = make ();
        let b = make ();
        let xs = [a];
        let ys = [b];
        length xs + length ys;
      ;
    """).void
  }

  for (name, declaration) <- List(
      "default" -> "fn same(xs: Array String): Array String = @metal:ffi;;",
      "static" -> "fn same(xs: Array String): Array String = @metal:ffi[mem=static];;",
      "wrapped" -> """
        fn native(xs: Array String): Array String = @metal:ffi;;
        fn same(xs: Array String): Array String = native xs;;
      """
    )
  do
    test(s"a $name native array result can alias its argument") {
      def example(write: String, use: String) = s"""
        $declaration
        fn test(xs: Array String, other: Array String): Unit =
          let ys = same xs;
          let x = xs.[0];
          $write.[0] = "new";
          println $use;
        ;
      """
      for
        _ <- rejected(example("ys", "x"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("ys", "xs.[0]"))
        _ <- semNotFailed(example("other", "x"))
      yield ()
    }

  test("native results share storage across calls and through struct fields") {
    val prefix                = """
      struct Holder { items: Array String };
      fn stored(): Array String = @metal:ffi;;
      fn items(h: Holder): Array String = @metal:ffi;;
      fn hold(xs: Array String): Holder = @metal:ffi;;
      fn made(): Array String = @metal:ffi[mem=alloc];;
      fn touch(h: Holder): Unit = @metal:ffi;;
    """
    def example(body: String) = s"$prefix fn test(h: Holder, xs: Array String): Unit = $body;"
    for
      _ <- rejected(
        example("""let a = stored (); let b = stored (); let x = a.[0]; b.[0] = "y"; println x;"""),
        OwnershipError.InvalidatedElement
      )
      _ <- rejected(
        example("""let a = items h; let x = h.items.[0]; a.[0] = "y"; println x;"""),
        OwnershipError.InvalidatedElement
      )
      _ <- rejected(
        example("""let a = hold xs; let x = xs.[0]; a.items.[0] = "y"; println x;"""),
        OwnershipError.InvalidatedElement
      )
      _ <- rejected(
        example("let x = h.items.[0]; touch h; println x;"),
        OwnershipError.InvalidatedElement
      )
      _ <- semNotFailed(
        example("""let a = made (); let b = made (); let x = a.[0]; b.[0] = "y"; println x;""")
      )
    yield ()
  }

  test("a native function can return a borrowed element or call back into a write") {
    val prefix                = """
      fn view(s: String): String = @metal:ffi;;
      fn each(f: Int -> Unit): Unit = @metal:ffi;;
    """
    def example(body: String) = s"$prefix fn test(xs: Array String): Unit = $body;"
    for
      _ <- rejected(
        example("""let x = view xs.[0]; xs.[0] = "y"; println x;"""),
        OwnershipError.InvalidatedElement
      )
      _ <- semNotFailed(example("""println (view xs.[0]); xs.[0] = "y";"""))
      _ <- rejected(
        example("""let x = xs.[0]; each { i: Int -> xs.[i] = "y"; }; println x;"""),
        OwnershipError.InvalidatedElement
      )
      _ <- semNotFailed(example("let x = xs.[0]; each { i: Int -> println xs.[i]; }; println x;"))
    yield ()
  }

  for (name, release) <- List(
      "uncalled" -> "let f = ~{ println (to_str (length items)); };",
      "called" -> "let f = ~{ println (to_str (length items)); }; f ();",
      "moved into an array" -> "let fs = [~{ println (to_str (length items)); }];",
      "moved into a struct" -> "let h = Later ~{ println (to_str (length items)); };",
      "captured by another closure" ->
        "let f = ~{ println (to_str (length items)); }; let g = ~{ f (); };"
    )
  do
    test(s"releasing a closure that is $name runs the destructors of its captures") {
      def example(body: String, use: String) = s"""
        type Item = @metal:repr[mem=heap, free=drop_item] { tag: Int };
        struct Later { run: Unit -> Unit };
        let words = ["old"];
        fn drop_item(item: Item): Unit = words.[0] = "new";;
        fn helper(): Unit = let items = [Item 1]; $body ();;
        fn test(): Unit = let old = words.[0]; helper (); println $use;;
      """
      for
        _ <- rejected(example(release, "old"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example(release, "words.[0]"))
      yield ()
    }

  test("a closure without destructive captures preserves other element borrows") {
    semNotFailed("""
      fn helper(): Unit = let own = ["x"]; let f = ~{ println own.[0]; }; f ();;
      fn test(words: Array String): Unit = let old = words.[0]; helper (); println old;;
    """)
  }

  for (name, onRecursion, onEnd) <- List(
      ("the caller", "println old;", "w 0;"),
      ("the last call", "();", "w 0; println old;")
    )
  do
    test(s"recursion checks a write through a captured array before a use in $name") {
      def example(next: String, element: String) = s"""
        fn step(
          xs: Array String, ys: Array String, old: String, w: Int -> Unit, n: Int
        ): Unit =
          if n > 0 then
            step $next old { i: Int -> xs.[i] = "new"; } (n - 1);
            $onRecursion
          else $onEnd
          ;
        ;
        fn test(xs: Array String, ys: Array String): Unit =
          let old = $element;
          step xs ys old { i: Int -> (); } 2;
        ;
      """
      for
        _ <- rejected(example("ys ys", "ys.[0]"), OwnershipError.InvalidatedElement)
        _ <- rejected(example("ys xs", "ys.[0]"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("ys ys", "^ys.[0]"))
      yield ()
    }

  test("a caller's borrow ends when recursion replaces the callable or its captures") {
    def example(next: String) = s"""
      fn step(xs: Array String, ys: Array String, w: Int -> Unit, n: Int): Unit =
        if n > 0 then step ys ys $next (n - 1); else w 0;;
      ;
      fn test(xs: Array String, ys: Array String): Unit =
        let old = ys.[0];
        step xs ys { i: Int -> (); } 2;
        println old;
      ;
    """
    for
      _ <- rejected(example("""{ i: Int -> xs.[i] = "x"; }"""), OwnershipError.InvalidatedElement)
      _ <- rejected(example("""{ i: Int -> ys.[i] = "x"; }"""), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("{ i: Int -> println ys.[i]; }"))
    yield ()
  }

  test("recursion that captures its previous closure terminates with its writes") {
    def example(effect: String) = s"""
      fn walk(xs: Array String, old: String, k: Int -> Unit, n: Int): Unit =
        if n > 0 then
          walk xs old { i: Int -> $effect k i; } (n - 1);
          println old;
        else k 0;
        ;
      ;
      fn test(xs: Array String): Unit = walk xs xs.[0] { i: Int -> (); } 3;;
    """
    for
      _ <- rejected(example("""xs.[i] = "new";"""), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("println xs.[i];"))
    yield ()
  }

  test("descending through recursive fields with a callback reaches a stable write summary") {
    def example(effect: String) = s"""
      struct Node { children: Array Node, words: Array String };
      fn each(node: Node, f: Array String -> Unit, n: Int): Unit =
        if n > 0 then
          let child = node.children.[0];
          each child f (n - 1);
        else f node.words;;
      ;
      fn test(node: Node): Unit =
        let old = node.words.[0];
        each node { words: Array String -> $effect; } 4;
        println old;
      ;
    """
    for
      _ <- rejected(example("""words.[0] = "x""""), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("println words.[0]"))
    yield ()
  }

  test("recursion checks its body again when two arguments become the same array") {
    def example(next: String) = s"""
      fn f(xs: Array String, ys: Array String, n: Int): Unit =
        if n > 0 then f $next (n - 1);
        else
          let old = xs.[0];
          ys.[0] = "new";
          println old;
        ;
      ;
      fn test(xs: Array String, ys: Array String): Unit = f xs ys 1;;
    """
    for
      _ <- rejected(example("xs xs"), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("ys xs"))
    yield ()
  }

  test("recursion checks its body again when an argument becomes part of another") {
    def example(next: String) = s"""
      struct Node { children: Array Node, words: Array String };
      fn f(node: Node, ys: Array String, n: Int): Unit =
        if n > 1 then let c = node.children.[0]; f c ys (n - 1);
        elif n > 0 then f node $next (n - 1);
        else let old = node.words.[0]; ys.[0] = "new"; println old;
        ;
      ;
    """
    for
      _ <- rejected(example("node.words"), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("ys"))
    yield ()
  }

  test("a recursive result can alias any argument that a later call returns") {
    def example(write: String) = s"""
      fn same(xs: Array String): Array String = @metal:ffi;;
      fn pick(xs: Array String, ys: Array String, n: Int): Array String =
        if n > 0 then pick ys xs (n - 1); else same xs;;
      ;
      fn test(xs: Array String, ys: Array String, zs: Array String): Unit =
        let got = pick xs ys 1;
        let old = ys.[0];
        $write.[0] = "new";
        println old;
      ;
    """
    for
      _ <- rejected(example("got"), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("zs"))
    yield ()
  }

  test("a parent keeps its borrowed child while recursion changes the child's fields") {
    def example(write: String) = s"""
      struct Node { children: Array Node, words: Array String };
      fn visit(node: Node, n: Int): Unit =
        if n > 0 then
          let child = node.children.[0];
          $write;
          visit child (n - 1);
          println child.words.[0];
        else ();
        ;
      ;
      fn test(node: Node): Unit = visit node 3;;
    """
    val replaced = example("node.children.[0] = Node [] []")
    val uses     = List("visit child", "println child").map(replaced.indexOf)
    val starts   = uses.map(replaced.indexOf("child", _))
    for
      _ <- semNotFailed(example("""node.words.[0] = "new""""))
      _ <- reportsAt(replaced, OwnershipError.InvalidatedElement, starts)
    yield ()
  }

  test("a recursive call's own arrays are separate from its caller's") {
    semNotFailed("""
      fn walk(xs: Array String, ys: Array String, n: Int): Unit =
        if n > 0 then
          let next = ["a"];
          let old = xs.[0];
          next.[0] = "b";
          println old;
          let own = next.[0];
          walk next next (n - 1);
          println own;
        else println ys.[0];
        ;
      ;
      fn test(xs: Array String, ys: Array String): Unit = walk xs ys 3;;
    """)
  }

  test("a native function that receives callable slots leaves their contract unknown") {
    def example(input: String, call: String) = s"""
      struct Table { calls: Array (String -> Int) };
      fn fill(xs: $input): Unit = @metal:ffi;;
      fn borrow(s: String): Int = s.length;;
      fn unrelated(): Int = let fs = [borrow]; length fs;;
      fn test(s: String): Int = let fs = [borrow]; $call;;
    """
    val read = "let f = fs.[0]; f s"
    for
      _ <- rejected(
        example("Array (String -> Int)", s"fill fs; $read"),
        OwnershipError.ParameterOwnershipMismatch
      )
      _ <- rejected(example("Table", read), OwnershipError.ParameterOwnershipMismatch)
      _ <- semNotFailed(example("Array (Int -> Int)", read))
      _ <- semNotFailed(example("Array (String -> Int)", "fill fs; length fs"))
    yield ()
  }

  for elsewhere <- List("length [Cell 0]", "0") do
    test(s"a move closure over a struct without cleanup stays usable beside $elsewhere") {
      semNotFailed(s"""
        struct Cell { n: Int };
        fn unrelated(): Int = length ["a"];;
        fn test(): Int =
          let c = Cell 1;
          let f = ~{ c.n };
          let n = $elsewhere;
          f () + c.n + n;
        ;
      """)
    }

  test("capturing a struct without cleanup leaves the caller's value usable") {
    val definitions = """
      struct Cell { n: Int };
      fn other(): Array Cell = [Cell 2];;
    """
    for
      _ <- semNotFailed(definitions + """
        fn eat(~c: Cell): Int = let f = ~{ c.n }; f ();;
        fn test(): Int = let c = Cell 1; let r = eat c; r + c.n;;
      """)
      _ <- rejected(
        definitions + """
          fn eat(~c: Cell): Int = let xs = [c]; length xs;;
          fn test(): Int = let c = Cell 1; let r = eat c; r + c.n;;
        """,
        OwnershipError.MovedIntoArray
      )
    yield ()
  }

  for initializer <- List(
      "array_init 2 pick",
      "array_init 2 { i: Int -> inc }",
      "array_new 2 inc"
    )
  do
    test(s"$initializer can share a function without captures between slots") {
      semNotFailed(s"""
        fn inc(x: Int): Int = x + 1;;
        fn dec(x: Int): Int = x - 1;;
        fn pick(i: Int): Int -> Int = if i == 0 then inc; else dec; ; ;
        fn test(): Int = let fs: Array (Int -> Int) = $initializer; fs.[0] 1;;
      """)
    }

  test("a helper can forward a function operand to every slot") {
    def example(operand: String) = s"""
      fn inc(x: Int): Int = x + 1;;
      fn native(): Int -> Int = @metal:ffi;;
      fn repeat(size: Int, => ~value: Int -> Int): Array (Int -> Int) =
        array_init size { i: Int -> value };
      ;
      fn test(n: Int): Int = length (repeat 2 $operand);;
    """
    for
      _ <- semNotFailed(example("inc"))
      _ <- semNotFailed(example("~{ x: Int -> x + n; }"))
      _ <- rejected(example("(native ())"), OwnershipError.InvalidArrayInitializer)
    yield ()
  }

  test("an initializer cannot share a function with captures between slots") {
    rejected(
      """
        fn test(n: Int): Int =
          let add = { x: Int -> x + n; };
          let fs: Array (Int -> Int) = array_init 2 { i: Int -> add };
          fs.[0] 1;
        ;
      """,
      OwnershipError.InvalidArrayInitializer
    )
  }

  for (name, call) <- List(
      "a consuming parameter" -> "sink OPERAND;",
      "an alias of a consuming function" -> "let s = sink; s OPERAND;",
      "a struct" -> "let b = Box OPERAND;",
      "an array literal" -> "let ys = [OPERAND];",
      "a slot" -> "xs.[1] = OPERAND;"
    )
  do
    test(s"a borrowed element given to $name has one error, at the operand"):
      def example(operand: String): String = s"""
        struct Box { s: String };
        fn sink(~s: String): Unit = println s;;
        fn test(xs: Array String): Unit = ${call.replace("OPERAND", operand)} println "end";;
      """
      val source = example("xs.[0]")
      val start  = source.indexOf("xs.[0]")
      for
        _ <- reportsOnly(source, OwnershipError.ElementEscape, List(start -> (start + 6)))
        _ <- semNotFailed(example("(^(xs.[0]))"))
      yield ()

  test("a new struct cannot hold a borrowed element that needs no cleanup"):
    def example(cell: String): String = s"""
      struct Cell { n: Int };
      struct Box { cell: Cell };
      fn test(xs: Array Cell): Int = let b = Box $cell; b.cell.n;;
    """
    val source = example("xs.[0]")
    val start  = source.indexOf("xs.[0]")
    for
      _ <- reportsOnly(source, OwnershipError.ElementEscape, List(start -> (start + 6)))
      _ <- semNotFailed(example("(Cell 1)"))
    yield ()

  test("each borrowed element of one call has its own error"):
    val source = """
      fn two(~a: String, ~b: String): Unit = println a;;
      fn test(xs: Array String): Unit = two xs.[0] xs.[1];;
    """
    val sites =
      List("xs.[0]", "xs.[1]").map(source.indexOf(_)).map(start => start -> (start + 6))
    reportsOnly(source, OwnershipError.ElementEscape, sites)

  for (name, statements, message) <- List(
      (
        "passed on",
        "sink x;",
        "Cannot pass borrowed value 'x' to consuming parameter 's'"
      ),
      (
        "captured by a move closure",
        "let f = ~{ println x; }; f ();",
        "Cannot capture borrowed heap binding 'x' in a closure"
      )
    )
  do
    test(s"a named element that is $name has one error, which names it"):
      val source = s"""
        fn sink(~s: String): Unit = println s;;
        fn test(xs: Array String): Unit = let x = xs.[0]; $statements;
      """
      for
        _ <- rejected(source, OwnershipError.ElementEscape)
        result <- semVisibleState(source)
      yield assertEquals(result.errors.map(diagnosticMessage), List(message))

  test("a rejected statement does not hide an escape after it"):
    val source = """
      fn sink(~s: String): Unit = println s;;
      fn first(xs: Array String, y: String): String = sink y; xs.[0];;
    """
    semVisibleState(source).map { result =>
      assertEquals(ranges(result.errors, OwnershipError.ElementEscape).size, 1)
      assertEquals(result.errors.size, 2, result.errors.toString)
    }

  test("a borrowed element in one branch of an operand has one error, at the branch"):
    val source = """
      fn sink(~s: String): Unit = println s;;
      fn test(xs: Array String, b: Bool): Unit = sink (if b then xs.[0]; else int_to_str 1;);;
    """
    val start  = source.indexOf("xs.[0]")
    reportsOnly(source, OwnershipError.BorrowedSink, List(start -> (start + 6)))

  test("a field of a borrowed element has one error as an operand"):
    val source = """
      struct Box { s: String };
      fn sink(~s: String): Unit = println s;;
      fn test(xs: Array Box): Unit = sink xs.[0].s;;
    """
    val start  = source.indexOf("xs.[0].s")
    reportsOnly(source, OwnershipError.ElementEscape, List(start -> (start + 8)))

  test("a partial application of a borrowed element has one error"):
    val source = """
      fn two(~a: String, n: Int): Unit = println a;;
      fn test(xs: Array String): Unit = let x = xs.[0]; let g = two x; g 1;;
    """
    semVisibleState(source).map { result =>
      val message = "Cannot capture borrowed heap binding 'x' in a closure"
      assertEquals(result.errors.map(diagnosticMessage), List(message))
    }

  for (name, source) <- List(
      "a function of the module" -> "let xs = [hello];",
      "a function that native code can supply" ->
        "let f = if b then supply 1; else hello;; let xs = [f];"
    )
  do
    for (callee, call) <- List("a function" -> "two x", "a constructor" -> "Pair x") do
      test(s"a partial application of $callee cannot take a borrowed element that is $name"):
        val program = s"""
          struct Pair { f: Unit -> Unit, n: Int };
          fn hello(): Unit = println "hello";;
          fn two(~k: Unit -> Unit, n: Int): Unit = k ();;
          fn supply(n: Int): Unit -> Unit = @metal:ffi[mem=alloc];;
          fn test(b: Bool): Unit =
            $source
            let x = xs.[0];
            let g = $call;
            println "end";
          ;
        """
        rejected(program, OwnershipError.ElementEscape)

  test("a partial application inside a function cannot take that function's borrowed element"):
    rejected(
      """
        fn two(~k: Int -> Unit, n: Int): Unit = k n;;
        fn test(xs: Array String): Unit =
          let x = xs.[0];
          fn loop(n: Int): Unit =
            if n > 0 then
              let g = two loop;
              g (n - 1);
            else println x;
            ;
          ;
          loop 1;
        ;
      """,
      OwnershipError.ElementEscape
    )

  test("a partial application that borrows an element keeps the borrow"):
    def example(first: String, second: String): String = s"""
      fn show(s: String, n: Int): Unit = println s;;
      fn test(xs: Array String): Unit = let x = xs.[0]; let g = show x; $first; $second;;
    """
    val write = "xs.[0] = \"new\""
    for
      _ <- semNotFailed(example("g 1", write))
      _ <- rejected(example(write, "g 1"), OwnershipError.InvalidatedElement)
    yield ()

  for (name, other, expired) <- List(
      ("an array element", "xss.[0]", OwnershipError.ElementEscape),
      ("another array", "words", OwnershipError.InvalidatedElement),
      ("an array from native code", "supply ()", OwnershipError.ElementEscape)
    )
  do
    def program(body: String): String = s"""
      fn supply(): Array String = @metal:ffi;;
      fn test(xss: Array (Array String), words: Array String, b: Bool): Unit =
        ${body.replace("VALUE", s"if b then $other; else [int_to_str 1];")}
      ;
    """

    test(s"an element of $name or a new one cannot be used after the scope of that array"):
      val alias = "let r = (let ys = VALUE; let zs = ys; zs.[0]); println r;"
      for
        _ <- rejected(program("let r = (let ys = VALUE; ys.[0]); println r;"), expired)
        _ <- rejected(program(alias), expired)
      yield ()

    test(s"an element of $name or a new one cannot be used after that array moves"):
      val moved =
        "let ys = VALUE; let e = ys.[0]; let n = (let zs = ys; println zs.[0]; 1); println e;"
      rejected(program(moved), OwnershipError.InvalidatedElement)

  for (name, other) <- List(
      "another array" -> "words",
      "an array from native code" -> "supply ()"
    )
  do
    test(s"an element of $name or a new one can be used and cloned in the scope of that array"):
      semNotFailed(s"""
        fn supply(): Array String = @metal:ffi;;
        fn test(words: Array String, b: Bool): Unit =
          let r = (let ys = if b then $other; else [int_to_str 1];; println ys.[0]; ^(ys.[0]));
          println r;
        ;
      """)

  test("an element of an array that is always from native code can leave a scope"):
    semNotFailed("""
      fn supply(): Array String = @metal:ffi;;
      fn test(): Unit = let r = (let ys = supply (); ys.[0]); println r;;
    """)

  test("an escape of one element leaves the borrow of another"):
    val source = """
      fn test(xs: Array String, b: Bool): Unit =
        let r = (let ys = [int_to_str 1]; if b then ys.[0]; else xs.[0];);
        xs.[0] = "new";
        println r;
      ;
    """
    semVisibleState(source).map { result =>
      assertEquals(ranges(result.errors, OwnershipError.ElementEscape).size, 1)
      assertEquals(ranges(result.errors, OwnershipError.InvalidatedElement).size, 1)
    }

  test("a caller can use a function whose result is reported as an escape"):
    val source = """
      type Holder = @metal:repr { run: Unit -> Unit };
      fn poke(): Unit = println "poke";;
      fn make(): Holder = let holders = [Holder poke]; holders.[0];;
      pub fn main(): Unit = let h = make (); h.run ();;
    """
    val start  = source.indexOf("holders.[0]")
    reportsOnly(source, OwnershipError.ElementEscape, List(start -> (start + 11)))

  test("a struct that moves inside a recursive call cannot be used after it"):
    def example(next: String): String = s"""
      struct Pair { x: Int, y: Int };
      fn put(~p: Pair, n: Int): Int =
        if n > 0 then
          let r = put p (n - 1);
          r + $next.x;
        else
          let ps = [p];
          ps.[0].y;
        ;
      ;
    """
    for
      _ <- rejected(example("p"), OwnershipError.MovedIntoArray)
      _ <- semNotFailed(example("(Pair 1 2)"))
    yield ()

  test("a callee that consumes an element has no error of its own"):
    val source = """
      struct Holder { run: Unit -> Unit };
      fn go(~h: Holder): Unit = h.run ();;
      fn test(hs: Array Holder): Unit = go hs.[0];;
    """
    val start  = source.indexOf("hs.[0]")
    reportsOnly(source, OwnershipError.ElementEscape, List(start -> (start + 6)))

  for (name, source) <- List(
      "a literal's result" -> "fn test(): String = let xs = [int_to_str 1]; xs.[0];;",
      "a by-name operand" -> "fn test(xs: Array String): Array String = array_new 2 xs.[0];;"
    )
  do
    test(s"an element that escapes through $name has one escape error") {
      for
        _ <- reportsAt(source, OwnershipError.ElementEscape, List(source.lastIndexOf("xs.[0]")))
        _ <- reportsAt(source, OwnershipError.InvalidatedElement, Nil)
      yield ()
    }

  test("a native struct result with a string keeps the element borrow"):
    def example(field: String, read: String, show: String): String = s"""
      struct View { p: $field };
      struct Outer { view: View };
      fn view(s: String): View = @metal:ffi;;
      fn nested(s: String): Outer = @metal:ffi;;
      fn test(xs: Array String): Unit =
        let v = $read;
        xs.[0] = "y";
        println $show;
      ;
    """
    for
      _ <- rejected(example("String", "view xs.[0]", "v.p"), OwnershipError.InvalidatedElement)
      _ <- rejected(
        example("String", "(nested xs.[0]).view", "v.p"),
        OwnershipError.InvalidatedElement
      )
      _ <- semNotFailed(example("Int", "view xs.[0]", "(int_to_str v.p)"))
    yield ()

  test("a native result cannot escape the function that owns its array"):
    rejected(
      """
      fn part(s: String): String = @metal:ffi;;
      fn test(): String =
        let xs = ["a"];
        part xs.[0];
      ;
      """,
      OwnershipError.ElementEscape
    )

  test("a raw pointer that a native function returns has no borrow"):
    semNotFailed("""
      struct View { p: CharPtr };
      type Pair = @metal:repr { p: RawPtr, n: Int };
      fn data(s: String): CharPtr = @metal:ffi;;
      fn view(s: String): View = @metal:ffi;;
      fn compile(sources: Array String): RawPtr = @metal:ffi;;
      fn handler(): String -> CharPtr = @metal:ffi;;
      fn show(p: CharPtr): Unit = @metal:ffi;;
      fn use(p: RawPtr): Unit = @metal:ffi;;
      fn load(): RawPtr = let sources = ["a"]; compile sources;;
      pub fn main(): Unit =
        let xs = ["a"];
        let p = data xs.[0];
        let v = View p;
        let ps = [data xs.[0]];
        let w = view xs.[0];
        let f = handler ();
        let q = f xs.[0];
        let pair = Pair (load ()) 1;
        xs.[0] = "new";
        show v.p; show ps.[0]; show w.p; show q; use pair.p;
      ;
    """)

  for (name, field) <- List("a string" -> "s: String", "a native handle" -> "b: Buffer") do
    test(s"a raw pointer ends with the native struct that also holds $name"):
      def example(write: String): String = s"""
        struct View { p: CharPtr, $field };
        fn view(s: String): View = @metal:ffi;;
        fn show(p: CharPtr): Unit = @metal:ffi;;
        fn test(xs: Array String, ys: Array String): Unit =
          let w = view xs.[0];
          $write.[0] = "new";
          show w.p;
        ;
      """
      for
        _ <- rejected(example("xs"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("ys"))
      yield ()

  test("a pointer read from an element's field ends when the element is replaced"):
    def example(write: String): String = s"""
      fn show(p: CharPtr): Unit = @metal:ffi;;
      fn test(xs: Array String, ys: Array String): Unit =
        let p = xs.[0].data;
        $write.[0] = "new";
        show p;
      ;
    """
    for
      _ <- rejected(example("xs"), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("ys"))
    yield ()

  test("a fresh array stays independent when recursion shifts several arrays"):
    def example(written: String): String = s"""
      fn f(a: Array String, b: Array String, c: Array String, n: Int): Unit =
        if n > 0 then
          let next = ["a"];
          let old = a.[0];
          $written.[0] = "b";
          println old;
          f next a b (n - 1);
        ;
      ;
      pub fn main(): Unit =
        let xs = ["x"];
        f xs xs xs 3;
      ;
    """
    for
      _ <- semNotFailed(example("next"))
      _ <- rejected(example("b"), OwnershipError.InvalidatedElement)
    yield ()

  test("releasing a captured closure runs only the destructors of its own captures"):
    def example(captured: String): String = s"""
      type Item = @metal:repr[mem=heap, free=drop_item] { tag: Int };
      let words = ["old"];
      fn drop_item(item: Item): Unit = words.[0] = "new";;
      fn other(): Unit =
        let items = [Item 1];
        let f = ~{ println (int_to_str (length items)); };
        ();
      ;
      fn helper(): Unit =
        let own = $captured;
        let f = ~{ println (int_to_str (length own)); };
        let g = ~{ f (); };
        g ();
      ;
      pub fn main(): Unit =
        let old = words.[0];
        helper ();
        println old;
      ;
    """
    for
      _ <- semNotFailed(example("[int_to_str 7]"))
      _ <- rejected(example("[Item 1]"), OwnershipError.InvalidatedElement)
    yield ()

  test("recursion that adds a fresh array on every call still checks its borrows"):
    def example(passed: String): String = s"""
      fn f(xs: Array String, ys: Array String, n: Int): Unit =
        let next = ["a"];
        let old = xs.[0];
        next.[0] = "b";
        println old;
        xs.[0] = "c";
        if n > 0 then f (if n == 1 then $passed; else next;) ys (n - 1);;
      ;
      fn test(xs: Array String, ys: Array String): Unit =
        let old = ys.[0];
        f xs ys 3;
        println old;
      ;
    """
    for
      _ <- semNotFailed(example("xs"))
      _ <- rejected(example("ys"), OwnershipError.InvalidatedElement)
    yield ()

  for (name, declaration) <- List(
      "struct" -> "struct D { xs: Array String }",
      "struct inside a struct" -> "struct N { xs: Array String }; struct D { inner: N }"
    )
  do
    test(s"a native call can replace the elements of an array in a $name"):
      val field = if name == "struct" then "d.xs" else "d.inner.xs"
      def example(last: String): String = s"""
        $declaration;
        fn touch(d: D): Unit = @metal:ffi;;
        fn use(d: D): Unit =
          let x = $field.[0];
          println x;
          touch d;
          println $last;
        ;
      """
      for
        _ <- rejected(example("x"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example(s"$field.[0]"))
      yield ()

  test("one use of an expired element reports one error along its access chain"):
    val source = """
      struct Node { words: Array String, children: Array Node };
      fn f(node: Node, ~other: Node): Unit =
        let c = node.children.[0];
        node.children.[0] = other;
        println c.words.[0];
        println c.words.[1];
      ;
    """
    val uses   = List("c.words.[0]", "c.words.[1]").map(source.indexOf)
    reportsAt(source, OwnershipError.InvalidatedElement, uses)

  for (callee, call) <- List(
      "a closure" -> "let poke = { BODY }; poke ();",
      "a local function" -> "fn poke(): Unit = BODY; poke ();",
      "a callback" -> "let n = run { BODY };"
    )
  do
    test(s"$callee without parameters binds each capture to its own array"):
      def example(borrowed: String): String =
        val body = """zs.[0] = "z"; xs.[0] = "x"; println ys.[1];"""
        s"""
          fn run(f: Unit -> Unit): Int = f (); 0;;
          fn test(xs: Array String, ys: Array String, zs: Array String): Unit =
            let old = $borrowed.[0];
            ${call.replace("BODY", body)}
            println old;
          ;
        """
      for
        _ <- rejected(example("xs"), OwnershipError.InvalidatedElement)
        _ <- rejected(example("zs"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("ys"))
      yield ()

  for count <- List(3, 4) do
    test(s"a recursive callback that rotates $count arrays writes to each of them"):
      val arrays = List("xs", "ys", "zs", "ws").take(count)
      val inputs = arrays.map(_ + ": Array String").mkString(", ")
      def example(next: List[String]): String =
        val callback = List.fill(count)("Array String").mkString(" -> ")
        s"""
          fn walk($inputs, k: $callback -> Unit, n: Int): Unit =
            if n > 0 then
              walk ${arrays.mkString(" ")}
                { ${inputs.replace("s: ", "2: ")} -> x2.[0] = "new"; k ${next.mkString(" ")}; }
                (n - 1);
              println "back";
            else k ${arrays.mkString(" ")};
            ;
          ;
          fn test($inputs): Unit =
            let old = ${arrays.last}.[0];
            walk ${arrays.mkString(" ")} { ${inputs.replace("s: ", "2: ")} -> (); } $count;
            println old;
          ;
        """
      val names = arrays.map(_.replace("s", "2"))
      for
        _ <- rejected(example(names.tail :+ names.head), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example(names))
      yield ()

  for (name, call, write) <- List(
      ("another node", "put node second", None),
      ("the same node", "put node first", Some(OwnershipError.InvalidatedElement)),
      ("a node the callee borrows beside", "keep node first second", None)
    )
  do
    test(s"a call without recursion keeps exact positions when it writes to $name"):
      val source = s"""
        struct Node { children: Array Node, words: Array String };
        fn put(root: Node, node: Node): Unit = node.words.[0] = "new";;
        fn keep(root: Node, parent: Node, child: Node): Unit =
          let old = parent.words.[0];
          child.words.[0] = "new";
          println old;
        ;
        fn test(node: Node): Unit =
          let first = node.children.[0];
          let old = first.words.[0];
          let second = first.children.[0];
          $call;
          println old;
        ;
      """
      write.fold(semNotFailed(source).void)(rejected(source, _).void)

  test("a recursive closure is checked again when its captures become the same array"):
    def example(next: String): String = s"""
      fn step(xs: Array String, ys: Array String, n: Int): Unit =
        let run = { k: Int ->
          if k > 0 then step $next (k - 1);
          else
            let kept = xs.[0];
            ys.[0] = "new";
            println kept;
          ;
        };
        run n;
      ;
      fn test(xs: Array String, ys: Array String): Unit = step xs ys 1;;
    """
    for
      _ <- rejected(example("ys ys"), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("ys xs"))
    yield ()

  test("a raw pointer to a struct does not move the struct"):
    def example(slot: String): String = s"""
      struct Point { x: Int };
      fn ptr_of(p: Point): RawPtr = @metal:ffi;;
      fn same(p: RawPtr): RawPtr = @metal:ffi;;
      fn test(): Int = let p = Point 1; let xs = [$slot]; p.x + length xs;;
    """
    for
      _ <- semNotFailed(example("ptr_of p"))
      _ <- semNotFailed(example("same (ptr_of p)"))
      _ <- rejected(example("p"), OwnershipError.MovedIntoArray)
    yield ()

  for (element, read) <- List("String" -> "s", "Named" -> "s.name", "Array String" -> "s.[0]") do
    test(s"a native function can return an $element from an array that it receives"):
      def example(last: String): String = s"""
        struct Named { name: String };
        fn first(xs: Array ($element)): $element = @metal:ffi;;
        fn fresh(): $element = @metal:ffi[mem=alloc];;
        fn test(xs: Array ($element)): Unit =
          let s = first xs;
          println $read;
          xs.[0] = fresh ();
          $last;
        ;
      """
      for
        _ <- rejected(example(s"println $read"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("println (int_to_str (length xs))"))
      yield ()

  test("an array that a native function returns can be written through any of its names"):
    semNotFailed("""
      fn same(xs: Array String): Array String = @metal:ffi;;
      fn pixels(): Array Int = @metal:ffi;;
      fn window(): RawPtr = @metal:ffi;;
      fn show(w: RawPtr): Unit = @metal:ffi;;
      fn test(xs: Array String): Unit =
        let ys = same xs;
        ys.[0] = "a";
        ys.[1] = "b";
        println xs.[0];
        let w = window ();
        let p = pixels ();
        p.[0] = 1;
        show w;
      ;
    """)

  test("a native struct result that holds only an array shares the array and borrows no element"):
    def example(read: String): String = s"""
      struct Holder { items: Array String };
      fn hold(xs: Array String): Holder = @metal:ffi;;
      let xs = ["a"];
      let held = hold xs;
      pub fn main(): Unit =
        let old = xs.[0];
        held.items.[0] = "new";
        println $read;
      ;
    """
    for
      _ <- semNotFailed(example("xs.[0]"))
      _ <- rejected(example("old"), OwnershipError.InvalidatedElement)
    yield ()

  for (name, declarations) <- List(
      "an argument" -> "let xs = [\"a\"]; let ys = same xs; let zs = same ys;",
      "a struct field" -> "let b = Box [\"a\"]; let xs = b.items; let zs = same b.items;",
      "native storage" -> "let xs = stored (); let zs = stored ();"
    )
  do
    test(s"module values share the storage that a native initializer returns from $name"):
      def example(read: String): String = s"""
        struct Box { items: Array String };
        fn same(xs: Array String): Array String = @metal:ffi;;
        fn stored(): Array String = @metal:ffi;;
        $declarations
        let other = ["o"];
        pub fn main(): Unit =
          let old = $read.[0];
          zs.[0] = "new";
          println old;
        ;
      """
      for
        _ <- rejected(example("xs"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("other"))
      yield ()

  test("a native function can pass its storage and its arguments to a callback"):
    def example(call: String): String = s"""
      fn stored(): Array String = @metal:ffi;;
      fn each(f: Array String -> Unit): Unit = @metal:ffi;;
      fn visit(xs: Array String, f: String -> Unit): Unit = @metal:ffi;;
      fn test(xs: Array String, ys: Array String): Unit =
        let native = stored ();
        let old = native.[0];
        $call;
        println old;
      ;
    """
    for
      _ <- rejected(
        example("each { zs: Array String -> zs.[0] = \"new\"; }"),
        OwnershipError.InvalidatedElement
      )
      _ <- semNotFailed(example("each { zs: Array String -> println zs.[0]; }"))
      _ <- rejected(
        example("visit xs { s: String -> xs.[0] = \"new\"; println s; }"),
        OwnershipError.InvalidatedElement
      )
      _ <- semNotFailed(example("visit xs { s: String -> ys.[0] = \"new\"; println s; }"))
    yield ()

  test("a closure chain keeps the arrays of every recursive call apart"):
    semNotFailed("""
      fn go(k: Unit -> Unit, n: Int): Unit =
        let own = [int_to_str n];
        let s = own.[0];
        if n > 0 then
          go { println own.[0]; k (); } (n - 1);
          println s;
        else
          k ();
        ;
      ;
      pub fn main(): Unit = go { println "end"; } 3;;
    """)

  test("storing a captured struct without cleanup has one error"):
    val source = """
      struct Cell { n: Int };
      pub fn main(): Unit =
        let c = Cell 1;
        let f = { length [c] };
        println (int_to_str (f ()));
        println (int_to_str c.n);
      ;
    """
    semVisibleState(source).map: result =>
      assertEquals(ranges(result.errors, OwnershipError.BorrowedSink).size, 1)
      assertEquals(result.errors.size, 1, result.errors.toString)

  test("a module value cannot borrow a native element that a function replaces"):
    def example(write: String): String = s"""
      fn stored_name(): String = @metal:ffi;;
      fn stored(): Array String = @metal:ffi;;
      let name = stored_name ();
      let names = stored ();
      let own = ["o"];
      fn show(): Unit = println name;;
      fn update(): Unit = $write;;
      pub fn main(): Unit = update (); show ();;
    """
    for
      _ <- rejected(example("names.[0] = \"new\""), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("own.[0] = \"new\""))
    yield ()

  for other <- List("poke", "get_poke ()", "pokes.[0]", "holder.run") do
    test(s"a conditional can call $other beside a known closure"):
      def example(read: String): String = s"""
        struct Holder { run: Unit -> Unit };
        let xs = ["x"];
        let ys = ["y"];
        fn poke(): Unit = xs.[0] = "new";;
        fn get_poke(): Unit -> Unit = poke;;
        let pokes = [poke];
        let holder = Holder poke;
        fn test(b: Bool): Unit =
          let f = if b then { println "x"; }; else $other;;
          let old = $read.[0];
          f ();
          println old;
        ;
      """
      for
        _ <- rejected(example("xs"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("ys"))
      yield ()

  for (name, call) <- List(
      "a function by name" -> "fire poke",
      "a function from a struct field" -> "fire holder.run",
      "a function from an array slot" -> "fire pokes.[0]",
      "a function in a struct" -> "fire_holder (Holder poke)",
      "a closure in a struct" -> "fire_holder (Holder ~{ poke (); })",
      "a function in a nested struct" -> "fire_outer (Outer (Holder poke) 1)",
      "a function in a native struct" -> "fire_native (Native poke)",
      "a function in an array" -> "fire_all [poke]"
    )
  do
    test(s"a native function can call $name"):
      def example(read: String): String = s"""
        struct Holder { run: Unit -> Unit };
        struct Outer { holder: Holder, n: Int };
        type Native = @metal:repr { run: Unit -> Unit };
        fn fire(f: Unit -> Unit): Unit = @metal:ffi;;
        fn fire_outer(o: Outer): Unit = @metal:ffi;;
        fn fire_native(n: Native): Unit = @metal:ffi;;
        fn fire_holder(h: Holder): Unit = @metal:ffi;;
        fn fire_all(fs: Array (Unit -> Unit)): Unit = @metal:ffi;;
        let xs = ["x"];
        let ys = ["y"];
        fn poke(): Unit = xs.[0] = "new";;
        let holder = Holder poke;
        let pokes = [poke];
        pub fn main(): Unit =
          let old = $read.[0];
          $call;
          println old;
        ;
      """
      for
        _ <- rejected(example("xs"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("ys"))
      yield ()

  for (name, call) <- List(
      "a closure in an array" -> "fire_all [~{ poke (); }]",
      "a closure in a struct" -> "fire_holder (Holder ~{ poke (); })"
    )
  do
    test(s"a native function can call a local function that $name captured"):
      def example(read: String): String = s"""
        struct Holder { run: Unit -> Unit };
        fn fire_holder(~h: Holder): Unit = @metal:ffi;;
        fn fire_all(fs: Array (Unit -> Unit)): Unit = @metal:ffi;;
        let xs = ["x"];
        let ys = ["y"];
        pub fn main(): Unit =
          fn poke(): Unit = xs.[0] = "new";;
          let old = $read.[0];
          $call;
          println old;
        ;
      """
      for
        _ <- rejected(example("xs"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("ys"))
      yield ()

  test("a recursive callback can write to any depth of its argument"):
    def example(step: String): String = s"""
      struct Node { words: Array String, children: Array Node };
      fn walk(node: Node, k: Node -> Unit, n: Int): Unit =
        if n > 0 then
          walk node { m: Node -> $step k m.children.[0]; } (n - 1);
          println "back";
        else k node;
        ;
      ;
      fn test(node: Node): Unit =
        let old = node.children.[0].children.[0].children.[0].words.[0];
        walk node { m: Node -> (); } 9;
        println old;
      ;
    """
    val wrong = example("m.words.[0] = \"new\";")
    // The write counts for everything below the argument, so the argument itself has an error too.
    val uses = List(wrong.indexOf("m.children"), wrong.lastIndexOf("old"))
    for
      _ <- reportsAt(wrong, OwnershipError.InvalidatedElement, uses)
      _ <- semNotFailed(example("println m.words.[0];"))
    yield ()

  for (branch, choice) <- List(
      "else" -> "if n > 8 then stop; else k;",
      "then" -> "if n < 9 then k; else stop;"
    )
  do
    test(s"a conditional keeps a nested callback in its $branch branch"):
      def example(step: String): String = s"""
        struct Node { words: Array String, children: Array Node };
        fn stop(node: Node): Unit = println "stop";;
        fn walk(node: Node, k: Node -> Unit, n: Int): Unit =
          if n > 0 then
            walk node
              { m: Node ->
                $step
                let j = $choice;
                j m.children.[0];
              }
              (n - 1);
            println "back";
          else k node;
          ;
        ;
        fn test(node: Node): Unit =
          let old = node.children.[0].children.[0].children.[0].words.[0];
          walk node { m: Node -> (); } 4;
          println old;
        ;
      """
      val wrong = example("m.words.[0] = \"new\";")
      val uses  = List(wrong.indexOf("m.children"), wrong.lastIndexOf("old"))
      for
        _ <- reportsAt(wrong, OwnershipError.InvalidatedElement, uses)
        _ <- semNotFailed(example("println m.words.[0];"))
      yield ()

  for (branch, choice) <- List(
      "else" -> "if b then { i: Int -> int_to_str i; }; else OTHER;",
      "then" -> "if b then OTHER; else { i: Int -> int_to_str i; };"
    )
  do
    test(s"an initializer stays unknown with a public parameter in its $branch branch"):
      def example(other: String): String = s"""
        pub fn test(k: Int -> String, b: Bool): Array String =
          let g = ${choice.replace("OTHER", other)};
          array_init 2 g;
        ;
      """
      for
        _ <- rejected(example("k"), OwnershipError.InvalidArrayInitializer)
        _ <- semNotFailed(example("int_to_str"))
      yield ()

  test("an initializer of functions stays unknown with a public parameter in one branch"):
    def example(other: String): String = s"""
      fn hello(): Unit = println "hello";;
      pub fn test(k: Int -> (Unit -> Unit), b: Bool): Array (Unit -> Unit) =
        let g = if b then { i: Int -> hello; }; else $other;;
        array_init 2 g;
      ;
    """
    for
      _ <- rejected(example("k"), OwnershipError.InvalidArrayInitializer)
      _ <- semNotFailed(example("{ i: Int -> hello; }"))
    yield ()

  for (name, step, initializer) <- List(
      ("through a new closure", "k i", "{ i: Int -> k i; }"),
      ("directly", "k (i + 1)", "k")
    )
  do
    test(s"an initializer that a recursion wraps supplies functions $name"):
      def example(supplied: String): String = s"""
        fn hello(): Unit = println "hello";;
        fn make(k: Int -> (Unit -> Unit), n: Int): Array (Unit -> Unit) =
          if n > 0 then make { i: Int -> $step; } (n - 1);
          else array_init 2 $initializer;
          ;
        ;
        pub fn main(): Unit =
          let fs = make { i: Int -> $supplied } 2;
          println (int_to_str (length fs));
        ;
      """
      for
        _ <- semNotFailed(example("hello;"))
        _ <- rejected(
          example("let t = int_to_str i; ~{ println t; };"),
          OwnershipError.InvalidArrayInitializer
        )
      yield ()

  test("a call that can reach a public parameter can replace any slot it receives"):
    def example(other: String): String = s"""
      pub fn test(k: Array String -> Unit, b: Bool, xs: Array String): Unit =
        let f = if b then $other; else { a: Array String -> println "known"; };;
        let old = xs.[0];
        f xs;
        println old;
      ;
    """
    for
      _ <- rejected(example("k"), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("""{ a: Array String -> println "other"; }"""))
    yield ()

  for (source, choice) <- List(
      "a function in its else branch" -> """
        let f = if b then { println "known"; }; else HOLDERS.[0].run;;""",
      "a function in its then branch" -> """
        let f = if b then HOLDERS.[0].run; else { println "known"; };;""",
      "the struct that holds the function" -> """
        let h = if b then hs.[0]; else HOLDERS.[0];;
        let f = h.run;"""
    )
  do
    test(s"a called function stays unknown when a cloned array supplies $source"):
      def example(holders: String): String = s"""
        struct Holder { run: Unit -> Unit };
        let xs = ["x"];
        fn quiet(): Unit = println "known";;
        fn poke(): Unit = xs.[0] = "new";;
        instance Clone Holder =
          op ^(h) = Holder poke;;
        ;
        fn test(b: Bool): Unit =
          let hs = [Holder quiet];
          let gs = ^hs;
          ${choice.replace("HOLDERS", holders)}
          f ();
        ;
      """
      for
        _ <- rejected(example("gs"), OwnershipError.ParameterOwnershipMismatch)
        _ <- semNotFailed(example("hs"))
      yield ()

  for (result, read) <- List("String" -> "r", "View" -> "r.s") do
    test(s"a $result that a native function value returns can lead into its argument"):
      def example(last: String): String = s"""
        struct View { s: String };
        fn handler(): String -> $result = @metal:ffi;;
        fn test(xs: Array String): Unit =
          let f = handler ();
          let r = f xs.[0];
          xs.[0] = "new";
          println $last;
        ;
      """
      for
        _ <- rejected(example(read), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("xs.[0]"))
      yield ()

  test("a string that a native function value returns cannot outlive the array"):
    rejected(
      """
        fn handler(): String -> String = @metal:ffi;;
        fn leak(): String = let xs = ["a"]; let f = handler (); f xs.[0];;
      """,
      OwnershipError.ElementEscape
    )

  test("a function parameter returns a new string"):
    semNotFailed("""
      fn update(f: String -> String, xs: Array String): String =
        let r = f xs.[0];
        xs.[0] = "new";
        r;
      ;
    """)

  test("a function read from a native array has no known contract"):
    rejected(
      """
        fn handlers(): Array (String -> Int) = @metal:ffi;;
        fn test(s: String): Int = let f = (handlers ()).[0]; f s;;
      """,
      OwnershipError.ParameterOwnershipMismatch
    )

  test("native calls alone can produce and end the borrow of an element"):
    def example(call: String): String = s"""
      fn first(fs: Array (Int -> Int)): Int -> Int = @metal:ffi;;
      fn touch(fs: Array (Int -> Int)): Unit = @metal:ffi;;
      fn use(f: Int -> Int): Unit = @metal:ffi;;
      fn test(fs: Array (Int -> Int), gs: Array (Int -> Int)): Unit =
        let f = first fs;
        $call;
        use f;
      ;
    """
    for
      _ <- rejected(example("touch fs"), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("touch gs"))
    yield ()

  for (name, recurse) <- List(
      "directly" -> "loop (n - 1);",
      "through an alias" -> "let again = loop; again (n - 1);",
      "through a closure" -> "let again = { loop (n - 1); }; again ();"
    )
  do
    test(s"a recursive function that calls itself $name uses its captured element again"):
      def example(element: String): String = s"""
        pub fn main(): Unit =
          let xs = [int_to_str 11];
          let old = $element;
          fn loop(n: Int): Unit =
            println old;
            xs.[0] = int_to_str n;
            if n > 0 then $recurse;
          ;
          loop 1;
        ;
      """
      for
        _ <- rejected(example("xs.[0]"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("^(xs.[0])"))
      yield ()

  test("a recursive function can read a new element before each write"):
    semNotFailed("""
      pub fn main(): Unit =
        let xs = [int_to_str 11];
        fn loop(n: Int): Unit =
          println xs.[0];
          xs.[0] = int_to_str n;
          if n > 0 then loop (n - 1);;
        ;
        loop 1;
      ;
    """)

  test("a module value cannot be an element of a native array that a function replaces"):
    def example(write: String): String = s"""
      fn stored(): Array String = @metal:ffi;;
      let name = (stored ()).[0];
      let own = ["o"];
      pub fn main(): Unit =
        let names = stored ();
        $write;
        println name;
      ;
    """
    for
      _ <- rejected(example("names.[0] = \"new\""), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("own.[0] = \"new\""))
    yield ()

  test("a recursion keeps the writes of callbacks that capture each other"):
    def example(read: String): String = s"""
      let xs = ["x"];
      let ys = ["y"];
      fn go(a: Unit -> Unit, b: Unit -> Unit, c: Unit -> Unit, n: Int): Unit =
        if n > 0 then go { a (); b (); c (); } { b (); c (); } { c (); a (); } (n - 1);
        else a ();
        ;
      ;
      pub fn main(): Unit =
        let old = $read.[0];
        go { println "a"; } { xs.[0] = "new"; } { println "c"; } 1;
        println old;
      ;
    """
    for
      _ <- rejected(example("xs"), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("ys"))
    yield ()

  test("a helper that calls a closure nested by recursion keeps the closure's writes"):
    def example(use: String): String = s"""
      fn run(f: Array String -> Unit): Unit = f ["fresh"];;
      fn walk(p: Array String, a: Array String, k: Array String -> Unit, n: Int): Unit =
        if n > 0 then
          walk p a {
            m: Array String ->
              let old = m.[0];
              run k;
              println $use;
              p.[0] = "new";
          } (n - 1);
          println "back";
        else k a;
        ;
      ;
      fn test(xs: Array String): Unit = walk xs xs { m: Array String -> println "base"; } 2;;
    """
    for
      _ <- rejected(example("old"), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("m.[0]"))
    yield ()

  test("a second recursion keeps the writes of a closure nested by the first"):
    def example(read: String): String = s"""
      let xs = ["x"];
      let ys = ["y"];
      fn spin(
        j: (((Array String -> Unit) -> Unit) -> Unit) -> Unit,
        k: (Array String -> Unit) -> Unit,
        n: Int
      ): Unit =
        if n > 0 then
          spin
            {
              h: ((Array String -> Unit) -> Unit) -> Unit ->
                h k;
                j { g: (Array String -> Unit) -> Unit -> g { a: Array String -> println "a"; }; };
            }
            k
            (n - 1);
          println "back";
        else j { g: (Array String -> Unit) -> Unit -> (); };
        ;
      ;
      fn walk(k: (Array String -> Unit) -> Unit, n: Int): Unit =
        if n > 0 then
          walk {
            g: Array String -> Unit ->
              g xs;
              k { a: Array String -> a.[0] = "new"; };
          } (n - 1);
          println "back";
        else spin { h: ((Array String -> Unit) -> Unit) -> Unit -> (); } k 2;
        ;
      ;
      pub fn main(): Unit =
        let old = $read.[0];
        walk { g: Array String -> Unit -> (); } 2;
        println old;
      ;
    """
    for
      _ <- rejected(example("xs"), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("ys"))
    yield ()

  test("a helper can call one of two callbacks that capture each other"):
    def example(effect: String): String = s"""
      let xs = ["x"];
      fn twice(f: Int -> Int, n: Int): Int = f (f n);;
      fn mix(f: Int -> Int, g: Int -> Int, n: Int): Int =
        if n > 0 then 1 + (mix { i: Int -> g (i + 1); } { i: Int -> f (i * 2); } (n - 1));
        else twice f 1;
        ;
      ;
      pub fn main(): Unit =
        let old = xs.[0];
        println (int_to_str (mix { i: Int -> i + 1; } { i: Int -> $effect i + 2; } 3));
        println old;
      ;
    """
    for
      _ <- rejected(example("""xs.[0] = "new";"""), OwnershipError.InvalidatedElement)
      _ <- semNotFailed(example("println xs.[0];"))
    yield ()

  test("a closure that captures an element is not itself read from an array"):
    def example(other: String): String = s"""
      fn hello(): Unit = println "hello";;
      fn bye(): Unit = println "bye";;
      fn pick(n: Int): Unit -> Unit =
        if n > 9 then pick (n - 1); elif n > 4 then hello; else bye;;
      ;
      fn each(xs: Array String, fs: Array (Unit -> Unit), quiet: Bool): Unit =
        let first = xs.[0];
        let step = if quiet then $other; else { println first; };;
        step ();
      ;
    """
    for
      _ <- semNotFailed(example("pick 3"))
      _ <- rejected(example("fs.[0]"), OwnershipError.ParameterOwnershipMismatch)
    yield ()

  for (name, holder, call) <- List(
      ("directly", "type Holder = @metal:repr", "hs.[0].run ();"),
      ("through an alias", "type Holder = @metal:repr", "let h = hs.[0]; h.run ();"),
      ("through a native function", "struct Holder", "let h = pick hs; h.run ();"),
      ("by a native function's caller", "struct Holder", "let h = same hs.[0]; h.run ();")
    )
  do
    test(s"a function cannot be called from a struct that is read from an array $name"):
      def example(call: String): String = s"""
        $holder { run: Unit -> Unit };
        let xs = ["x"];
        fn poke(): Unit = xs.[0] = "new";;
        fn pick(hs: Array Holder): Holder = @metal:ffi;;
        fn same(h: Holder): Holder = @metal:ffi;;
        pub fn main(): Unit =
          let hs = [Holder poke];
          $call
          println xs.[0];
        ;
      """
      for
        _ <- rejected(example(call), OwnershipError.ParameterOwnershipMismatch)
        _ <- semNotFailed(example("let h = Holder poke; h.run ();"))
      yield ()

  for (name, call) <- List(
      "directly" -> "h.run ();",
      "through an alias" -> "let run = h.run; run ();",
      "in a helper" -> "go h;"
    )
  do
    test(s"a function in a native struct field writes to a module array when called $name"):
      def example(use: String): String = s"""
        type Native = @metal:repr { run: Unit -> Unit };
        let xs = ["x"];
        fn poke(): Unit = xs.[0] = "new";;
        fn go(h: Native): Unit = h.run ();;
        pub fn main(): Unit =
          let h = Native poke;
          let old = xs.[0];
          $call
          println $use;
        ;
      """
      for
        _ <- rejected(example("old"), OwnershipError.InvalidatedElement)
        _ <- semNotFailed(example("xs.[0]"))
      yield ()

  for (name, declared, use) <- List(
      ("a module function", "fn reset(): Unit = xs.[0] = \"r\";;", "reset ();"),
      ("a local function", "", "fn reset(): Unit = xs.[0] = \"r\";; reset ();"),
      ("a local closure", "", "let reset = { xs.[0] = \"r\"; }; reset ();")
    )
  do
    test(s"a native call does not run $name that the module only calls"):
      def example(held: String): String = s"""
        struct Handler { run: Unit -> Unit };
        fn fire(h: Handler): Unit = @metal:ffi;;
        let xs = ["x"];
        fn hello(): Unit = println "hello";;
        fn poke(): Unit = xs.[0] = "new";;
        $declared
        pub fn main(): Unit =
          let old = xs.[0];
          fire (Handler $held);
          println old;
          poke ();
          $use
        ;
      """
      for
        _ <- semNotFailed(example("hello"))
        _ <- rejected(example("poke"), OwnershipError.InvalidatedElement)
      yield ()

  test("a native call does not run the scope of a generated binding"):
    def example(held: String): String = s"""
      struct Handler { run: String -> Unit };
      fn fire(h: Handler): Unit = @metal:ffi;;
      let xs = ["x"];
      fn hello(s: String): Unit = println "hello";;
      fn poke(s: String): Unit = xs.[0] = ^s;;
      fn other(n: Int): Unit = poke (int_to_str n);;
      pub fn main(): Unit =
        let old = xs.[0];
        fire (Handler $held);
        println old;
        other 3;
      ;
    """
    for
      _ <- semNotFailed(example("hello"))
      _ <- rejected(example("poke"), OwnershipError.InvalidatedElement)
    yield ()

  test("a native call does not run a closure that the module only calls and releases"):
    def example(held: String, use: String = ""): String = s"""
      struct Handler { run: Unit -> Unit };
      fn fire(h: Handler): Unit = @metal:ffi;;
      fn note(k: Unit -> Unit): Unit = @metal:ffi;;
      let xs = ["x"];
      fn hello(): Unit = println "hello";;
      fn poke(): Unit = xs.[0] = "poke";;
      pub fn main(): Unit =
        let name = int_to_str 1;
        let reset = ~{ println name; xs.[0] = "reset"; };
        $use
        let old = xs.[0];
        fire (Handler $held);
        println old;
        reset ();
      ;
    """
    for
      _ <- semNotFailed(example("hello"))
      _ <- rejected(example("hello", "note reset;"), OwnershipError.InvalidatedElement)
      _ <- rejected(example("poke"), OwnershipError.InvalidatedElement)
    yield ()

  test("a native call runs the functions that its functions pass to other native calls"):
    def example(last: String): String = s"""
      struct Handler { run: Unit -> Unit };
      struct Later { run: Int -> Unit };
      fn fire(h: Handler): Unit = @metal:ffi;;
      fn after(h: Later): Unit = @metal:ffi;;
      let xs = ["x"];
      fn quiet(n: Int): Unit = println "quiet";;
      fn poke(n: Int): Unit = xs.[0] = int_to_str n;;
      fn start(): Unit = after (Later $last);;
      pub fn main(): Unit =
        let old = xs.[0];
        fire (Handler start);
        println old;
      ;
    """
    for
      _ <- semNotFailed(example("quiet"))
      _ <- rejected(example("poke"), OwnershipError.InvalidatedElement)
    yield ()

  for (place, count) <- List("in one function" -> 6, "by each other" -> 7) do
    test(s"$count functions registered with native code $place are analyzed in time"):
      def register(i: Int): String = s"add_button (Button (^(names.[$i])) h$i);"
      val indices = (0 until count).toList
      val nested = place == "by each other"
      val functions = indices.map { i =>
        val next = if nested then register((i + 1) % count) else ""
        s"fn h$i(): Unit = println names.[$i]; $next;"
      }
      val first = if nested then List(0) else indices
      analyzedInTime(s"""
        struct Button { label: String, on_click: Unit -> Unit };
        fn add_button(b: Button): Unit = @metal:ffi;;
        fn run_window(): Unit = @metal:ffi;;
        let names = [${indices.map(i => s"\"h$i\"").mkString(", ")}];
        ${functions.mkString("\n")}
        pub fn main(): Unit =
          println "starting";
          ${first.map(register).mkString("\n")}
          run_window ();
        ;
      """).void

  for (name, recursion) <- List(
      "twice" -> "loop (n - 1) { run { run { loop 0 k; }; }; };",
      "from a write to the array it receives" ->
        "loop (n - 1) { run { run { ys.[0] = \"in\"; loop 0 k; }; }; };"
    )
  do
    test(s"a closure that a helper runs $name can re-enter the recursion"):
      def example(old: String): String = s"""
        fn run(f: Unit -> Unit): Unit = f ();;
        fn loop(n: Int, k: Unit -> Unit): Unit =
          let ys = [int_to_str n];
          if n > 0 then
            $recursion
            println ys.[0];
          else k ();
          ;
        ;
        pub fn main(): Unit =
          let xs = [int_to_str 11];
          let old = $old;
          loop 2 { xs.[0] = "new"; };
          println old;
        ;
      """
      for
        _ <- analyzedInTime(example("^(xs.[0])"))
        _ <- rejected(example("xs.[0]"), OwnershipError.InvalidatedElement)
      yield ()

  test("a closure that a helper runs can re-enter a local recursion"):
    def example(old: String): String = s"""
      fn run(f: Unit -> Unit): Unit = f ();;
      pub fn main(): Unit =
        let xs = [int_to_str 11];
        let old = $old;
        fn loop(n: Int, k: Unit -> Unit): Unit =
          if n > 0 then
            loop (n - 1) { run { loop 0 k; }; };
            println "back";
          else k ();
          ;
        ;
        loop 2 { xs.[0] = "new"; };
        println old;
      ;
    """
    for
      _ <- analyzedInTime(example("^(xs.[0])"))
      _ <- rejected(example("xs.[0]"), OwnershipError.InvalidatedElement)
    yield ()

  test("a closure that calls a callback inside another closure is analyzed in time"):
    analyzedInTime("""
      fn loop(n: Int, k: Unit -> Unit): Unit =
        if n > 0 then
          loop (n - 1) { loop 0 { k (); }; };
          println "back";
        else k ();
        ;
      ;
      pub fn main(): Unit =
        let xs = [int_to_str 11];
        loop 2 { println "leaf"; };
        println xs.[0];
      ;
    """).void

  /** A function that writes to its first array, and forty more. Each of these calls the one before
    * it four times, with every pair of its two arrays.
    */
  private val branchingCalls =
    val first = """fn f0(a: Array String, b: Array String): Unit = a.[0] = "new";;"""
    val rest = (1 to 40).map { level =>
      val callee = s"f${level - 1}"
      val calls  = List("a b", "b a", "a a", "b b").map(args => s"$callee $args").mkString("; ")
      s"fn f$level(a: Array String, b: Array String): Unit = $calls;;"
    }
    (first +: rest).mkString("\n")

  test("a chain of functions that each make four calls is analyzed in time"):
    analyzedInTime(s"""
      $branchingCalls
      fn run(xs: Array String, ys: Array String): Unit =
        f40 xs ys;
        println xs.[0];
      ;
    """)

  test("a write at the end of a long chain of calls ends a borrow"):
    val source = s"""
      $branchingCalls
      fn run(xs: Array String, ys: Array String): Unit =
        let old = ys.[0];
        f40 xs ys;
        println old;
      ;
    """
    reportsAt(source, OwnershipError.InvalidatedElement, List(source.lastIndexOf("old")))

  test("a chain of ten conditionals over one nested callback is analyzed in time"):
    val chain = (1 to 10)
      .map(n => s"let k$n = if x > 0 then k${n - 1}; else k${n - 1};;")
      .mkString("\n")
    val program = s"""
      fn loop(xs: Array String, n: Int, k0: Int -> Unit): Unit =
        if n > 0 then
          let next = { x: Int ->
            xs.[0] = int_to_str x;
            $chain
            k10 x;
          };
          loop xs (n - 1) next;
          println "back";
        else k0 0;
        ;
      ;
      pub fn main(): Unit =
        let xs = ["a"];
        loop xs 3 { x: Int -> println (int_to_str x); };
        println xs.[0];
      ;
    """
    analyzedInTime(program).void
