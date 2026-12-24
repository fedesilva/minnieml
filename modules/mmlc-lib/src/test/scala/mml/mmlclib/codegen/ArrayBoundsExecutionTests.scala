package mml.mmlclib.codegen

import mml.mmlclib.test.BaseEffFunSuite

class ArrayBoundsExecutionTests extends BaseEffFunSuite:

  for
    (arrayType, prefix, value) <- List(
      ("IntArray", "ar_int", "1"),
      ("StringArray", "ar_str", "\"one\""),
      ("FloatArray", "ar_float", "1.0"),
      ("DoubleArray", "ar_double", "1.0D")
    )
    (length, index) <- List((2, -1), (2, 2), (0, 0))
    (accessor, statement) <- List(
      "get" -> s"println (to_str (${prefix}_get values ($index)));",
      "set" -> s"${prefix}_set values ($index) $value;"
    )
  do
    test(s"checked $arrayType $accessor rejects index $index for length $length"):
      runFailingProgram(
        s"""
          pub fn main(): Unit =
            let values = ${prefix}_new $length;
            $statement
          ;
        """,
        s"${arrayType}Bounds_${accessor}_${length}_$index",
        expectedCode  = 1,
        expectedError = s"$arrayType index out of bounds: $index (length: $length)"
      )

  test("checked access rejects missing storage even when the index is in range"):
    // A positive length keeps index zero in range so only the null check can fail.
    runFailingProgram(
      """
        pub fn main(): Unit =
          let empty = ar_int_new 0;
          let values = IntArray 1 empty.data;
          println (to_str (ar_int_get values 0));
        ;
      """,
      "ArrayMissingStorage",
      expectedCode  = 1,
      expectedError = "IntArray index out of bounds: 0 (length: 1)"
    )
