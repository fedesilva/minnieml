package mml.mmlclib.parser

import cats.syntax.all.*
import fastparse.*
import mml.mmlclib.ast.*

import MmlWhitespace.*

/** Parses an Int, Float or Double together with its suffix. The only valid suffix is `D` after
  * fractional digits.
  *
  * A malformed suffix or an integer magnitude above 2147483648 produces an expression with one
  * error spanning the token. The limit allows the minimum Int, `-2147483648`.
  */
private[parser] def numericLitP(info: SourceInfo)(using P[Any]): P[Term] =
  import fastparse.NoWhitespace.*

  def digits:   P[Unit] = P(CharsWhileIn("0-9", 1))
  def fraction: P[Unit] = P("." ~ digits)

  tokenP(info)((digits ~ fraction.? | fraction).! ~ wordTailP.!).map: token =>
    val (number, suffix) = token.value

    // The enclosing expression can carry a following type annotation. ParseTermError cannot.
    def invalid(reason: SyntaxError): Expr =
      val error = ParseTermError(token.location, reason, (number + suffix).some)
      Expr(error.source, List(error))

    (number.contains('.'), suffix) match

      case (true, "D") => LiteralDouble(token.location, number.toDouble)
      case (true, "") => LiteralFloat(token.location, number.toFloat)

      case (false, "") =>
        number.toLongOption.filter(_ <= 2147483648L) match
          case Some(value) => LiteralInt(token.location, value)
          case None => invalid(SyntaxError.IntegerMagnitudeTooLarge)

      case _ => invalid(SyntaxError.InvalidNumericLiteral)

/** Parses string literals enclosed in double quotes.
  *
  * Example:
  * {{{
  * "hola"
  * }}}
  */
private[parser] def litStringP(info: SourceInfo)(using P[Any]): P[LiteralString] =
  import fastparse.NoWhitespace.*
  tokenP(info)(P("\"" ~ CharsWhile(_ != '"', 0).! ~ "\""))
    .map(token => LiteralString(token.location, token.value))

/** Parses boolean literals.
  *
  * Examples:
  * {{{
  * true
  * false
  * }}}
  */
private[parser] def litBoolP(info: SourceInfo)(using P[Any]): P[LiteralBool] =
  P(tokenP(info)(("true" | "false").!) ~ pointP(info))
    .map { (token, _) =>
      LiteralBool(token.location, token.value.toBoolean)
    }

/** Parses the unit literal `()`. */
private[parser] def litUnitP(info: SourceInfo)(using P[Any]): P[LiteralUnit] =
  P(tokenP(info)(P("()")) ~ pointP(info)).map { case (token, _) =>
    LiteralUnit(token.location)
  }

/** Parses a block doc comment that attaches to the following declaration or parameter.
  *
  * Example:
  * {{{
  * /* Adds one to its input. */
  * fn inc(x: Int): Int =
  *   x + 1;
  * ;
  * }}}
  */
private[parser] def docCommentP[$: P](info: SourceInfo): P[Option[DocComment]] =
  import fastparse.NoWhitespace.*

  def comment: P[String] = P("/*" ~ commentBody ~ "*/")
  def commentBody: P[String] =
    P((comment | (!("*/") ~ AnyChar).!).rep).map(_.mkString.stripMargin('*'))

  tokenP(info)(comment.!).?.map {
    case Some(token) =>
      val clean = token.value.replaceAll("/\\*", "").replaceAll("\\*/", "").stripMargin('*').trim
      DocComment(token.location, clean).some
    case None => none
  }
