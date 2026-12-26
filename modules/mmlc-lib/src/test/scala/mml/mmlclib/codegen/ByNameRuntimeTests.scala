package mml.mmlclib.codegen

import mml.mmlclib.test.BaseEffFunSuite

class ByNameRuntimeTests extends BaseEffFunSuite:

  test("Boolean operators evaluate the left once and only demand the deciding right operand"):
    val source = """
      fn mark(label: String, value: Bool) = println label; value;;
      pub fn main() =
        println (to_str ((mark "L1" false) and (mark "R1" true)));
        println (to_str ((mark "L2" true) and (mark "R2" false)));
        println (to_str ((mark "L3" true) or (mark "R3" false)));
        println (to_str ((mark "L4" false) or (mark "R4" true)));
        let mixed = (mark "A" false) and (mark "B" true) or (mark "C" true) and (mark "D" true);
        println (to_str mixed);
      ;
    """
    runSanitizedProgram(
      source,
      "BooleanOrder",
      3,
      List(
        "L1",
        "false",
        "L2",
        "R2",
        "false",
        "L3",
        "true",
        "L4",
        "R4",
        "true",
        "A",
        "C",
        "D",
        "true"
      )
    )

  test("deferred initializer and later arguments capture caller identities under shadowing"):
    val source = """
      fn force(=> value: Bool) = value;;
      let global = { x: Bool -> force x; } true;
      fn run() = let x = false; { x: Bool, => y: Bool -> y; } true x;;
      pub fn main() =
        println (to_str global);
        println (to_str (run ()));
      ;
    """
    runSanitizedProgram(source, "DeferredIdentity", 3, List("true", "false"))

  test("partial application evaluates only eager inputs at creation and repeats deferred effects"):
    val source = """
      fn mark(n: Int) = println (to_str n); n;;
      fn add(a: Int, => b: Int, c: Int) = a + b + b + c;;
      pub fn main() =
        let plus = add (mark 1) (mark 2);
        println "ready";
        println (to_str (plus (mark 3)));
        println (to_str (plus (mark 4)));
        println (to_str ((({ x: Int, => y: Int -> x + y + y; }): Int -> => Int -> Int) 2 (mark 5)));
        println (to_str ((({ x: Int, => y: Int -> x; }): Int -> => Int -> Int) 2 (mark 6)));
      ;
    """
    runSanitizedProgram(
      source,
      "DeferredPartial",
      3,
      List("1", "ready", "3", "2", "2", "8", "4", "2", "2", "9", "5", "5", "12", "2")
    )

  test("a deferred function factory runs after the eager argument on each demand"):
    val source = """
      fn mark(n: Int) = println (to_str n); n;;
      fn factory() = println "factory"; { x: Int -> println "body"; x; };;
      fn run(enabled: Bool, => f: Int -> Int) =
        if enabled then f (mark 1) + f (mark 1); else 0;;
      ;
      pub fn main() =
        println (to_str (run false (factory ())));
        println (to_str (run true (factory ())));
      ;
    """
    runSanitizedProgram(
      source,
      "DeferredFactory",
      3,
      List("0", "1", "factory", "body", "1", "factory", "body", "2")
    )

  test("tail calls reuse both thunks and demand a fresh predicate on every iteration"):
    val source = """
      fn loop(limit: Int, => pred: Bool, => body: Unit): Unit =
        if limit > 0 then
          if pred then body; loop (limit - 1) pred body; else ();;
        else ();;
      ;
      fn test(n: Int) =
        let counter = ar_int_new 1;
        ar_int_set counter 0 n;
        fn predicate() = println "predicate"; (ar_int_get counter 0) > 0;;
        fn step() = println "body"; ar_int_set counter 0 ((ar_int_get counter 0) - 1);;
        loop 5 (predicate ()) (step ());
      ;
      pub fn main() = test 0; test 2;;
    """
    runSanitizedProgram(
      source,
      "DeferredLoop",
      3,
      List("predicate", "predicate", "body", "predicate", "body", "predicate")
    )

  test("generic aliases, local functions, lambda adapters and protocol dispatch preserve modes"):
    val source = """
      type Test = => Bool -> Bool;
      protocol Delay 'T = fn ignore(=> x: 'T): Bool; ;
      instance Delay Bool = fn ignore(=> x) = true;; ;
      fn effect() = println "effect"; false;;
      fn apply(f: => 'T -> Bool, => x: 'T) = f x;;
      fn eager(x: Bool) = x;;
      pub fn main() =
        fn skip(=> x: Bool) = true;;
        let selected: Test = skip;
        println (to_str (apply selected (effect ())));
        println (to_str (ignore (effect ())));
        println (to_str (apply { => x: Bool -> eager x; } (effect ())));
      ;
    """
    runSanitizedProgram(source, "DeferredCallbacks", 3, List("true", "true", "effect", "false"))

  test("owned reads and direct partial applications produce one fresh result per use"):
    cats.effect.IO
      .blocking(java.nio.file.Files.readString(java.nio.file.Path.of("tests/mem/by-name.mml")))
      .flatMap: source =>
        runSanitizedProgram(
          source,
          "DeferredOwnership",
          3,
          List(
            "hi",
            "hello",
            "hello",
            "42",
            "hello",
            "hello",
            "hi",
            "hi",
            "789",
            "789",
            "ready",
            "allocating",
            "42",
            "1",
            "allocating",
            "42",
            "2",
            "hello"
          )
        )

  test("an unused deferred Unit prefix skips its effects while an eager prefix runs once"):
    val source = """
      fn later(=> effect: Unit, n: Int) = effect; n;;
      fn now(effect: Unit, n: Int) = effect; n;;
      pub fn main() =
        let unused = later (println "unused");
        let eager = now (println "eager");
        let delayed = later (println "delayed");
        println "ready";
        println (to_str (eager 1));
        println (to_str (delayed 2));
        println (to_str (delayed 3));
      ;
    """
    runSanitizedProgram(
      source,
      "DeferredUnit",
      3,
      List("eager", "ready", "1", "delayed", "2", "delayed", "3")
    )

  test("a synchronous Boolean operand may call an iteration-local borrowing closure"):
    val source = """
      fn loop(i: Int): Bool =
        let pass = { i > 0; };
        if i == 0 then true;
        else if true and (pass ()) then loop (i - 1); else false;; ;
      ;
      pub fn main() = println (to_str (loop 2));;
    """
    runSanitizedProgram(source, "DeferredLoopBorrow", 3, List("true"))
