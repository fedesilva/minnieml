package mml.mmlclib.semantic

import cats.syntax.all.*
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.util.error.print.diagnosticMessage

/** Calls whose verdict depends on the arguments. Each group of declarations is checked with several
  * bodies of `main`.
  */
class ArrayBorrowCallTests extends BaseEffFunSuite:

  import OwnershipError.*

  /** One body of `main`, with every error expected for the program. */
  private case class Use(name: String, main: String, expected: List[OwnershipError])

  private def valid(name: String, main: String): Use = Use(name, main, Nil)

  /** Expects an ended borrow unless other errors are given. */
  private def refused(name: String, main: String, expected: OwnershipError*): Use =
    Use(name, main, if expected.isEmpty then List(InvalidatedElement) else expected.toList)

  private def problem(error: SemanticError): Option[OwnershipError] = error match
    case OwnershipProblem(_, problem) => problem.some
    case _ => none

  private def check(declarations: String)(uses: Use*): Unit =
    for use <- uses do
      test(use.name) {
        semState(s"$declarations\npub fn main(): Unit = ${use.main} println \"end\";;").map {
          state =>
            assertEquals(
              state.errors.toList.map(problem),
              use.expected.map(_.some),
              state.errors.toString
            )
        }
      }

  check("""
    fn copy_first(src: Array String, dst: Array String): Unit =
      let s = src.[0];
      dst.[0] = "new";
      println s;
    ;
    fn outer(p: Array String, q: Array String): Unit = copy_first p q;;
  """)(
    valid("two parameters are different arrays", """copy_first ["a"] ["b"]; outer ["a"] ["b"];"""),
    refused("one array for two parameters", """let xs = ["a"]; copy_first xs xs;"""),
    refused(
      "one array for two parameters of an outer function",
      """let xs = ["a"]; outer xs xs;"""
    ),
    valid("two parameters without a call", """println "x";""")
  )

  check("""
    let words = ["old"];
    fn f(a: Array String): Unit =
      let s = a.[0];
      words.[0] = "new";
      println s;
    ;
  """)(
    valid("a parameter differs from a module array", """f ["a"];"""),
    refused("a module array for a parameter", "f words;")
  )

  check("""
    fn g(s: String, a: Array String): Unit =
      a.[0] = "new";
      println s;
    ;
  """)(
    valid("a borrowed argument and another array", """let xs = ["a"]; g xs.[0] ["b"];"""),
    refused("a borrowed argument and its own array", """let xs = ["a"]; g xs.[0] xs;""")
  )

  check("""
    fn around(a: Array String, f: Unit -> Unit): Unit =
      let s = a.[0];
      f ();
      println s;
    ;
  """)(
    valid(
      "a closure that writes another array",
      """let xs = ["a"]; let ys = ["b"]; around xs { ys.[0] = "new"; };"""
    ),
    refused(
      "a closure that writes the borrowed array",
      """let xs = ["a"]; around xs { xs.[0] = "new"; };"""
    )
  )

  check("""
    fn around(f: Array String -> Unit, a: Array String): Unit =
      let s = a.[0];
      f a;
      println s;
    ;
    fn read(a: Array String): Unit = println a.[0];;
  """)(
    refused("a function that the module never supplies can write its argument", """println "x";"""),
    valid("a function that only reads its argument", """around read ["a"];""")
  )

  check("""
    fn give(f: (Unit -> Unit) -> Unit, a: Array String): Unit =
      let s = a.[0];
      f { a.[0] = "new"; };
      println s;
    ;
  """)(
    refused("a function that the module never supplies can call a closure", """println "x";""")
  )

  check("""
    let words = ["old"];
    fn write_words(): Unit = words.[0] = "new";;
    fn pick(i: Int): Unit -> Unit = write_words;;
    fn h(f: Int -> (Unit -> Unit), a: Array String): Unit =
      let s = a.[0];
      let g = f 1;
      g ();
      println s;
    ;
  """)(
    valid("a returned function that writes another array", """h pick ["b"];"""),
    refused("a returned function that writes the borrowed array", "h pick words;")
  )

  for (name, parameter, call, used) <- List(
      ("directly", "Array String", "f %s", "fn use(a: Array String): Unit = a.[0] = \"new\";;"),
      (
        "in a closure",
        "Unit -> Unit",
        "f { %s.[0] = \"new\"; }",
        "fn use(h: Unit -> Unit): Unit = h ();;"
      )
    )
  do
    def loop(target: String): String = s"""
      $used
      fn loop(f: ($parameter) -> Unit, a: Array String, b: Array String, k: Int): Unit =
        let s = a.[0];
        ${call.format(target)};
        println s;
        if k > 0 then loop f b a (k - 1); ;
      ;
    """
    check(loop("b"))(
      valid(
        s"a recursion that swaps two arrays, writing the other one $name",
        """loop use ["a"] ["b"] 3;"""
      )
    )
    check(loop("a"))(
      refused(
        s"a recursion that swaps two arrays, writing the borrowed one $name",
        """loop use ["a"] ["b"] 3;"""
      )
    )

  check("""
    fn run(h: Unit -> Unit): Unit = h ();;
    fn loop(f: (Unit -> Unit) -> Unit, a: Array String, k: Int): Unit =
      a.[0] = "new";
      if k > 0 then f { loop f a (k - 1); }; ;
    ;
  """)(
    valid(
      "a closure that calls the function that made it, with another array",
      """let xs = ["a"]; let x = xs.[0]; loop run ["b"] 3; println x;"""
    ),
    refused(
      "a closure that calls the function that made it, with the borrowed array",
      """let xs = ["a"]; let x = xs.[0]; loop run xs 3; println x;"""
    )
  )

  private val structs = "struct P { x: Int };"

  check(s"$structs fn pair(~a: P, ~b: P): Array P = [a, b];;")(
    valid("two structs fill two slots", "let p = P 1; let q = P 2; let r = pair p q;"),
    refused("one struct fills two slots", "let p = P 1; let r = pair p p;", MovedIntoArray)
  )

  check(s"""
    $structs
    fn keep(~a: P, ~b: P): Unit =
      let ps = [a];
      println (int_to_str b.x);
    ;
  """)(
    valid("a struct that did not move", "let p = P 1; let q = P 2; keep p q;"),
    refused(
      "a struct that moved through another parameter",
      "let p = P 1; keep p p;",
      MovedIntoArray
    )
  )

  check(s"""
    $structs
    fn make(i: Int): P = P i;;
    fn fill(f: Int -> P): Array P = array_init 2 f;;
  """)(
    valid("an initializer that makes new structs", "let r = fill make;"),
    refused(
      "an initializer that returns its capture",
      "let p = P 1; let r = fill { i: Int -> p; };",
      InvalidArrayInitializer
    )
  )

  check("""
    fn take(~s: String): Int = println s; 1;;
    fn inc(x: Int): Int = x + 1;;
    fn call(f: Int -> Int): Int = f 1;;
  """)(
    valid("a function read from a slot", "let xs = [inc]; let n = call xs.[0];"),
    refused(
      "a function read from a slot whose call uses up its environment",
      "let s = int_to_str 1; let xs = [~{ x: Int -> (take s) + x }]; let n = call xs.[0];",
      CallOnceRequiresConsuming,
      CallRequiresOwnership
    )
  )

  check("""
    fn both(a: Array String, b: Array String): Unit =
      a.[0] = "one";
      b.[0] = "two";
      println a.[0];
    ;
  """)(
    valid(
      "one array for two parameters, read again after the writes",
      """let xs = ["a"]; both xs xs;"""
    )
  )

  private val views = """
    fn view(s: String): String = @metal:ffi;;
    fn fresh(s: String): String = int_to_str 1;;
  """

  check(s"""
    $views
    fn first(f: String -> String, a: Array String): Unit =
      let s = f a.[0];
      a.[0] = "new";
      println s;
    ;
  """)(
    refused("a native result can be the element that it received", """first view ["a"];"""),
    valid("a new string is not an element", """first fresh ["a"];""")
  )

  check(s"""
    $views
    fn make(f: String -> String): Int =
      let t = (let ys = [int_to_str 1]; f ys.[0]);
      println t;
      1;
    ;
  """)(
    refused(
      "a native result cannot leave the block of its array",
      "let n = make view;",
      ElementEscape
    ),
    valid("a new string can leave the block", "let n = make fresh;")
  )

  check("""
    struct Cell { n: Int };
    fn eat(~c: Cell): Int = c.n;;
    fn see(c: Cell): Int = c.n;;
    fn apply(f: Cell -> Int, xs: Array Cell): Int = f xs.[0];;
  """)(
    refused(
      "a function that takes ownership of an element",
      "let n = apply eat [Cell 1];",
      ElementEscape
    ),
    valid("a function that borrows an element", "let n = apply see [Cell 1];")
  )

  check("""
    fn hello(): Unit = println "hello";;
    fn wrap(g: Unit -> Unit): Unit -> Unit = hello;;
    fn loop(w: (Unit -> Unit) -> (Unit -> Unit), g: Unit -> Unit, k: Int): Unit =
      if k > 0 then
        let n = w g;
        loop w n (k - 1);
      else g ();
      ;
    ;
  """)(
    valid("a recursion that applies a function to its own result", "loop wrap hello 3;")
  )

  check("""
    let words = ["old"];
    fn poke(): Unit = words.[0] = "new";;
    fn wrap(g: Unit -> Unit): Unit -> Unit = poke;;
    fn hello(): Unit = println "hello";;
    fn loop(w: (Unit -> Unit) -> (Unit -> Unit), g: Unit -> Unit, k: Int): Unit =
      if k > 0 then
        let n = w g;
        loop w n (k - 1);
      else g ();
      ;
    ;
  """)(
    refused(
      "a borrow across a recursion that obtains a writer as a result",
      "let s = words.[0]; loop wrap hello 3; println s;"
    )
  )

  for (borrowed, expected) <- List("a" -> Nil, "ys" -> List(InvalidatedElement)) do
    check(s"""
      fn put(a: Array String): Unit = a.[0] = "new";;
      fn loop(f: Array String -> Unit, a: Array String, k: Int): Unit =
        let ys = ["local"];
        let s = $borrowed.[0];
        f ys;
        println s;
        if k > 0 then loop f ys (k - 1); ;
      ;
    """)(
      Use(
        s"each round of a recursion has its own array, borrowing $borrowed",
        """loop put ["first"] 3;""",
        expected
      )
    )

  check("""
    fn loop(f: Unit -> Unit, k: Int): Unit =
      let ys = ["local"];
      let s = ys.[0];
      f ();
      println s;
      if k > 0 then loop { ys.[0] = "new"; } (k - 1); ;
    ;
  """)(
    valid("a closure that writes the array of the previous call", """loop { println "x"; } 2;""")
  )

  for (borrowed, written, passed, expected) <- List(
      ("prev", "prev", "ys", Nil),
      ("ys", "ys", "ys", Nil),
      ("ys", "ys", "prev", Nil),
      ("prev", "ys", "ys", List(InvalidatedElement))
    )
  do
    check(s"""
      fn run(h: Unit -> Unit): Unit = h ();;
      fn loop(
        f: (Unit -> Unit) -> Unit, g: Unit -> Unit, prev: Array String, k: Int
      ): Unit =
        let ys = [int_to_str k];
        let s = $borrowed.[0];
        f g;
        println s;
        if k > 0 then loop f { $written.[0] = "new"; g (); } $passed (k - 1); ;
      ;
    """)(
      Use(
        s"nested closures of a recursion: borrow $borrowed, write $written, pass $passed",
        """loop run { println "go"; } ["first"] 3;""",
        expected
      )
    )

  check("""
    struct T { kids: Array T, names: Array String, tags: Array String };
    fn walk(t: T, k: Int): Unit =
      let s = t.kids.[0].tags.[0];
      t.names.[0] = "new";
      if k > 0 then walk t.kids.[0].kids.[0] (k - 1); ;
      println s;
    ;
  """)(
    valid("a recursion over a tree writes only below its argument", """println "x";""")
  )

  check("""
    struct T { kids: Array T, names: Array String, tags: Array String };
    fn walk(t: T, k: Int): Unit =
      t.names.[0] = "new";
      if k > 0 then walk t.kids.[0].kids.[0] (k - 1); ;
    ;
    fn deep(t: T): Unit =
      let s = t.kids.[0].kids.[0].names.[0];
      walk t 3;
      println s;
    ;
    fn beside(t: T): Unit =
      let s = t.kids.[0].kids.[0].tags.[0];
      println s;
      walk t 3;
    ;
  """)(
    refused("a recursion over a tree writes at every depth", """println "x";""")
  )

  check("""
    struct Box { items: Array String, name: String };
    fn rep(f: Unit -> Unit, k: Int): Unit =
      if k > 0 then f (); rep f (k - 1); println "r";;
    ;
  """)(
    valid(
      "a recursion whose callback captures a struct and its field",
      """
      let box = Box [to_str 1] (to_str 2);
      let items = box.items;
      let n = length items;
      rep { items.[0] = to_str n; println box.name; } 2;
      """
    ),
    refused(
      "a borrow across a recursion whose callback captures a struct and its field",
      """
      let box = Box [to_str 1] (to_str 2);
      let items = box.items;
      let s = items.[0];
      rep { items.[0] = to_str 3; println box.name; } 2;
      println s;
      """
    )
  )

  check("""
    fn run(f: Unit -> Unit): Unit = f ();;
    fn loop(n: Int, a: Unit -> Unit, b: Unit -> Unit): Unit =
      if n > 0 then
        loop (n - 1) { run { loop 0 b a; }; } { run { run { loop 0 a a; b (); }; }; };
        println "b";
      else a (); b ();
      ;
    ;
  """)(
    valid(
      "a recursion that swaps and wraps two callbacks",
      """let xs = [int_to_str 11]; loop 2 { xs.[0] = "new"; } { println "q"; };"""
    ),
    refused(
      "a borrow across a recursion that swaps and wraps two callbacks",
      """let xs = ["a"]; let s = xs.[0]; loop 2 { xs.[0] = "new"; } { println "q"; }; println s;"""
    )
  )

  private val runAll = """
    fn run_all(fs: Array (Unit -> Unit), i: Int): Unit =
      if i < length fs then
        fs.[i] ();
        run_all fs (i + 1);
      ;
    ;
  """

  check(s"""$runAll fn hello(): Unit = println "hello";;""")(
    valid("a recursion that passes an array of functions along", "run_all [hello] 0;")
  )

  check(s"""
    $runAll
    let words = ["old"];
    fn clear(): Unit = words.[0] = "new";;
    fn over(fs: Array (Unit -> Unit), xs: Array String): Unit =
      let x = xs.[0];
      run_all fs 0;
      println x;
    ;
  """)(
    valid("a recursion over functions that write another array", """over [clear] ["a"];"""),
    refused("a recursion over functions that write the borrowed array", "over [clear] words;")
  )

  check("""
    fn hello(): Unit = println "hello";;
    fn bye(): Unit = println "bye";;
  """)(
    refused(
      "a refused write between arrays of functions has one error",
      "let fs = [hello]; let gs = [bye]; gs.[0] = fs.[0]; gs.[0] ();",
      ElementEscape
    )
  )

  test("an error names the first call that causes it") {
    val source = """fn copy_first(src: Array String, dst: Array String): Unit =
  let s = src.[0];
  dst.[0] = "new";
  println s;
;
pub fn main(): Unit =
  let xs = ["a"];
  let ys = ["b"];
  copy_first xs ys;
  copy_first xs xs;
  copy_first ys ys;
;"""
    semVisibleState(source).map { result =>
      val calls = result.errors.toList.map {
        case SemanticError.InvalidExpression(expr, ErrorFromCall(InvalidatedElement, call), _) =>
          expr.spanOpt.map(_.start.line) -> call.start.line
        case other => fail(s"Unexpected error: $other")
      }
      assertEquals(calls, List(Some(4) -> 10))
    }
  }

  test("an error for every caller names no call") {
    val source = """fn broken(xs: Array String): Unit =
  let s = xs.[0];
  xs.[0] = "new";
  println s;
;
pub fn main(): Unit = broken ["a"];;"""
    semVisibleState(source).map { result =>
      val reasons = result.errors.toList.collect {
        case SemanticError.InvalidExpression(_, reason, _) =>
          reason
      }
      assertEquals(reasons, List(InvalidatedElement))
    }
  }

  /** The lines of the errors about ended borrows, in the order in which they are reported. */
  private def checkLines(name: String, expected: Int*)(source: String): Unit =
    test(name) {
      semVisibleState(source).map { result =>
        val lines = result.errors.toList.map {
          case OwnershipProblem(expr, InvalidatedElement) => expr.spanOpt.map(_.start.line)
          case other => fail(s"Unexpected error: $other")
        }
        assertEquals(lines, expected.toList.map(_.some))
      }
    }

  checkLines("an ended borrow is not reported again under a new name", 4)(
    """fn f(src: Array String, dst: Array String): Unit =
  let s = src.[0];
  dst.[0] = "new";
  let t = s;
  dst.[0] = "again";
  let u = t;
  dst.[0] = "last";
  println u;
;
pub fn main(): Unit = let xs = ["a"]; f xs xs;;
"""
  )

  // The recursive call writes the array that the borrow comes from. Its own condition for the same
  // use has the two arrays in the opposite order.
  checkLines("a recursion that swaps the borrowed array and the written one", 5)(
    """fn swap(a: Array String, b: Array String, n: Int): Unit =
  let s = b.[0];
  if n > 0 then swap b a (n - 1);;
  a.[0] = "new";
  println s;
;
pub fn main(): Unit = println "end";;
"""
  )

  for (name, write, lines) <- List(
      ("can call it", "", Nil),
      ("reports what it writes", "p.[0] = \"new\";", List(4, 6))
    )
  do
    checkLines(s"a function inside a recursive function $name", lines*)(
      s"""fn outer(a: Array String, b: Array String): Unit =
  fn again(p: Array String, n: Int): Unit =
    let s = b.[0]; $write
    fn inner(m: Int): Unit =
      if m > 0 then again b (m - 1);;
      println s;
    ;
    inner n;
  ;
  again a 2;
;
pub fn main(): Unit = outer ["a"] ["b"];;
"""
    )

  checkLines("a new name reports a borrow that ends after the first use", 6)(
    """fn f(src: Array String, a: Array String, b: Array String): Unit =
  let s = src.[0];
  a.[0] = "new";
  let t = s;
  b.[0] = "again";
  println t;
;
pub fn main(): Unit = let xs = ["a"]; f xs ["b"] xs;;
"""
  )

  checkLines("an ended borrow does not hide the end of another one", 4, 6)(
    """fn f(p: Array String, q: Array String, a: Array String, b: Array String, c: Bool): Unit =
  let s = if c then p.[0]; else q.[0];;
  a.[0] = "new";
  let t = s;
  b.[0] = "again";
  println t;
;
pub fn main(): Unit = let xs = ["a"]; let ys = ["b"]; f xs ys xs ys true;;
"""
  )

  checkLines("every use of one name reports its ended borrow", 4, 5)(
    """fn f(src: Array String, dst: Array String): Unit =
  let s = src.[0];
  dst.[0] = "new";
  println s;
  println s;
;
pub fn main(): Unit = let xs = ["a"]; f xs xs;;
"""
  )

  // A function can write through the result of a function that its caller supplies.
  for (name, body) <- List(
      "a name for it" -> "let r = f 1; r.[0] = \"new\";",
      "another function" -> "put (f 1);"
    )
  do
    check(s"""
      let words = ["old"];
      let others = ["old"];
      fn get(i: Int): Array String = words;;
      fn get_other(i: Int): Array String = others;;
      fn put(a: Array String): Unit = a.[0] = "new";;
      fn clear(f: Int -> Array String): Unit = $body;
    """)(
      refused(
        s"a write to the result of a supplied function through $name",
        "let s = words.[0]; clear get; println s;"
      ),
      valid(
        s"a write to another result of a supplied function through $name",
        "let s = words.[0]; clear get_other; println s;"
      )
    )

  private val makeRunner = """
    fn put(a: Array String): Unit = a.[0] = "new";;
    fn make(): (Array String -> Unit) -> Unit =
      let ys = ["a"];
      let zs = ["b"];
      ~{ g: (Array String -> Unit) ->
        let s = ys.[0];
        g TARGET;
        println s;
      };
    ;
  """

  check(makeRunner.replace("TARGET", "ys"))(
    refused("a returned closure that lends its own array", "let h = make (); h put;")
  )

  check(makeRunner.replace("TARGET", "zs"))(
    valid("a returned closure that lends another array", "let h = make (); h put; h put;")
  )

  check("""
    struct Holder { run: (Array String -> Unit) -> Unit };
    fn put(a: Array String): Unit = a.[0] = "new";;
    fn see(a: Array String): Unit = println a.[0];;
    fn go(h: Holder, f: Array String -> Unit): Unit = h.run f;;
  """)(
    refused(
      "a closure in a struct field that lends its own array",
      """
      let ys = ["a"];
      let h = Holder ~{ g: (Array String -> Unit) -> let s = ys.[0]; g ys; println s; };
      go h put;
      """
    ),
    valid(
      "a closure in a struct field that lends its own array to a function that reads it",
      """
      let ys = ["a"];
      let h = Holder ~{ g: (Array String -> Unit) -> let s = ys.[0]; g ys; println s; };
      go h see;
      """
    )
  )

  // The callback of a closure can call the same closure again, which lends the same array.
  private val lenders = """
    struct Holder { run: (Array String -> Unit) -> Unit };
    fn put(a: Array String): Unit = a.[0] = "new";;
    fn see(a: Array String): Unit = println a.[0];;
    fn make(): (Array String -> Unit) -> Unit =
      let ys = ["a"];
      ~{ g: (Array String -> Unit) -> g ys; };
    ;
    fn poke(h: Holder): Unit = h.run put;;
    fn peek(h: Holder): Unit = h.run see;;
  """

  for (name, declaration, again, main) <- List(
      ("a returned closure", "", "h put;", "let h = make (); CALL"),
      ("a closure in a parameter", "fn use(h: ARG): Unit = CALL;", "h put;", "use (make ());"),
      ("a closure in a struct field", "", "h.run put;", "let h = Holder (make ()); CALL"),
      ("a closure in an array", "", "h.[0] put;", "let h = [make ()]; CALL"),
      (
        "a closure in a field of a parameter",
        "fn use(h: Holder): Unit = CALL;",
        "h.run put;",
        "use (Holder (make ()));"
      ),
      (
        "a closure in a struct field through another function",
        "fn use(h: Holder): Unit = CALL;",
        "poke h;",
        "use (Holder (make ()));"
      )
    )
  do
    val runner = if again.startsWith("poke") then "h.run" else again.stripSuffix(" put;")
    def program(text: String, inside: String): String =
      text
        .replace("CALL", s"$runner { a: Array String -> let s = a.[0]; $inside println s; };")
        .replace("ARG", "(Array String -> Unit) -> Unit")

    check(lenders + program(declaration, again))(
      refused(s"$name that its callback calls to write", program(main, again))
    )
    val read = again.replace("put", "see").replace("poke", "peek")
    check(lenders + program(declaration, read))(
      valid(s"$name that its callback calls to read", program(main, read))
    )

  // Replacing a slot destroys the closure in it and everything that the closure owns.
  private val renewal = lenders + """
    fn renew(hs: Array Holder): Unit = hs.[0] = Holder (make ());;
  """

  check(renewal)(
    refused(
      "a closure in an array that its callback replaces",
      "let hs = [Holder (make ())]; hs.[0].run { a: Array String -> hs.[0] = Holder (make ()); };"
    ),
    refused(
      "a closure in an array that another function replaces",
      "let hs = [Holder (make ())]; hs.[0].run { a: Array String -> renew hs; };"
    ),
    valid(
      "a closure in an array that is replaced after the call",
      "let hs = [Holder (make ())]; hs.[0].run see; renew hs; hs.[0].run put;"
    )
  )

  check(renewal + """
    fn both(hs: Array Holder, ks: Array Holder): Unit =
      hs.[0].run { a: Array String -> renew ks; };
    ;
  """)(
    refused(
      "a closure in one array for two parameters",
      "let hs = [Holder (make ())]; both hs hs;"
    ),
    valid("closures in two arrays", "both [Holder (make ())] [Holder (make ())];")
  )

  check(renewal + """
    let kept = [Holder (make ())];
    fn use(h: Holder): Unit = h.run { a: Array String -> renew kept; };;
  """)(
    refused("a closure in a module array that its callback replaces", "use kept.[0];"),
    valid("a closure outside the array that its callback replaces", "use (Holder (make ()));")
  )

  check(
    renewal + "fn lend(r: (Array String -> Unit) -> Unit, g: Array String -> Unit): Unit = r g;;"
  )(
    refused(
      "a closure in an array that another function calls",
      "let hs = [Holder (make ())]; lend hs.[0].run { a: Array String -> renew hs; };"
    ),
    valid(
      "a closure in an array that another function calls to read",
      "let hs = [Holder (make ())]; lend hs.[0].run see;"
    )
  )

  check("""
    fn count(n: Int): (Unit -> Unit) -> Unit =
      ~{ g: (Unit -> Unit) -> g (); println (int_to_str n); };
    ;
    fn once(g: Unit -> Unit): Unit = g ();;
    fn twice(g: Unit -> Unit): Unit = g (); g ();;
  """)(
    refused(
      "a closure in an array that owns only a number",
      "let fs = [count 1]; fs.[0] { fs.[0] = count 2; };"
    ),
    valid(
      "a function without captures in an array that its callback replaces",
      "let fs = [once]; fs.[0] { fs.[0] = twice; };"
    )
  )

  // The unknown result of `pick` can be an element of `fs`.
  check("""
    fn count(n: Int): (Unit -> Unit) -> Unit =
      ~{ g: (Unit -> Unit) -> g (); println (int_to_str n); };
    ;
    fn first(fs: Array ((Unit -> Unit) -> Unit)): (Unit -> Unit) -> Unit = @metal:ffi;;
    fn go(
      pick: Array ((Unit -> Unit) -> Unit) -> ((Unit -> Unit) -> Unit),
      fs: Array ((Unit -> Unit) -> Unit)
    ): Unit =
      let r = pick fs;
      r { fs.[0] = count 2; };
    ;
  """)(
    refused(
      "a function from an unknown call whose callback replaces the slot",
      "go first [count 1];",
      ParameterOwnershipMismatch,
      InvalidatedElement
    )
  )

  // Unknown code can call a function that it finds in a struct, with a function of its own.
  for (name, declaration, call) <- List(
      ("a native function", "fn fire(h: Holder): Unit = @metal:ffi;;", "fire h;"),
      ("an unknown function", "", "f h;")
    )
  do
    check(s"""
      $lenders
      $declaration
      pub fn drive(f: Holder -> Unit): Unit =
        let h = Holder (make ());
        h.run { a: Array String -> let s = a.[0]; $call println s; };
      ;
    """)(
      refused(s"$name that receives the closure whose array is borrowed", "println \"x\";")
    )

  // Native code can return one array in both fields.
  private val halves = """
    struct Halves { left: Array String, right: Array String };
    fn stored(i: Int): Halves = @metal:ffi;;
    fn fresh(i: Int): Halves = Halves ["a"] ["b"];;
    fn use(r: Halves): Unit =
      let s = r.left.[0];
      r.right.[0] = "new";
      println s;
    ;
    fn outer(r: Halves): Unit = use r;;
    fn pass(f: Int -> Halves): Unit = use (f 1);;
    fn once(f: Int -> Halves): Unit =
      let r = f 1;
      let s = r.left.[0];
      r.right.[0] = "new";
      println s;
    ;
  """

  check(halves)(
    valid("two fields of a new struct", "use (fresh 1); outer (fresh 1);"),
    refused("two fields of a native value", "use (stored 1);"),
    refused("two fields of a native value in an outer function", "outer (stored 1);"),
    valid("two fields of a new struct from a supplied function", "once fresh;"),
    refused("two fields of a native value from a supplied function", "once stored;"),
    valid("two fields of a new struct from a supplied function in another one", "pass fresh;"),
    refused(
      "two fields of a native value from a supplied function in another one",
      "pass stored;"
    )
  )

  // The recursion shortens the path of the write.
  check("""
    struct Tree { kids: Array Tree, names: Array String, tags: Array String };
    fn stored(i: Int): Tree = @metal:ffi;;
    fn walk(t: Tree, k: Int): Unit =
      t.names.[0] = "new";
      let s = t.kids.[0].tags.[0];
      if k > 0 then walk t.kids.[0].kids.[0] (k - 1); ;
      println s;
    ;
  """)(
    // Each round borrows `t` from the tree of the round before, so the write ends `t` and `s`. The
    // errors are at the two later uses of `t` and at the use of `s`.
    refused(
      "a recursion over a native value that writes another part",
      "walk (stored 1) 2;",
      List.fill(3)(InvalidatedElement)*
    )
  )

  check("""
    fn supply(): Array (Array String) = @metal:ffi;;
    fn use(rows: Array (Array String)): Unit =
      let a = rows.[0];
      a.[0] = "new";
      println a.[0];
    ;
  """)(
    valid("a write inside an element of a new array", """use [["a"]];"""),
    refused("a write inside an element of a native array", "use (supply ());")
  )

  private val points = """
    struct P { x: Int };
    fn store(~p: P): Array P = [p];;
    fn show(p: P): Unit = println (int_to_str p.x);;
    fn after(g: P -> Array P, ~p: P): Unit = let r = g p; show p;;
    fn twice(g: P -> Array P, ~p: P): Unit = let r = g p; let t = g p; ();;
    fn both(g: P -> Array P, ~p: P, ~q: P): Unit = let r = g p; show q;;
    fn run(f: Unit -> Unit, ~p: P): Unit = let r = [p]; f ();;
    fn run_first(f: Unit -> Unit, ~p: P): Unit = f (); let r = [p]; ();;
    fn loop(~p: P, k: Int): Unit =
      if k > 0 then loop (P k) (k - 1);;
      show p;
      let r = [p];
      ();
    ;
  """

  check(points)(
    refused(
      "a new struct after a supplied function moved it",
      "after store (P 1);",
      MovedIntoArray
    ),
    refused(
      "a new struct that a supplied function moves twice",
      "twice store (P 1);",
      MovedIntoArray
    ),
    valid("a new struct after a supplied function moved another one", "both store (P 1) (P 2);"),
    refused(
      "a closure that uses a struct after it moved",
      "let q = P 1; run { show q; } q;",
      MovedIntoArray
    ),
    refused(
      "a named closure that uses a struct after it moved",
      "let q = P 1; let g = { show q; }; run g q;",
      MovedIntoArray
    ),
    valid("a struct after a recursive call that moves a new one", "loop (P 1) 2;"),
    valid("a closure that uses a struct before it moves", "let q = P 1; run_first { show q; } q;"),
    valid(
      "a closure that uses a struct after another one moved",
      "let q = P 1; run { show q; } (P 2);"
    )
  )

  // The function that a caller supplies decides whether the result can be stored or returned.
  check("""
    struct P { x: Int };
    fn same(p: P): P = p;;
    fn copy(p: P): P = ^p;;
    fn store(f: P -> P, p: P): Array P = let r = f p; [r];;
  """)(
    refused(
      "a borrowed struct from a supplied function in an array",
      "let p = P 1; let a = store same p;",
      BorrowedSink
    ),
    valid(
      "a new struct from a supplied function in an array",
      "let p = P 1; let a = store copy p;"
    )
  )

  check("""
    fn view(s: String): String = @metal:ffi;;
    fn number(s: String): String = int_to_str 1;;
    fn get(f: String -> String, a: Array String): String = f a.[0];;
  """)(
    refused(
      "a part of an element that a supplied function returns",
      """let xs = ["a"]; println (get view xs);""",
      ElementEscape
    ),
    valid(
      "a new string that a supplied function returns",
      """let xs = ["a"]; println (get number xs);"""
    )
  )

  check("""
    struct Holder { run: Unit -> Unit };
    fn poke(): Unit = println "poke";;
    fn first(hs: Array Holder): Holder = @metal:ffi;;
    fn go(pick: Array Holder -> Holder, hs: Array Holder): Unit = let h = pick hs; h.run ();;
  """)(
    refused(
      "a function in a slot that a supplied function reads",
      "go first [Holder poke];",
      ParameterOwnershipMismatch
    )
  )

  // In the module, only `drive` itself calls `drive`. Another caller can supply any function.
  for (name, next) <- List(
      "itself" -> "hh",
      "itself in a conditional" -> "(if n == 1 then hh; else hh;)"
    )
  do
    check(s"""
      struct Holder { run: Array String -> Unit };
      fn see(a: Array String): Unit = println a.[0];;
      fn go(h: Holder, a: Array String): Unit = let s = a.[0]; h.run a; println s;;
      pub fn drive(hh: Holder, n: Int): Unit =
        go hh ["a"];
        if n > 0 then drive $next (n - 1);;
      ;
    """)(
      refused(
        s"a borrow across the call of a function that a public function passes only to $name",
        """go (Holder see) ["b"];""",
        ParameterOwnershipMismatch,
        InvalidatedElement
      )
    )

  // Code without a body in the module can call every function that it receives.
  for (name, declaration, call) <- List(
      ("a native function", "fn fire(f: Unit -> Unit): Unit = @metal:ffi;;", "fire f;"),
      (
        "a function from native code",
        "fn handler(): (Unit -> Unit) -> Unit = @metal:ffi;;",
        "let run = handler (); run f;"
      )
    )
  do
    check(s"""
      $declaration
      fn around(a: Array String, f: Unit -> Unit): Unit = let s = a.[0]; $call println s;;
    """)(
      refused(
        s"a callback that $name receives writes the borrowed array",
        """let xs = ["a"]; around xs { xs.[0] = "new"; };"""
      ),
      valid(
        s"a callback that $name receives writes another array",
        """let xs = ["a"]; let ys = ["b"]; around xs { ys.[0] = "new"; };"""
      )
    )

  // All rounds of a recursion share one name for the result of a supplied function. A borrow of the
  // result then ends when the next round releases its own result, although that is another array.
  check("""
    fn make(i: Int): Array String = [int_to_str i];;
    fn loop(f: Int -> Array String, k: Int): Unit =
      let r = f k;
      let s = r.[0];
      if k > 0 then loop f (k - 1); ;
      println s;
    ;
  """)(
    refused("a borrow from a new result across a recursion", "loop make 2;")
  )

  check("""
    fn view(s: String): String = @metal:ffi;;
    fn put(a: Array String): Unit = a.[0] = "new";;
    fn loop(f: String -> String, w: Array String -> Unit, k: Int): Unit =
      let ys = [int_to_str k];
      let s = f ys.[0];
      if k > 0 then loop f w (k - 1); ;
      println s;
      w ys;
    ;
  """)(
    refused("a borrow in a result across a recursion that writes a new array", "loop view put 2;")
  )

  check(
    s"$runAll fn known(): Unit = println \"x\";; fn stored(): Array (Unit -> Unit) = @metal:ffi;;"
  )(
    refused(
      "a recursion over an array of functions from native code",
      "run_all [known] 0; run_all (stored ()) 0;",
      ParameterOwnershipMismatch
    )
  )

  // The calls fail at different uses. An error at the use that hands the borrow over hides the
  // error at the new name for every call.
  checkLines("an error of one call hides the same borrow in another call", 4)(
    """fn f(src: Array String, a: Array String, b: Array String): Unit =
  let s = src.[0];
  a.[0] = "new";
  let t = s;
  b.[0] = "again";
  println t;
;
pub fn main(): Unit = let xs = ["a"]; let ys = ["b"]; f xs xs ys; f xs ys xs;;
"""
  )

  private val copyFirst = """fn copy_first(src: Array String, dst: Array String): Unit =
  let s = src.[0];
  dst.[0] = "new";
  println s;
;
"""

  for (name, outer, main, cause) <- List(
      (
        "the call of an outer function that causes it",
        "fn outer(p: Array String, q: Array String): Unit = copy_first p q;;",
        "outer xs ys; outer xs xs;",
        "outer xs xs"
      ),
      (
        "the call inside a function that is wrong for every caller",
        "fn outer(p: Array String): Unit = copy_first p p;;",
        "outer xs; outer ys;",
        "copy_first p p"
      )
    )
  do
    test(s"an error names $name") {
      val source = s"""$copyFirst$outer
pub fn main(): Unit = let xs = ["a"]; let ys = ["b"]; $main;"""
      semVisibleState(source).map { result =>
        val calls = result.errors.toList.map {
          case SemanticError.InvalidExpression(_, ErrorFromCall(InvalidatedElement, call), _) =>
            call.start.index
          case other => fail(s"Unexpected error: $other")
        }
        assertEquals(calls, List(source.indexOf(cause)))
      }
    }

  test("the message of an error names the call that causes it") {
    val source = copyFirst + """pub fn main(): Unit =
  let xs = ["a"];
  copy_first xs xs;
;"""
    semVisibleState(source).map { result =>
      val messages = result.errors.toList.map(diagnosticMessage)
      assertEquals(messages.size, 1)
      assert(messages.forall(_.contains("The call at [8:3]")), messages.toString)
    }
  }
