package mml.mmlclib.codegen

import mml.mmlclib.test.BaseEffFunSuite

class BindingIdentityTests extends BaseEffFunSuite:

  test("module and function initializers capture immediate parameters"):
    val source = """
      fn force(f: Unit -> Bool): Bool = f ();;
      let result = { x: Bool -> force { x; }; } true;
      fn run(): Bool = { x: Bool -> force { x; }; } true;;
      pub fn main(): Unit =
        println (to_str result);
        println (to_str (run ()));
      ;
    """
    runSanitizedProgram(source, "InitializerCapture", 3, List("true", "true"))

  test("later arguments and their closures read the caller's binding under shadowing"):
    val source = """
      fn shadowed(): Bool =
        let x: Bool = false;
        { x: Bool, y: Bool -> y; } true x;
      ;
      fn control(): Bool =
        let x: Bool = false;
        { a: Bool, y: Bool -> y; } true x;
      ;
      fn captured(): Bool =
        let x: Bool = false;
        { x: Bool, f: (Unit -> Bool) -> f (); } true { x; };
      ;
      pub fn main(): Unit =
        println (to_str (shadowed ()));
        println (to_str (control ()));
        println (to_str (captured ()));
      ;
    """
    runSanitizedProgram(source, "CallerScope", 3, List("false", "false", "false"))

  test("a module binding remains global inside a shadowing direct application"):
    val source = """
      let x = false;
      let result = { x: Bool, y: Bool -> y; } true x;
      pub fn main(): Unit = println (to_str result);;
    """
    runSanitizedProgram(source, "GlobalArgument", 3, List("false"))

  test("a shadowed callable argument retains its original environment"):
    val source = """
      fn run(f: Unit -> Int): Int =
        { f: (Unit -> Int), g: (Unit -> Int) -> f () + g (); } { 2; } f;
      ;
      pub fn main(): Unit =
        let x = 40;
        println (to_str (run { x; }));
      ;
    """
    runSanitizedProgram(source, "CallableArgument", 3, List("42"))

  test("Unit globals preserve initializer effects without allocating storage"):
    val source = """
      let u = ();
      let effect = println "init";
      pub fn main(): Unit =
        println (to_str ({ u: Unit, v: Unit -> 42; } () u));
        println (to_str ({ a: Unit, v: Unit -> 43; } () effect));
      ;
    """
    runSanitizedProgram(source, "UnitGlobals", 3, List("init", "42", "43"))

  test("move closures capture the caller's owned string across borrowed and consuming parameters"):
    val source = """
      let borrowed = { ~x: String ->
        { x: String, f: (Unit -> Int) -> f (); } "a" ~{ x.length; };
      } (int_to_str 123);
      let borrowedControl = { ~x: String ->
        { a: String, f: (Unit -> Int) -> f (); } "a" ~{ x.length; };
      } (int_to_str 123);
      let consumed = { ~x: String ->
        { ~x: String, f: (Unit -> Int) -> f (); } (int_to_str 9) ~{ x.length; };
      } (int_to_str 123);
      let consumedControl = { ~x: String ->
        { ~a: String, f: (Unit -> Int) -> f (); } (int_to_str 9) ~{ x.length; };
      } (int_to_str 123);
      pub fn main(): Unit =
        println (to_str borrowed);
        println (to_str borrowedControl);
        println (to_str consumed);
        println (to_str consumedControl);
      ;
    """
    runSanitizedProgram(source, "MoveCapture", 3, List("3", "3", "3", "3"))

  test("module storage keeps direct and locally bound move closures alive"):
    val source = """
      let direct = { x: Int -> ~{ x; }; } 42;
      let aliased = { x: Int -> let f = ~{ x; }; f; } 43;
      let selected = { x: Int ->
        let f = ~{ x; };
        if x > 0 then f; else ~{ 45; };;
      } 44;
      let unselected = { x: Int ->
        let f = ~{ x; };
        if x > 0 then f; else ~{ 45; };;
      } 0;
      pub fn main(): Unit =
        println (to_str (direct ()));
        println (to_str (aliased ()));
        println (to_str (selected ()));
        println (to_str (unselected ()));
      ;
    """
    runSanitizedProgram(source, "StoredClosures", 3, List("42", "43", "44", "45"))

  test("nested closures can call their enclosing recursive local with or without captures"):
    val source = """
      fn force(f: Unit -> Int): Int = f ();;
      fn plain(): Int =
        fn count(n: Int): Int =
          if n == 0 then 42; else force { count (n - 1); };;;
        count 2;
      ;
      fn capturing(base: Int): Int =
        fn count(n: Int): Int =
          if n == 0 then base; else force { count (n - 1); };;;
        count 2;
      ;
      fn moving(base: Int): Int =
        fn ~count(n: Int): Int =
          if n == 0 then base; else force { count (n - 1); };;;
        count 2;
      ;
      pub fn main(): Unit =
        println (to_str (plain ()));
        println (to_str (capturing 43));
        println (to_str (moving 44));
      ;
    """
    runSanitizedProgram(source, "NestedSelf", 3, List("42", "43", "44"))

  test("a nested move can retain a recursive function with no environment"):
    val source = """
      fn make(): Unit -> Int =
        fn step(n: Int): Unit -> Int =
          if n == 0 then ~{ 42; };
          else ~{ let next = step (n - 1); next (); };;;
        step 1;
      ;
      pub fn main(): Unit =
        let f = make ();
        println (to_str (f ()));
      ;
    """
    runSanitizedProgram(source, "StaticSelf", 3, List("42"))

  test("module results can select owned or static strings"):
    val source = """
      let owned = { x: Int ->
        let owner = int_to_str x;
        if x > 0 then owner; else "static";;
      } 42;
      let fixed = { x: Int ->
        let owner = int_to_str x;
        if x > 0 then owner; else "static";;
      } 0;
      pub fn main(): Unit =
        println owned;
        println fixed;
      ;
    """
    runSanitizedProgram(source, "GlobalAlternatives", 3, List("42", "static"))
