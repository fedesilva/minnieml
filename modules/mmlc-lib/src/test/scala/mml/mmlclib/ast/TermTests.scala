package mml.mmlclib.ast

import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.util.prettyprint.ast.{prettyPrintTerm, printSourceOrigin}

class TermTests extends BaseEffFunSuite:

  private val span    = SrcSpan(SrcPoint(1, 1, 0), SrcPoint(1, 1, 0))
  private val intType = TypeRef(span, "Int")

  test("raw array operations show their own bounds mode, optional source and type information") {
    val source = "let a = [1]: Array Int; let b = a.[0]: Int; let c = a.![0]; " +
      "let d = a.[0] = 2; let e = a.![0] = 3;"
    parseNotFailed(source).map { module =>
      val nodes = module.members.collect { case b: Bnd => b.value.terms.head }
      val labels = List(
        "Sequence",
        "Indexed checked read",
        "Indexed unchecked read",
        "Indexed checked write",
        "Indexed unchecked write"
      )
      assertEquals(nodes.map(prettyPrintTerm(_, 0).linesIterator.next()), labels)
      nodes.zip(labels).foreach { (node, label) =>
        val printed = prettyPrintTerm(node, 0, showSourceSpans = true).linesIterator.next()
        assertEquals(printed, s"$label ${printSourceOrigin(node.source)}")
        assert(!prettyPrintTerm(node, 0).contains("typeAsc:"))
      }

      val types = nodes.take(2).map(prettyPrintTerm(_, 0, showTypes = true).linesIterator.toList)
      assertEquals(types.map(_(1)), List.fill(2)("  typeSpec: None"))
      assertEquals(
        types.map(_(2)),
        List("  typeAsc: Array TypeRef Int(unresolved)", "  typeAsc: TypeRef Int(unresolved)")
      )
    }
  }

  test("withTypeAsc updates supported terms and preserves synthetic markers") {
    val literal = LiteralInt(span, 1).withTypeAsc(intType)
    val invalid = InvalidExpression(SourceOrigin.Synth, Expr(SourceOrigin.Synth, Nil))
      .withTypeAsc(intType)
    val ctor = DataConstructor(SourceOrigin.Synth).withTypeAsc(intType)

    literal match
      case lit: LiteralInt => assertEquals(lit.typeAsc, Some(intType))
      case other => fail(s"Expected LiteralInt, got $other")

    invalid match
      case expr: InvalidExpression => assertEquals(expr.typeAsc, Some(intType))
      case other => fail(s"Expected InvalidExpression, got $other")

    assertEquals(ctor.typeAsc, None)
  }
