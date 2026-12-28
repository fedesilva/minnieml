package mml.mmlclib.codegen

import mml.mmlclib.test.BaseEffFunSuite

class DoubleArrayExecutionTests extends BaseEffFunSuite:

  for optLevel <- List(0, 3) do
    test(s"Array Double checked and unchecked access preserves precision at O$optLevel"):
      runSanitizedProgram(
        """
          fn fill(values: Array Double, i: Int): Unit =
            if i < length values then
              values.[i] = (int_to_double i * 0.5D);
              fill values (i + 1);
            else
              ();
            ;
          ;
          fn sum(values: Array Double, i: Int): Double =
            if i < length values then
              values.![i] + sum values (i + 1);
            else
              0.0D;
            ;
          ;
          fn halves(size: Int): Array Double =
            let values = array_init size { i -> 0.0D };
            fill values 0;
            values;
          ;
          pub fn main(): Unit =
            let values = halves 5;
            println (to_str (length values));
            println (to_str (sum values 0));

            // Neither value survives a round trip through Float.
            values.[4] = 16777217.0D;
            println (to_str values.![4]);
            values.![2] = 16777219.0D;
            println (to_str values.[2]);
            println (to_str values.[0]);

            println (to_str (length (array_init 0 { i -> 0.0D })));
          ;
        """,
        s"DoubleArrayAccessO$optLevel",
        optLevel       = optLevel,
        expectedOutput = List("5", "5", "16777217", "16777219", "0", "0")
      )
