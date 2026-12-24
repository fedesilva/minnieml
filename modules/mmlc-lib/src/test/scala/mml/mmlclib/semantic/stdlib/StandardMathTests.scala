package mml.mmlclib.semantic.stdlib

import mml.mmlclib.ast.*
import mml.mmlclib.semantic.{ProtocolError, ProtocolRegistry, SemanticError, TypeChecker}
import mml.mmlclib.test.BaseEffFunSuite

class StandardMathTests extends BaseEffFunSuite:

  for
    (typeName, suffix) <- List("Float" -> "", "Double" -> "D")
    function <- List("sqrt", "fabs")
  do
    test(s"FloatingPointMath $function on a $typeName selects the $typeName instance"):
      assertProtocolSelection(
        s"let result = $function 2.0$suffix;",
        "FloatingPointMath",
        typeName,
        function,
        paramTypes = List(typeName),
        returnType = typeName
      ).void

  test("FloatingPointMath has no Int instance"):
    val source = "let result = sqrt 2;"
    parseNotFailed(source).map { parsed =>
      val initial = prepareForTypeChecking(source, parsed)
      assertEquals(initial.errors, Vector.empty)
      val checked = TypeChecker.rewriteModule(initial)

      val index = checked.module.resolvables
      val floatingPointMath = checked.module.members
        .collectFirst {
          case protocol: Protocol if protocol.name == "FloatingPointMath" => protocol
        }
        .getOrElse(fail("Expected the injected FloatingPointMath protocol"))

      checked.visibleErrors match

        case Vector(
              SemanticError.ProtocolErrorFound(
                ProtocolError.MissingInstance(_, protocol, concreteType, _),
                _
              )
            ) =>
          assertEquals(protocol.id, floatingPointMath.id)
          assertEquals(
            ProtocolRegistry.typeKey(concreteType, index),
            ProtocolRegistry.typeKey(typeReference("Int", index), index)
          )

        case other => fail(s"Expected the missing FloatingPointMath Int instance, got $other")
    }

  // `to_str` prints Float with `%g` and Double with `%.17g`, so the Double square root shows its
  // full precision.
  for optLevel <- List(0, 3) do
    test(s"FloatingPointMath sqrt and fabs execute directly and as function values at O$optLevel"):
      runSanitizedProgram(
        """
          pub fn main(): Unit =
            println (to_str (sqrt 2.0));
            println (to_str (sqrt 2.0D));
            println (to_str (fabs (-1.5)));
            println (to_str (fabs (-1.5D)));
            println (to_str (fabs 0.25D));
            let root = sqrt;
            let absolute = fabs;
            println (to_str (root 9.0D));
            println (to_str (absolute (-2.5)));
          ;
        """,
        s"StandardMathO$optLevel",
        optLevel       = optLevel,
        expectedOutput = List("1.41421", "1.4142135623730951", "1.5", "1.5", "0.25", "3", "2.5")
      )
