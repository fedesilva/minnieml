package mml.mmlclib.codegen

import cats.effect.{IO, Resource}
import cats.syntax.all.*
import mml.mmlclib.compiler.CompilerConfig
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.util.error.print.diagnosticMessage

import java.nio.charset.StandardCharsets.UTF_8
import java.nio.file.{Files, Path}
import scala.jdk.CollectionConverters.*

class RuntimeTests extends BaseEffFunSuite:

  private def withDirectory(use: Path => IO[Unit]): IO[Unit] =
    IO.blocking(Files.createTempDirectory("mml-int32-"))
      .bracket(use) { directory =>
        Resource.fromAutoCloseable(IO.blocking(Files.walk(directory))).use { paths =>
          IO.blocking(paths.iterator().asScala.toList.reverse.foreach(Files.deleteIfExists)).void
        }
      }

  private def targetAt(directory: Path, config: CompilerConfig): IO[(String, ClangTarget)] =
    for
      triple <- LlvmToolchain.queryLocalTriple.map(_.getOrElse(fail("Missing target")))
      target <- ClangTarget
        .resolve(directory, LlvmToolchain.clangFlags(config, triple))
        .map(_.fold(error => fail(diagnosticMessage(error)), identity))
    yield (triple, target)

  private def runSanitizedRuntime(
    driver:        String,
    expectedCode:  Int            = 0,
    expectedError: Option[String] = None
  ): IO[Unit] =
    withDirectory { directory =>
      for
        pair <- targetAt(directory, CompilerConfig.default)
        (_, target) = pair
        runtime <- Resource
          .fromAutoCloseable(
            IO.blocking(getClass.getClassLoader.getResourceAsStream("mml_runtime.c"))
          )
          .use(stream => IO.blocking(new String(stream.readAllBytes(), UTF_8)))
        path <- IO.blocking(
          Files.writeString(directory.resolve("runtime-test.c"), runtime + driver)
        )
        _ <- commandNotFailed(
          List(
            target.executable.toString,
            "-std=c17",
            "-O2",
            "-fsanitize=address,undefined",
            "-fno-sanitize-recover=all",
            path.toString,
            "-o",
            directory.resolve("runtime-test").toString
          ),
          directory
        )
        _ <- programExits(
          List(directory.resolve("runtime-test").toString),
          directory,
          expectedCode  = expectedCode,
          expectedError = expectedError
        )
      yield ()
    }

  private def runSanitizedProgram(
    source:         String,
    name:           String,
    expectedOutput: List[String],
    optLevel:       Int = 3
  ): IO[Unit] =
    withDirectory { directory =>
      val binary = directory.resolve("program")
      val config = CompilerConfig.default.copy(
        mode       = CompilationMode.Exe,
        outputDir  = directory,
        outputName = binary.toString.some,
        asan       = true,
        optLevel   = optLevel
      )
      for
        ir <- compileAndGenerate(source, name, config)
        pair <- targetAt(directory, config)
        (triple, target) = pair
        path <- IO.blocking(Files.writeString(directory.resolve(s"$name.ll"), ir))
        _ <- commandNotFailed(List("llvm-as", path.toString, "-o", "/dev/null"), directory)
        result <- LlvmToolchain.compile(path, config, triple.some, target)
        _ = assertEquals(result._1, Right(0))
        _ <- programExits(
          List("env", "ASAN_OPTIONS=detect_leaks=1:halt_on_error=1", binary.toString),
          directory,
          expectedCode   = 0,
          expectedOutput = expectedOutput.some
        )
      yield ()
    }

  test("argument conversion owns copies of user arguments and omits argv zero") {
    val driver = """
      #include <assert.h>

      int main(void) {
        char arg[] = "first";
        char *args[] = { "main", arg, "" };
        Array empty = mml_args_to_array(1, args);
        assert(empty.length == 0 && empty.data == NULL);
        Array values = mml_args_to_array(3, args);
        arg[0] = 'x';
        String *strings = values.data;
        assert(values.length == 2);
        assert(str_eq(strings[0], (String){5, "first"}));
        assert(strings[1].length == 0);
        __free_String(strings[0]);
        __free_String(strings[1]);
        free(strings);
        return 0;
      }
    """
    runSanitizedRuntime(driver)
  }

  for optimization <- List(0, 3) do
    test(s"Array String cleanup after replacing zero, some or all elements at O$optimization") {
      val source = """
        fn unchanged(size: Int): Int =
          let array = array_init size { i -> ^"" };
          length array;
        ;
        fn replace_one(): Unit =
          let array = array_init 3 { i -> ^"" };
          array.[1] = (int_to_str 42);
          let copied = ^array;
          println copied.[0];
          println copied.[1];
          println copied.[2];
        ;
        fn replace_all(): Unit =
          let array = array_init 2 { i -> ^"" };
          array.[0] = (int_to_str 7);
          array.[1] = (int_to_str 8);
          println array.[0];
          println array.[1];
        ;
        pub fn main(): Int =
          println (int_to_str (unchanged 0));
          println (int_to_str (unchanged 1));
          println (int_to_str (unchanged 3));
          replace_one ();
          replace_all ();
          0;
        ;
      """
      runSanitizedProgram(
        source,
        "StringArrayInitialization",
        List("0", "1", "3", "", "42", "", "7", "8"),
        optLevel = optimization
      )
    }

  test("buffered writers preserve exact bytes across capacity boundaries") {
    val driver = """
      #include <assert.h>

      static String text(char *s) { return (String){checked_length(strlen(s)), s}; }

      static void check_capacity(int32_t capacity) {
        int fd = open("buffer-output", O_RDWR | O_CREAT | O_TRUNC, 0600);
        assert(fd >= 0);
        Buffer output = mkBufferWithFdAndSize(fd, capacity);

        buffer_write(output, text("abcd"));
        buffer_write(output, text(""));
        buffer_write(output, (String){0, NULL});
        buffer_write(output, text("e"));
        buffer_write(output, text("fghijklmnop"));
        buffer_writeln(output, text("qrst"));
        buffer_writeln(output, text(""));
        buffer_writeln(output, (String){0, NULL});

        buffer_write_int(output, INT32_MIN);
        buffer_write_byte(output, ',');
        buffer_writeln_int(output, INT32_MAX);
        buffer_write_int(output, 0);
        buffer_writeln_int(output, -1);
        buffer_write_float(output, 1.25f);
        buffer_write_byte(output, ',');
        buffer_writeln_float(output, -2.5f);

        buffer_write(output, (String){3, "x\0y"});
        buffer_write_byte(output, 0);
        buffer_write_byte(output, -1);
        buffer_write_byte(output, 321);
        buffer_writeln(output, text("tail"));
        flush(output);
        __free_Buffer(output);

        const char expected[] =
          "abcdefghijklmnopqrst\n\n\n-2147483648,2147483647\n0-1\n"
          "1.25,-2.5\nx\0y\0\xff" "Atail\n";
        char actual[sizeof(expected)];
        assert(lseek(fd, 0, SEEK_SET) == 0);
        assert(read(fd, actual, sizeof(actual)) == (ssize_t)(sizeof(expected) - 1));
        assert(memcmp(actual, expected, sizeof(expected) - 1) == 0);
        assert(close(fd) == 0);
        assert(unlink("buffer-output") == 0);
      }

      int main(void) {
        buffer_write(NULL, text("ignored"));
        buffer_writeln(NULL, text("ignored"));
        buffer_write_byte(NULL, 65);
        buffer_write_int(NULL, INT32_MIN);
        buffer_writeln_int(NULL, INT32_MAX);
        buffer_write_float(NULL, 1.25f);
        buffer_writeln_float(NULL, -2.5f);

        // Each I/O fixture owns its descriptor and advances through an ordered byte stream.
        const int32_t capacities[] = {1, 4, 5, 11, 12, 32};
        for (size_t i = 0; i < sizeof(capacities) / sizeof(capacities[0]); ++i)
          check_capacity(capacities[i]);
        return 0;
      }
    """
    runSanitizedRuntime(driver)
  }

  test("compiled buffered writes preserve order with tiny buffers") {
    val source = """
      pub fn main(): Int =
        let output = mkBufferWithSize 1;
        buffer_write output "ABCDE";
        buffer_writeln output "FGH";
        buffer_write_int output (-2147483648);
        buffer_write_byte output 44;
        buffer_writeln_int output 2147483647;
        buffer_write_float output 1.25;
        buffer_write_byte output 44;
        buffer_writeln_float output (-2.5);
        buffer_write_byte output 321;
        buffer_writeln output "";
        flush output;
        let other = mkBufferWithSize 4;
        buffer_write other "ab";
        buffer_write other "cdefgh";
        buffer_writeln other "";
        flush other;
        0;
      ;
    """
    runSanitizedProgram(
      source,
      "BufferedWriteCapacity",
      List("ABCDEFGH", "-2147483648,2147483647", "1.25,-2.5", "A", "abcdefgh")
    )
  }

  test("grouped and locally bound lambda arguments execute with the same result") {
    val source = """
      fn add(a: Int, b: Int): Int = a + b;;
      fn grouped(): Int = { a: Int -> add ({ b: Int -> add b; } a 2); } 1 3;;
      fn local(): Int =
        { a: Int ->
          let inner = { b: Int -> add b; } a 2;
          add inner;
        } 1 3;
      ;
      pub fn main(): Int =
        println (int_to_str (grouped ()));
        println (int_to_str (local ()));
        0;
      ;
    """
    runSanitizedProgram(source, "GroupedLambdas", List("6", "6"))
  }

  test("grouped lambda applications evaluate arguments once in source order") {
    val source = """
      fn mark(value: Int): Int =
        println (int_to_str value);
        value;
      ;
      pub fn main(): Int =
        let full = (({ x: Int, y: Int ->
          println "full body";
          x + y;
        })) (mark 1) (mark 2);
        println (int_to_str full);
        let partial = ({ x: Int, y: Int ->
          println "partial body";
          x + y;
        }) (mark 10);
        println "partial created";
        println (int_to_str (partial (mark 20)));
        let returned = ({ x: Int ->
          println "outer body";
          { y: Int -> println "inner body"; x + y; };
        }) (mark 100) (mark 200);
        println (int_to_str returned);
        0;
      ;
    """
    runSanitizedProgram(
      source,
      "GroupedLambdaOrder",
      List(
        "1",
        "2",
        "full body",
        "3",
        "10",
        "partial created",
        "20",
        "partial body",
        "30",
        "100",
        "200",
        "outer body",
        "inner body",
        "300"
      )
    )
  }

  List(true, false).foreach { forward =>
    val order = if forward then "before" else "after"
    test(s"global literals referenced $order their declarations execute correctly"):
      val declarations = """
        let inferred = 30;
        let annotated: Int = 30;
        let int32: Int32 = 30;
        let term = 30: Int32;
        let flag = true;
        let message = "hello";
        let fraction = 1.5;
      """
      val main         = """
        pub fn main(): Int =
          let boolean = if flag then 0; else 1;;
          boolean +
          check (inferred == 30) + check (annotated == 30) +
          check (int32 == 30) + check (term == 30) +
          check (str_eq (int_to_str inferred) "30") +
          check (str_eq message "hello") + check (fraction == 1.5);
        ;
      """
      val check        = "fn check(ok: Bool): Int = if ok then 0; else 1;;;"
      val source =
        if forward then s"$check\n$main\n$declarations"
        else s"$check\n$declarations\n$main"

      withDirectory { directory =>
        val binary = directory.resolve("program")
        val config = CompilerConfig.default.copy(
          mode       = CompilationMode.Exe,
          outputDir  = directory,
          outputName = binary.toString.some,
          asan       = true
        )
        for
          ir <- compileAndGenerate(source, "GlobalLiterals", config)
          pair <- targetAt(directory, config)
          (triple, target) = pair
          path <- IO.blocking(Files.writeString(directory.resolve("GlobalLiterals.ll"), ir))
          _ <- commandNotFailed(List("llvm-as", path.toString, "-o", "/dev/null"), directory)
          result <- LlvmToolchain.compile(path, config, triple.some, target)
          _ = assertEquals(result._1, Right(0))
          _ <- programExits(List(binary.toString), directory, expectedCode = 0)
        yield ()
      }
  }

  test("Array Int fill initializes every element and accepts empty arrays") {
    val source = """
      fn check(ok: Bool): Int = if ok then 0; else 1;;;
      fn fill(arr: Array Int, value: Int): Unit =
        fn loop(i: Int): Unit =
          if i < length arr then
            arr.[i] = value;
            loop (i + 1);
          ;
        ;
        loop 0;
      ;
      fn all_equal(arr: Array Int, value: Int, i: Int): Bool =
        if i < length arr then
          arr.[i] == value and all_equal arr value (i + 1);
        else
          true;
        ;
      ;
      pub fn main(): Int =
        let empty = array_init 0 { i -> 0 };
        let single = array_init 1 { i -> 0 };
        let many = array_init 17 { i -> 0 };
        fill empty 123456789;
        fill single 2147483647;
        fill many 123456789;
        let initial = check (length empty == 0) +
          check (single.[0] == 2147483647) +
          check (all_equal many 123456789 0);
        fill many 0;
        let zero = check (all_equal many 0 0);
        fill many (-2147483648);
        let minimum = check (all_equal many (-2147483648) 0);
        fill many 2147483647;
        initial + zero + minimum + check (all_equal many 2147483647 0) +
          check (length many == 17);
      ;
    """
    withDirectory { directory =>
      val binary = directory.resolve("program")
      val config = CompilerConfig.default.copy(
        mode       = CompilationMode.Exe,
        outputDir  = directory,
        outputName = binary.toString.some,
        asan       = true
      )
      for
        ir <- compileAndGenerate(source, "ArrayFill", config)
        pair <- targetAt(directory, config)
        (triple, target) = pair
        path <- IO.blocking(Files.writeString(directory.resolve("ArrayFill.ll"), ir))
        _ <- commandNotFailed(List("llvm-as", path.toString, "-o", "/dev/null"), directory)
        result <- LlvmToolchain.compile(path, config, triple.some, target)
        _ = assertEquals(result._1, Right(0))
        _ <- programExits(List(binary.toString), directory, expectedCode = 0)
      yield ()
    }
  }

  test("Int32 literal boundaries and explicit widening execute correctly") {
    val source = """
      fn check(ok: Bool): Int = if ok then 0; else 1;;;
      fn convert(n: Int): Int = float_to_int (int_to_float n);;
      fn min64(): Int64 = @metal:tpl["add i64 0, -9223372036854775808"];;
      fn clone_array(a: Array Int): Array Int = ^a;;
      fn at(a: Array Int, i: Int): Int = a.[i];;
      let greeting = "global";
      pub fn main(args: Array String): Int =
        let local = "local";
        let min = -2147483648;
        let max = 2147483647;
        let arr = array_init 2 { i -> 0 };
        arr.[0] = min;
        arr.[1] = max;
        let copied = clone_array arr;
        arr.[0] = 0;
        let get = at copied;
        let capture = ~{ x: Int -> x + min };
        check (str_eq (int_to_str min) "-2147483648") +
        check (str_eq (int_to_str max) "2147483647") +
        check (str_to_int "-2147483648" == min) +
        check (str_to_int "+2147483647" == max) +
        check ((max - 1) + 1 == max) + check (min - 1 == max) +
        check (convert (0 - 12345) == (0 - 12345)) +
        check (get 0 == min and get 1 == max) +
        check (capture 0 == min) + check (length arr == 2) +
        check (greeting.length == 6) + check (local.length == 5) +
        check (length args == 1 and str_eq args.[0] "argument") +
        check (str_eq (int64_to_str (int_to_int64 min)) "-2147483648") +
        check (str_eq (int64_to_str (min64 ())) "-9223372036854775808");
      ;
    """
    withDirectory { directory =>
      val config = CompilerConfig.default.copy(
        mode       = CompilationMode.Exe,
        outputDir  = directory,
        outputName = directory.resolve("program").toString.some,
        asan       = true
      )
      for
        ir <- compileAndGenerate(source, "Int32", config)
        pair <- targetAt(directory, config)
        (triple, target) = pair
        path <- IO.blocking {
          val runtimeDirectory = directory.resolve(s"out/$triple")
          Files.createDirectories(runtimeDirectory)
          Files.writeString(runtimeDirectory.resolve("mml_runtime.c"), "#error stale runtime\n")
          Files.writeString(directory.resolve("Int32.ll"), ir)
        }
        result <- LlvmToolchain.compile(
          path,
          config.copy(mode = CompilationMode.Library, outputName = none),
          triple.some,
          target
        )
        _ = assertEquals(result._1, Right(0))
        _ <- commandNotFailed(
          List(
            target.executable.toString,
            "-fuse-ld=lld",
            "-fsanitize=address,undefined",
            directory.resolve("target/int32.o").toString,
            directory.resolve(s"target/mml_runtime-$triple.o").toString,
            "-lm",
            "-o",
            directory.resolve("program").toString
          ),
          directory
        )
        _ <- commandNotFailed(List(directory.resolve("program").toString, "argument"), directory)
      yield ()
    }
  }

  test("runtime Int32 layouts, parsing, formatting, RNG and narrowing pass sanitizers") {
    val driver = """
      #include <assert.h>
      #include <signal.h>
      #include <inttypes.h>
      static String text(char *s) { return (String){checked_length(strlen(s)), s}; }
      static void rejects(int mode) {
        pid_t child = fork();
        assert(child >= 0);
        if (child == 0) {
          if (mode == 0) str_to_int(text("2147483648"));
          if (mode == 1) str_to_int(text("-2147483649"));
          if (mode == 2) str_to_int(text("999999999999999999999999999"));
          if (mode == 3) checked_length((size_t)INT32_MAX + 1);
          if (mode == 4) concat((String){INT32_MAX, "x"}, text("x"));
          if (mode == 5) substring(text("x"), -1, 1);
          _exit(0);
        }
        int status;
        assert(waitpid(child, &status, 0) == child);
        assert(WIFSIGNALED(status) && WTERMSIG(status) == SIGABRT);
      }
      int main(void) {
        _Static_assert(sizeof(((String *)0)->length) == 4, "String length");
        _Static_assert(sizeof(((Array *)0)->length) == 4, "Array length");
        _Static_assert(sizeof(((RngImpl *)0)->state) == 8, "RNG state");
        _Static_assert(sizeof(((BufferImpl *)0)->capacity) == sizeof(size_t), "Allocation size");
        char formatted[32];
        assert(format_int64(formatted, sizeof(formatted), INT64_MIN) == 20);
        assert(memcmp(formatted, "-9223372036854775808", 20) == 0);
        const int32_t values[] = {INT32_MIN, -1000000000, -10, -1, 0, 1, 9, 10,
                                  99, 100, 999999999, 1000000000, INT32_MAX};
        Buffer output = mkBufferWithSize(128);
        for (size_t i = 0; i < sizeof(values) / sizeof(values[0]); ++i) {
          char expected[12];
          size_t length = (size_t)snprintf(expected, sizeof(expected), "%" PRId32, values[i]);
          assert(format_int32(formatted, length + 1, values[i]) == length);
          assert(memcmp(formatted, expected, length) == 0);
          assert(format_int32(formatted, length, values[i]) == 0);
          String result = int_to_str(values[i]);
          assert(str_eq(result, text(expected))); __free_String(result);
          output->length = 0;
          buffer_write_int(output, values[i]);
          assert(output->length == length);
          assert(memcmp(output->data, expected, length) == 0);
          output->length = 0;
          buffer_writeln_int(output, values[i]);
          assert(output->length == length + 1);
          assert(memcmp(output->data, expected, length) == 0);
          assert(output->data[length] == '\n');
        }
        output->length = 0;
        __free_Buffer(output);
        assert(format_int32(NULL, sizeof(formatted), 1) == 0);
        assert(format_int32(formatted, 0, 1) == 0);
        assert(str_to_int(text("-2147483648")) == INT32_MIN);
        assert(str_to_int(text("2147483647")) == INT32_MAX);
        int32_t *slots = __mml_array_allocate(2, sizeof(int32_t), _Alignof(int32_t));
        slots[0] = INT32_MIN;
        slots[1] = INT32_MAX;
        assert(slots[0] == INT32_MIN && slots[1] == INT32_MAX);
        free(slots);
        Rng rng = rng_new(INT32_MIN);
        for (int i = 0; i < 10000; ++i) {
          assert(rng_next(rng) >= 0);
          int32_t value = rng_between(rng, INT32_MIN, INT32_MAX);
          assert(value >= INT32_MIN && value < INT32_MAX);
          assert(rng_between(rng, -1, 0) == -1);
        }
        __free_Rng(rng);
        String slice = substring(text("abcd"), 1, INT32_MAX);
        assert(str_eq(slice, text("bcd"))); __free_String(slice);
        for (int mode = 0; mode < 6; ++mode) rejects(mode);
        return 0;
      }
    """
    runSanitizedRuntime(driver)
  }

  test("array allocation checks overflow before multiplying slot size by length") {
    runSanitizedRuntime(
      """
      int main(void) {
        __mml_array_allocate(2, UINT64_MAX, 8);
        return 0;
      }
    """,
      134,
      Some("panic: array allocation size overflow")
    )
  }
