package mml.mmlclib.parser

import fastparse.*
import mml.mmlclib.ast.*
import mml.mmlclib.lsp.{Diagnostics, Position, Range}
import mml.mmlclib.semantic.{ProtocolError, SemanticError}
import mml.mmlclib.test.BaseEffFunSuite

class NumericLiteralTests extends BaseEffFunSuite:

  /** Returns the terms of one expression. Fails if parsing fails or leaves any input unread. */
  private def terms(source: String): List[Term] =
    parse(source, exprP(SourceInfo(source))(using _)) match
      case Parsed.Success(expr, end) =>
        assertEquals(end, source.length)
        expr.terms
      case failure: Parsed.Failure => fail(failure.msg)

  test("end of input terminates each numeric literal"):
    assertMatches(terms("42")):
      case List(LiteralInt(_, 42L)) => true
    assertMatches(terms(".5")):
      case List(LiteralFloat(_, 0.5f)) => true
    assertMatches(terms("1.5")):
      case List(LiteralFloat(_, 1.5f)) => true
    assertMatches(terms("1.5D")):
      case List(LiteralDouble(_, 1.5)) => true

  test("adjacent operators separate numeric operands"):
    List("+", ".+").foreach: operator =>
      assertMatches(terms(s"1${operator}2")):
        case List(LiteralInt(_, 1L), op: Ref, LiteralInt(_, 2L)) => op.name == operator

    assertMatches(terms("1.5D+2.0D")):
      case List(LiteralDouble(_, 1.5), op: Ref, LiteralDouble(_, 2.0)) => op.name == "+"

  test("a closing parenthesis ends a Double"):
    terms("(1.5D)") match
      case List(group: TermGroup) =>
        assertMatches(group.inner.terms):
          case List(LiteralDouble(_, 1.5)) => true
      case other => fail(s"Expected a grouped Double, found $other")

  test("whitespace separates a Float from a name"):
    assertMatches(terms("1.5 Dx")):
      case List(LiteralFloat(_, 1.5f), ref: Ref) => ref.name == "Dx"

  /** Checks the selection diagnostic at the source's only `+` and returns the other errors. The `+`
    * must be on the first line.
    */
  private def assertPlusDiagnosticAndReturnOperandErrors(
    source: String,
    errors: List[SemanticError]
  ): List[SemanticError] =
    val (operators, operands) = errors.partition:
      case SemanticError.ProtocolErrorFound(_: ProtocolError.InsufficientTypeInformation, _) => true
      case _ => false

    val plus = source.indexOf('+')
    assertEquals(
      operators.flatMap(Diagnostics.fromErrorAll).map(_.range),
      List(Range(Position(0, plus), Position(0, plus + 1)))
    )
    operands

  List("1x+2" -> 1, "1x+1x" -> 2).foreach: (expression, count) =>
    test(s"the editor distinguishes malformed operands from operator selection in $expression"):
      val source = s"let bad = $expression;"
      val ranges = "1x".r
        .findAllMatchIn(source)
        .map(token => Range(Position(0, token.start), Position(0, token.end)))
        .toList

      semVisibleState(source).map: result =>
        val operands    = assertPlusDiagnosticAndReturnOperandErrors(source, result.errors)
        val diagnostics = operands.flatMap(Diagnostics.fromErrorAll)
        assertEquals(
          diagnostics.map(_.message),
          List.fill(count)("Parsing error: Invalid numeric literal")
        )
        assertEquals(diagnostics.map(_.range), ranges)

  /** Checks the reason, spelling and span of the error at the first occurrence of `token`. */
  private def assertLiteralError(
    source: String,
    error:  SemanticError,
    token:  String,
    reason: SyntaxError = SyntaxError.InvalidNumericLiteral
  ): Unit =
    val info  = SourceInfo(source)
    val start = source.indexOf(token)
    val span  = SrcSpan(info.pointAt(start), info.pointAt(start + token.length))

    error match
      case SemanticError.ParseTermErrorFound(problem, _) =>
        assertEquals(problem.reason, reason)
        assertEquals(problem.failedCode, Some(token))
        assertEquals(problem.spanOpt, Some(span))
      case other => fail(s"Expected an error on $token, found $other")

  private def assertFollowingBinding(module: Module): Unit =
    val after = module.members.collect:
      case b: Bnd if b.name == "after" => b.value.terms

    assertMatches(after):
      case List(List(LiteralDouble(_, 1.5))) => true

  private val malformed =
    List("1.5Dx", "1.5x", "1coco", "1.5Dcoco", ".5D_", "1.5D2", "3D", "1.5d", "2147483649x")

  malformed.foreach: token =>
    test(s"$token produces one error over the entire token and preserves the next binding"):
      val source = s"let bad = $token;\nlet after = 1.5D;"

      semVisibleState(source).map: result =>
        assertEquals(result.errors.size, 1)
        assertLiteralError(source, result.errors.head, token)
        assertFollowingBinding(result.module)

  test("a malformed number and a missing type have independent source locations"):
    val source = "let bad = 1x:;"
    val point  = SourceInfo(source).pointAt(source.indexOf(';'))

    semVisibleState(source).map: result =>
      result.errors match
        case List(literal, SemanticError.ParseTypeErrorFound(missing, _)) =>
          assertLiteralError(source, literal, "1x")
          assertEquals(missing.reason, SyntaxError.ExpectedType)
          assertEquals(missing.spanOpt, Some(SrcSpan(point, point)))
        case other => fail(s"Expected literal and type errors, found $other")

  test("a malformed number preserves a reference to an undefined type"):
    val source = "let bad = 1x: Missing;"

    semVisibleState(source).map: result =>
      result.errors match
        case List(literal, missing) =>
          assertLiteralError(source, literal, "1x")
          assertEquals(undefinedTypeName(missing), "Missing")
        case other => fail(s"Expected literal and undefined type errors, found $other")

  test("an oversized integer ends before the operator and the next malformed number"):
    val source = "let bad = 2147483649+1x; let after = 1.5D;"

    semVisibleState(source).map: result =>
      assertPlusDiagnosticAndReturnOperandErrors(source, result.errors) match
        case List(first, second) =>
          assertLiteralError(source, first, "2147483649", SyntaxError.IntegerMagnitudeTooLarge)
          assertLiteralError(source, second, "1x")
        case other => fail(s"Expected two numeric errors, found $other")

      assertFollowingBinding(result.module)
