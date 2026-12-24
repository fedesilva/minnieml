package mml.mmlclib.grammar

import mml.mmlclib.ast.*
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.util.prettyprint.ast.prettyPrintAst
import munit.*

class LiteralTests extends BaseEffFunSuite:

  for (syntax, typeName) <- List(
      "\"hello\"" -> "String",
      "1" -> "Int",
      "1.0" -> "Float",
      "1.0D" -> "Double",
      "true" -> "Bool",
      "()" -> "Unit"
    )
  do
    test(s"$typeName literal has correct typespec") {
      parseNotFailed(s"let a = $syntax;").map { m =>
        m.members.head match
          case bnd: Bnd =>
            bnd.value.terms.head.typeSpec match
              case Some(TypeRef(_, `typeName`, _, _)) =>
              case other =>
                fail(s"Expected `Some(TypeRef(\"$typeName\"))`, got $other\n${prettyPrintAst(bnd)}")
          case _ => fail("Expected a let")
      }
    }

  test("parses floats correctly") {
    parseNotFailed(
      """
        let a = 1.0;
      """
    ).map { m =>
      assert(m.members.size == 1)
      m.members.head
    }.map {
      case bnd: Bnd =>
        assert(
          clue(bnd.value.terms.size) == clue(1),
          s"Expected 1 term but got ${bnd.value.terms.size}: ${prettyPrintAst(bnd)}"
        )
        assert(bnd.value.terms.head.isInstanceOf[LiteralFloat])
      case _ => fail("Expected a binding")
    }
  }

  test("parses leading-dot float literals as a single float token") {
    parseNotFailed(
      """
        let x = .5;
      """
    ).map { m =>
      assert(m.members.size == 1)
      m.members.head
    }.map {
      case bnd: Bnd =>
        assert(
          clue(bnd.value.terms.size) == clue(1),
          s"Expected 1 term but got ${bnd.value.terms.size}: ${prettyPrintAst(bnd)}"
        )
        bnd.value.terms.head match
          case LiteralFloat(_, value) =>
            assertEqualsFloat(clue(value), clue(0.5f), clue(0.0001f))
          case other =>
            fail(s"Expected LiteralFloat, got: ${prettyPrintAst(other)}")
      case _ => fail("Expected a binding")
    }
  }

  test("parses leading-dot floats beside a dotted operator name") {
    parseNotFailed(
      """
        let x = .5 +. .25;
      """
    ).map { m =>
      assert(m.members.size == 1)
      m.members.head
    }.map {
      case bnd: Bnd =>
        assertEquals(clue(bnd.value.terms.size), clue(3))
        bnd.value.terms match
          case List(LiteralFloat(_, left), ref: Ref, LiteralFloat(_, right)) =>
            assertEqualsFloat(clue(left), clue(0.5f), clue(0.0001f))
            assertEquals(clue(ref.name), clue("+."))
            assertEqualsFloat(clue(right), clue(0.25f), clue(0.0001f))
          case _ =>
            fail(s"Expected [LiteralFloat, Ref(+.), LiteralFloat], got: ${prettyPrintAst(bnd)}")
      case _ => fail("Expected a binding")
    }
  }

  test("parses Double literals at full precision, with or without an integer part") {
    parseNotFailed(
      """
        let mass = 4.84143144246472090D;
        let step = .01D;
      """
    ).map { m =>
      m.members.collect { case bnd: Bnd => bnd.value.terms } match
        case List(List(LiteralDouble(_, mass)), List(LiteralDouble(_, step))) =>
          assertEquals(clue(mass), clue(4.84143144246472090))
          assertEquals(clue(step), clue(0.01))
        case _ =>
          fail(s"Expected one LiteralDouble per binding, got: ${prettyPrintAst(m)}")
    }
  }

  test("whitespace before D does not form a Double literal") {
    // `1.5 D` is the Float `1.5` followed by the name `D`, which is undefined.
    semVisibleState("let x = 1.5 D;").map { result =>
      assertEquals(result.errors.map(undefinedValueName), List("D"))
    }
  }

  test("a Double literal followed by whitespace and another argument stays a Double") {
    semNotFailed(
      """
        fn add(a: Double, b: Double): Double = a + b;;
        let sum = add 1.5D 2.5D;
      """
    )
  }
