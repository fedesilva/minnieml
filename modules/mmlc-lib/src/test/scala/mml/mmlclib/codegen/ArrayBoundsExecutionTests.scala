package mml.mmlclib.codegen

import cats.effect.IO
import cats.syntax.all.*
import mml.mmlclib.test.BaseEffFunSuite

import java.nio.file.Files

class ArrayBoundsExecutionTests extends BaseEffFunSuite:

  for
    (arrayType, value) <- List(
      ("Unit", "()"),
      ("Int", "1"),
      ("String", "^\"one\""),
      ("Float", "1.0"),
      ("Double", "1.0D")
    )
    (length, index) <- List((2, -1), (2, 2), (0, 0))
    (accessor, statement) <- List(
      "get" -> (if arrayType == "Unit" then s"values.[$index];"
                else s"println (to_str values.[$index]);"),
      "set" -> s"values.[$index] = $value;"
    )
  do
    test(s"checked $arrayType $accessor rejects index $index for length $length"):
      runFailingProgram(
        s"""
          pub fn main(): Unit =
            let values = array_init $length { i -> $value };
            $statement
          ;
        """,
        s"${arrayType}Bounds_${accessor}_${length}_$index",
        expectedCode  = 1,
        expectedError = s"Array index out of bounds: $index (length: $length)"
      )

  test("runtime checks are inlined with the default CPU selection") {
    val source = """
      pub fn main(args: Array String): Unit =
        let a = str_to_int args.[0];
        let b = str_to_int args.[1];
        println (to_str [10, 20, 30].[a / b]);
      ;
    """
    withSourceFixture(source, "InlineChecks.mml") { (path, config) =>
      for
        (_, _, optimized) <- compileWithOptimizedIr(path, config.copy(mode = CompilationMode.Exe))
        ir <- IO.blocking(Files.readString(optimized))
      yield
        assert(!ir.contains("@__mml_array_check"), ir)
        assert(!ir.contains("@__mml_int_divide"), ir)
    }
  }

  // The operands are nonnegative and the index is below the length. If LLVM could assume that the
  // arithmetic never overflows, it would infer a nonnegative index and remove the bounds check.
  for
    level <- List(0, 3)
    (name, index, validElement, operands) <- List(
      ("sum", "a + b", "30", List("2147483647", "2147483647")),
      ("product", "a * b", "20", List("65536", "49152"))
    )
  do
    test(s"an index from an overflowing $name fails its bounds check at O$level"):
      val source = s"""
        fn at(xs: Array Int, a: Int, b: Int): Int =
          let i = $index;
          if i < length xs then xs.[i];
          else -1;
          ;
        ;
        pub fn main(args: Array String): Unit =
          let a = str_to_int args.[0];
          let b = str_to_int args.[1];
          if a >= 0 and b >= 0 then println (to_str (at [10, 20, 30] a b));;
        ;
      """
      withCompiledProgram(source, s"IndexOverflow$name$level", _.copy(optLevel = level)):
        (binary, directory) =>
          for
            _ <- programExits(
              List(binary.toString, "1", "1"),
              directory,
              expectedCode   = 0,
              expectedOutput = List(validElement).some
            )
            _ <- programExits(
              binary.toString :: operands,
              directory,
              expectedCode  = 1,
              expectedError = "Array index out of bounds: -".some
            )
          yield ()
