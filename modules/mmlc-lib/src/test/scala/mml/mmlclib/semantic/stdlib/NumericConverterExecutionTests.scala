package mml.mmlclib.semantic.stdlib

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
