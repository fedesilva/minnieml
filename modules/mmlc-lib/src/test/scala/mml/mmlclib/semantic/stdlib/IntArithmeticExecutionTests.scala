package mml.mmlclib.semantic.stdlib

import cats.syntax.all.*
import mml.mmlclib.test.BaseEffFunSuite

class IntArithmeticExecutionTests extends BaseEffFunSuite:

  for optLevel <- List(0, 3) do
    test(s"Int arithmetic wraps for runtime operands at O$optLevel"):
      // LLVM cannot evaluate operands from the command line while compiling.
      val source = """
        pub fn main(args: Array String): Unit =
          let a = str_to_int args.[0];
          let b = str_to_int args.[1];
          println (to_str (a + b));
          println (to_str (a - b));
          println (to_str (a * b));
          println (to_str (-a));
          if (a + 1) < a then println "wrapped"; else println "larger";;
        ;
      """
      withCompiledProgram(source, s"IntWrapO$optLevel", _.copy(optLevel = optLevel)):
        (binary, directory) =>
          List(
            List("41", "1") -> List("42", "40", "41", "-41", "larger"),
            List("2147483647", "2") ->
              List("-2147483647", "2147483645", "-2", "-2147483647", "wrapped"),
            List("-2147483648", "1") ->
              List("-2147483647", "2147483647", "-2147483648", "-2147483648", "larger")
          ).traverse_ { (operands, output) =>
            programExits(
              binary.toString :: operands,
              directory,
              expectedCode   = 0,
              expectedOutput = output.some
            )
          }

    test(s"Int division, remainder and shifts have defined results at O$optLevel"):
      val source = """
        fn apply(f: Int -> Int -> Int, a: Int, b: Int): Int = f a b;;
        pub fn main(args: Array String): Unit =
          let a = str_to_int args.[1];
          let b = str_to_int args.[2];
          if str_eq args.[0] "/" then println (to_str (a / b));
          elif str_eq args.[0] "%" then println (to_str (a % b));
          elif str_eq args.[0] "<<" then println (to_str (a << b));
          elif str_eq args.[0] ">>" then println (to_str (a >> b));
          elif str_eq args.[0] "call" then println (to_str (apply { x: Int, y: Int -> x / y } a b));
          else
            println (to_str (1 << 33));
            println (to_str (1 << -1));
            println (to_str (-16 >> 34));
          ;
        ;
      """
      val results = List(
        ("/", "-7", "3", "-2"),
        ("%", "-7", "3", "-1"),
        ("%", "7", "-3", "1"),
        ("%", "-2147483648", "-1", "0"),
        ("<<", "3", "4", "48"),
        ("<<", "1", "33", "2"),
        ("<<", "1", "-1", "-2147483648"),
        ("<<", "-2147483648", "1", "0"),
        (">>", "-16", "2", "-4"),
        (">>", "-16", "34", "-4"),
        ("call", "9", "2", "4")
      ).map((operator, a, b, result) => (operator, a, b, List(result)))
      // Processors can mask a count themselves. LLVM computes these shifts, so they need the
      // mask in the runtime.
      val constants = ("constants", "0", "0", List("2", "-2147483648", "-4"))
      val panics = List(
        ("/", "7", "0", "division by zero"),
        ("/", "-2147483648", "-1", "division result out of range"),
        ("%", "7", "0", "remainder by zero"),
        ("call", "7", "0", "division by zero")
      )
      withCompiledProgram(source, s"IntDivideO$optLevel", _.copy(optLevel = optLevel)):
        (binary, directory) =>
          (constants :: results).traverse_ { (operator, a, b, output) =>
            programExits(
              List(binary.toString, operator, a, b),
              directory,
              expectedCode   = 0,
              expectedOutput = output.some
            )
          } >> panics.traverse_ { (operator, a, b, message) =>
            programExits(
              List(binary.toString, operator, a, b),
              directory,
              expectedCode  = 134,
              expectedError = s"panic: $message".some
            )
          }
