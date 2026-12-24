package mml.mmlclib.semantic.stdlib

import cats.syntax.all.*
import mml.mmlclib.test.BaseEffFunSuite

class NumericConverterExecutionTests extends BaseEffFunSuite:

  // `to_str` prints Float with `%g` and Double with `%.17g`: the widened Float `0.1` shows its
  // Float rounding, and the narrowed Double `0.1` prints as the Float `0.1`. Double to Int
  // truncates toward zero.
  for optLevel <- List(0, 3) do
    test(s"converters between Int, Float, and Double execute at O$optLevel"):
      runSanitizedProgram(
        """
          pub fn main(): Unit =
            println (to_str (int_to_double 3));
            println (to_str (int_to_double (-2147483648)));
            println (to_str (double_to_int 2.9D));
            println (to_str (double_to_int (-2.9D)));
            println (to_str (float_to_double 0.1));
            println (to_str (double_to_float 0.1D));
          ;
        """,
        s"NumericConvertersO$optLevel",
        optLevel       = optLevel,
        expectedOutput = List("3", "-2147483648", "2", "-2", "0.10000000149011612", "0.1")
      )

    // 2147483520.0 is the largest Float that fits in Int. The next Float is 2147483648.0.
    test(s"conversions truncate toward zero through both Int limits at O$optLevel"):
      runSanitizedProgram(
        """
          pub fn main(): Unit =
            println (to_str (float_to_int 2.9));
            println (to_str (float_to_int (-2.9)));
            println (to_str (float_to_int (-2147483648.0)));
            println (to_str (float_to_int 2147483520.0));
            println (to_str (double_to_int (-2147483648.5D)));
            println (to_str (double_to_int 2147483647.5D));
          ;
        """,
        s"IntLimitsO$optLevel",
        optLevel,
        List("2", "-2", "-2147483648", "2147483520", "-2147483648", "2147483647")
      )

    // The first Float below Int.MinValue is 256 lower. Double can represent the gap of one.
    for (precision, lower, upper) <- List(
        ("float", "-2147483904.0", "2147483648.0"),
        ("double", "-2147483649.0D", "2147483648.0D")
      )
    do
      val convert = s"${precision}_to_int"
      val fromInt = s"int_to_$precision"

      test(s"$convert checks constants and runtime quotients at O$optLevel"):
        val source = s"""
          pub fn main(args: StringArray): Unit =
            let count = ar_str_len args;
            if count == 0 then
              println (to_str ($convert ($lower)));
            else if count == 1 then
              println (to_str ($convert $upper));
            else
              let n = $fromInt (str_to_int (ar_str_get args 0));
              let d = $fromInt (str_to_int (ar_str_get args 1));
              println (to_str ($convert (n / d)));
            ;
            ;
          ;
        """
        withCompiledProgram(source, s"${precision}ToIntO$optLevel", _.copy(optLevel = optLevel)):
          (binary, directory) =>
            // Zero or one argument selects a constant. Two supply the numerator and denominator.
            val invalid = List(
              Nil,
              List("upper"),
              List("-2147483648", "-1"),
              List("0", "0"),
              List("1", "0"),
              List("-1", "0")
            )

            // Int.MaxValue rounds up in Float but remains exact in Double.
            val maximum = List(binary.toString, "2147483647", "1")
            val panic   = s"panic: $convert: integer out of range".some

            for
              _ <- programExits(
                List(binary.toString, "-5", "2"),
                directory,
                expectedCode   = 0,
                expectedOutput = List("-2").some
              )
              _ <-
                if precision == "float" then
                  programExits(maximum, directory, expectedCode = 134, expectedError = panic)
                else programExits(maximum, directory, 0, expectedOutput = List("2147483647").some)

              _ <- invalid.traverse_ : args =>
                programExits(
                  binary.toString :: args,
                  directory,
                  expectedCode  = 134,
                  expectedError = panic
                )
            yield ()
