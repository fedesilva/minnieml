package mml.mmlclib.codegen

import cats.effect.IO
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.test.llvm.LlvmAssertions

import java.nio.file.Files

class IntrinsicArrayExecutionTests extends BaseEffFunSuite, LlvmAssertions:

  for
    (access, checked) <- List("." -> true, ".!" -> false)
    (operation, statement) <- List(
      "read" -> s"println (to_str xs${access}[0]);",
      "write" -> s"xs${access}[0] = 2;"
    )
  do
    test(s"${access}[] $operation checks the bounds before the slot exactly when requested") {
      val source = s"pub fn main(): Unit = let xs = [1]; $statement;"
      compileAndGenerate(source).map { ir =>
        val functions =
          ir.split("\ndefine ").filter(_.contains("call void @__mml_array_check(")).toList
        val order = functions.map { body =>
          """call void @__mml_array_check|getelementptr|load|store""".r
            .findAllIn(body)
            .toList
            .take(2)
        }
        val expected = List("call void @__mml_array_check", "getelementptr")
        assertEquals(order, if checked then List(expected) else Nil)
      }
    }

  // A library is optimized before the runtime is linked. An executable is optimized afterward.
  for (mode, entry) <- List(
      CompilationMode.Exe -> "main",
      CompilationMode.Library -> "arrayreload_main"
    )
  do
    test(s"a call that cannot reach an array keeps its stored values known in $mode mode") {
      val source = """
        pub fn main(args: Array String): Unit =
          let xs = [int_to_double (length args)];
          println "unrelated";
          println (to_str xs.[0]);
        ;
      """
      withSourceFixture(source, "ArrayReload.mml") { (path, config) =>
        for
          (_, _, optimized) <- compileWithOptimizedIr(path, config.copy(mode = mode))
          ir <- IO.blocking(Files.readString(optimized))
        yield
          val main = functionBody(ir, entry)
          // Inlined runtime code loads integers and pointers, but no doubles.
          assert(!main.contains("= load double,"), main)
      }
    }

  for level <- List(0, 3) do
    test(s"indexing evaluates each operand once from left to right at O$level") {
      val markers = List("receiver", "index", "replacement", "receiver", "index", "7")
      runSanitizedProgram(
        """
        fn receiver(): Array Int = println "receiver"; [7];;
        fn index(): Int = println "index"; 0;;
        fn replacement(): Int = println "replacement"; 9;;
        pub fn main(): Unit =
          (receiver ()).[index ()] = replacement ();
          println (to_str (receiver ()).[index ()]);
          (receiver ()).![index ()] = replacement ();
          println (to_str (receiver ()).![index ()]);
        ;
      """,
        s"ArrayEvaluation$level",
        optLevel       = level,
        expectedOutput = markers ++ markers
      )
    }

    test(s"conditional cleanup in an initializer preserves its independent result at O$level") {
      runSanitizedProgram(
        """
        fn make(i: Int): String =
          let s = if i == 0 then int_to_str i; else "x";;
          int_to_str i;
        ;
        pub fn main(): Unit =
          let xs = array_init 2 make;
          println xs.[0];
          println xs.[1];
        ;
      """,
        s"ArrayInitializerCleanup$level",
        optLevel       = level,
        expectedOutput = List("0", "1")
      )
    }

    test(s"checked, unchecked and indirect operations preserve value order at O$level") {
      runSanitizedProgram(
        """
        fn make(i: Int): Int = println (to_str i); i * 2;;
        pub fn main(): Unit =
          let xs = array_init 3 make;
          let read = array_get xs;
          let update = array_set xs 1;
          update 37;
          println (to_str (read 1));
          xs.[0] = xs.[1] + 5;
          println (to_str xs.![0]);
          xs.![1] = 9;
          println (to_str xs.[1]);
          let empty = array_init 0 make;
          println (to_str (length empty));
          let units = [println "a", println "b"];
          units.[1];
          println (to_str (length units));
        ;
      """,
        s"ArrayOperations$level",
        expectedOutput = List("0", "1", "2", "37", "42", "9", "0", "a", "b", "2"),
        optLevel       = level
      )
    }

    test(s"array fields clone independently and replace owned elements at O$level") {
      runSanitizedProgram(
        """
        struct Table { rows: Array (Array String) };
        fn dup(value: 'T): 'T where 'T: Clone = ^value;;
        pub fn main(): Unit =
          let table = Table [["hello", "world"]];
          let copy = dup table;
          copy.rows.![0].[0] = "changed";
          println table.rows.[0].[0];
          println copy.rows.[0].[0];
          let strings = array_init 2 { i -> int_to_str i };
          let other = dup strings;
          strings.![0] = concat "foo" "bar";
          println strings.[0];
          println other.[0];
        ;
      """,
        s"ArrayClone$level",
        expectedOutput = List("hello", "changed", "foobar", "0"),
        optLevel       = level
      )
    }

    test(s"temporary owners survive through the final use at O$level") {
      runSanitizedProgram(
        """
        fn make(): Array String = [int_to_str 23];;
        pub fn main(): Unit =
          let x = (make ()).[0];
          println x;
          println (make ()).![0];
          let strings = ["abc"];
          let old = strings.[0];
          println old;
          strings.[0] = "b";
          println strings.[0];
        ;
      """,
        s"ArrayTemps$level",
        expectedOutput = List("23", "23", "abc", "b"),
        optLevel       = level
      )
    }

  for (count, panic) <- List(
      -1 -> "negative array length",
      1 -> "str_to_int: non-digit character"
    )
  do
    test(s"array_init length $count distinguishes validation from callback failure") {
      runFailingProgram(
        s"""
        pub fn main(): Unit =
          let xs = array_init ($count) { i -> str_to_int "unexpected" };
          println (to_str (length xs));
        ;
      """,
        "ArrayPanic",
        expectedCode  = 134,
        expectedError = s"panic: $panic"
      )
    }

  // In a module named mml these functions link as mml_array_allocate and mml_array_check. They must
  // not collide with the runtime's array functions, whether the module declares those (literal) or
  // not (scalar).
  for (kind, value) <- List(
      "literal" -> "[array_allocate 41].[0]",
      "scalar" -> "array_allocate 41"
    )
  do
    test(s"mml module can define array_allocate and array_check with a $kind") {
      runSanitizedProgram(
        s"""
        pub fn array_allocate(n: Int): Int = n + 1;;
        pub fn array_check(n: Int): Int = n;;
        pub fn main(): Unit = println (to_str (array_check ($value)));;
      """,
        "mml",
        optLevel       = 0,
        expectedOutput = List("42")
      )
    }

  // Use bit patterns to exercise each slot layout without requiring floating-point arithmetic
  // or adding foreign function support for these types.
  for
    (repr, conversions) <- List(
      "i128" -> """
      fn wide(x: Int): Wide = @metal:tpl["zext i32 %operand to i128"];;
      fn narrow(x: Wide): Int = @metal:tpl["trunc i128 %operand to i32"];;
    """,
      "fp128" -> """
      type Bits = @metal:repr[t=i128];
      fn bits(x: Int): Bits = @metal:tpl["zext i32 %operand to i128"];;
      fn to_int(x: Bits): Int = @metal:tpl["trunc i128 %operand to i32"];;
      fn pack(x: Bits): Wide = @metal:tpl["bitcast i128 %operand to fp128"];;
      fn unpack(x: Wide): Bits = @metal:tpl["bitcast fp128 %operand to i128"];;
      fn wide(x: Int): Wide = pack (bits x);;
      fn narrow(x: Wide): Int = to_int (unpack x);;
    """,
      "bfloat" -> """
      type Bits = @metal:repr[t=i16];
      fn bits(x: Int): Bits = @metal:tpl["trunc i32 %operand to i16"];;
      fn to_int(x: Bits): Int = @metal:tpl["zext i16 %operand to i32"];;
      fn pack(x: Bits): Wide = @metal:tpl["bitcast i16 %operand to bfloat"];;
      fn unpack(x: Wide): Bits = @metal:tpl["bitcast bfloat %operand to i16"];;
      fn wide(x: Int): Wide = pack (bits x);;
      fn narrow(x: Wide): Int = to_int (unpack x);;
    """
    )
    level <- List(0, 3)
  do
    test(s"empty and populated $repr arrays use the target's element layout at O$level") {
      runSanitizedProgram(
        s"""
        type Wide = @metal:repr[t=$repr];
        $conversions
        pub fn main(): Unit =
          let empty: Array Wide = [];
          let xs = [wide 8, wide 9];
          xs.[1] = wide 42;
          println (to_str (length empty));
          println (to_str (narrow xs.[0]));
          println (to_str (narrow xs.[1]));
        ;
      """,
        s"ArrayStorage$level",
        optLevel       = level,
        expectedOutput = List("0", "8", "42")
      )
    }

  for level <- List(0, 3) do
    test(s"an array of owned closures destroys displaced and final environments at O$level") {
      runSanitizedProgram(
        """
        fn make(n: Int): Int -> Int =
          let s = int_to_str n;
          ~{ i: Int -> s.length + i };
        ;
        pub fn main(): Unit =
          let fs = [make 23, make 456];
          let first = fs.[0];
          println (to_str (first 0));
          fs.[0] = make 6789;
          let other = fs.[0];
          println (to_str (other 1));
        ;
      """,
        s"ArrayClosures$level",
        expectedOutput = List("2", "5"),
        optLevel       = level
      )
    }

    test(s"copying an array of Int skips the scalar Clone instance and its effects at O$level") {
      runSanitizedProgram(
        """
        let labels = ["before"];
        instance Clone Int =
          op ^(x) = labels.[0] = "after"; x + 1;;
        ;
        pub fn main(): Unit =
          let prior = labels.[0];
          let xs = [7];
          let ys = ^xs;
          println prior;
          println (to_str ys.[0]);
          println (to_str (^(xs.[0])));
          println labels.[0];
        ;
      """,
        s"ArrayScalarCopies$level",
        expectedOutput = List("before", "7", "8", "after"),
        optLevel       = level
      )
    }

    test(s"scalar struct Clone is called once per element in index order at O$level") {
      runSanitizedProgram(
        """
        type Cell = @metal:repr { n: Int };
        instance Clone Cell =
          op ^(cell) = println (to_str cell.n); Cell cell.n;;
        ;
        pub fn main(): Unit =
          let xs = [Cell 8, Cell 2, Cell 5];
          let ys = ^xs;
          println (to_str ys.[0].n);
        ;
      """,
        s"ArrayElementClones$level",
        expectedOutput = List("8", "2", "5", "8"),
        optLevel       = level
      )
    }

    test(s"a by-name initializer evaluates once per slot and skips an empty array at O$level") {
      runSanitizedProgram(
        """
        fn fresh(): String = println "make"; int_to_str 42;;
        pub fn main(): Unit =
          let empty = array_new 0 (fresh ());
          let xs = array_new 2 (fresh ());
          println xs.[1];
          println (to_str (length empty));
        ;
      """,
        s"ArrayByName$level",
        expectedOutput = List("make", "make", "42", "0"),
        optLevel       = level
      )
    }

    test(s"cloning an array of structs copies the strings in their fields at O$level") {
      runSanitizedProgram(
        """
        struct Person { name: String, age: Int };
        pub fn main(): Unit =
          let xs = [Person ("Fe" ++ "de") 1, Person (int_to_str 42) 2];
          let ys = ^xs;
          xs.[0] = Person ("co" ++ "co") 3;
          xs.![1] = Person (int_to_str 7) 4;
          println xs.[0].name;
          println xs.[1].name;
          println ys.[0].name;
          println ys.[1].name;
          let zs = array_init 3 { i -> Person (int_to_str i) i };
          println zs.[2].name;
        ;
      """,
        s"ArrayStructs$level",
        expectedOutput = List("coco", "7", "Fede", "42", "2"),
        optLevel       = level
      )
    }

    test(s"replacing a row destroys its strings without affecting a clone at O$level") {
      runSanitizedProgram(
        """
        pub fn main(): Unit =
          let rows = [["a" ++ "b", int_to_str 1], [int_to_str 2]];
          rows.[0] = ["c" ++ "d"];
          rows.![1] = array_init 2 { i -> int_to_str (i + 10) };
          println rows.[0].[0];
          println rows.[1].[1];
          let copy = ^rows;
          rows.[1] = [];
          println copy.[1].[0];
          println (to_str (length rows.[1]));
        ;
      """,
        s"ArrayRows$level",
        expectedOutput = List("cd", "11", "10", "0"),
        optLevel       = level
      )
    }

    test(s"a move closure releases its array whether or not it is called at O$level") {
      runSanitizedProgram(
        """
        fn make(n: Int): Unit -> Int =
          let xs = ["a" ++ "b", int_to_str n];
          ~{ xs.[1].length + (length xs); };
        ;
        pub fn main(): Unit =
          let f = make 123;
          println (to_str (f ()));
          let g = make 45;
          println "done";
        ;
      """,
        s"ArrayCaptures$level",
        expectedOutput = List("5", "done"),
        optLevel       = level
      )
    }

    test(s"a replacement can read the string it displaces at O$level") {
      runSanitizedProgram(
        """
        pub fn main(): Unit =
          let xs = ["Fe" ++ "de", int_to_str 7];
          xs.[0] = ^(xs.[0]);
          xs.[1] = xs.[1] ++ "x";
          xs.![1] = xs.![1] ++ "y";
          println xs.[0];
          println xs.[1];
        ;
      """,
        s"ArrayOldSlot$level",
        expectedOutput = List("Fede", "7xy"),
        optLevel       = level
      )
    }

    test(s"scope cleanup destroys the elements in index order at O$level") {
      runSanitizedProgram(
        """
        type Item = @metal:repr[mem=heap, free=drop_item] { tag: Int };
        fn drop_item(item: Item): Unit = println ("drop " ++ (to_str item.tag));;
        pub fn main(): Unit =
          let xs = array_init 3 { i -> Item i };
          println (to_str xs.[1].tag);
        ;
      """,
        s"ArrayDropOrder$level",
        expectedOutput = List("1", "drop 0", "drop 1", "drop 2"),
        optLevel       = level
      )
    }

    // Each program keeps one result contract, because slots of one function type share it.
    for (kind, result, output) <- List(
        ("owned", "int_to_str (n + 1)", List("2", "8")),
        ("static", "\"text\"", List("text", "text"))
      )
    do
      test(s"calls through a slot handle $kind string results at O$level") {
        runSanitizedProgram(
          s"""
          fn first(n: Int): String = $result;;
          fn second(n: Int): String = $result;;
          pub fn main(): Unit =
            let fs = [first];
            fs.[0] = second;
            println (fs.[0] 1);
            let f = fs.[0];
            println (f 7);
          ;
        """,
          s"ArrayCall$kind$level",
          expectedOutput = output,
          optLevel       = level
        )
      }

  for
    level <- List(0, 3)
    (kind, replace) <- List(
      "checked" -> "xs.[0] = make 2;",
      "unchecked" -> "xs.![0] = make 2;"
    )
  do
    test(s"$kind replacement destroys displaced and final elements in order at O$level") {
      runSanitizedProgram(
        s"""
        type Item = @metal:repr[mem=heap, free=drop_item] { tag: Int };
        fn drop_item(item: Item): Unit = println ("drop " ++ (to_str item.tag));;
        fn make(n: Int): Item = println ("make " ++ (to_str n)); Item n;;
        pub fn main(): Unit =
          let xs = [make 1];
          $replace
          println (to_str xs.[0].tag);
        ;
      """,
        s"ArrayDrop$kind$level",
        expectedOutput = List("make 1", "make 2", "drop 1", "2", "drop 2"),
        optLevel       = level
      )
    }

  for level <- List(0, 1, 3) do
    test(s"a module binding can read an array initialized before it at O$level") {
      runSanitizedProgram(
        """
        let xs = ["a", "b"];
        let ys = xs;
        let count = length ys;
        pub fn main(): Unit =
          println ys.[1];
          println (to_str count);
        ;
      """,
        s"ArrayModuleOrder$level",
        expectedOutput = List("b", "2"),
        optLevel       = level
      )
    }

  for level <- List(0, 3) do
    test(s"array slots can share functions without captures at O$level") {
      runSanitizedProgram(
        """
      fn inc(x: Int): Int = x + 1;;
      fn adder(n: Int): Int -> Int = ~{ x: Int -> x + n; };;
      pub fn main(): Unit =
        let plain: Array (Int -> Int) = array_new 2 inc;
        let fresh = array_init 2 adder;
        let f = plain.[1];
        let g = fresh.[1];
        println (to_str (f 1 + g 5));
      ;
    """,
        s"ArraySharedFunctions$level",
        expectedOutput = List("8"),
        optLevel       = level
      )
    }

  test("the old element's cleanup observes the new slot through a global") {
    runSanitizedProgram(
      """
      type Item = @metal:repr[mem=heap, free=observe] { tag: Int };
      let items = [Item 1];
      fn observe(item: Item): Unit = println (to_str items.[0].tag);;
      pub fn main(): Unit = items.[0] = Item 2;;
    """,
      "ArrayInstalled",
      expectedOutput = List("2"),
      optLevel       = 3
    )
  }
