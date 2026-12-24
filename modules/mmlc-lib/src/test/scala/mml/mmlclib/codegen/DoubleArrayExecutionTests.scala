package mml.mmlclib.codegen

import mml.mmlclib.test.BaseEffFunSuite

class DoubleArrayExecutionTests extends BaseEffFunSuite:

  for optLevel <- List(0, 3) do
    test(s"DoubleArray checked and unchecked access preserves precision at O$optLevel"):
      runSanitizedProgram(
        """
          fn fill(values: DoubleArray, i: Int): Unit =
            if i < ar_double_len values then
              ar_double_set values i (int_to_double i * 0.5D);
              fill values (i + 1);
            else
              ();
            ;
          ;
          fn sum(values: DoubleArray, i: Int): Double =
            if i < ar_double_len values then
              unsafe_ar_double_get values i + sum values (i + 1);
            else
              0.0D;
            ;
          ;
          fn halves(size: Int): DoubleArray =
            let values = ar_double_new size;
            fill values 0;
            values;
          ;
          pub fn main(): Unit =
            let values = halves 5;
            println (to_str (ar_double_len values));
            println (to_str (sum values 0));

            // Neither value survives a round trip through Float.
            ar_double_set values 4 16777217.0D;
            println (to_str (unsafe_ar_double_get values 4));
            unsafe_ar_double_set values 2 16777219.0D;
            println (to_str (ar_double_get values 2));
            println (to_str (ar_double_get values 0));

            println (to_str (ar_double_len (ar_double_new 0)));
            println (to_str (ar_double_len (ar_double_new (-3))));
          ;
        """,
        s"DoubleArrayAccessO$optLevel",
        optLevel       = optLevel,
        expectedOutput = List("5", "5", "16777217", "16777219", "0", "0", "0")
      )
