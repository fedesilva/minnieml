package mml.mmlclib.semantic

import cats.syntax.all.*
import mml.mmlclib.ast.Expr

/** An ownership error with the expression that it is about, whether or not it names the call that
  * causes it.
  */
private[semantic] object OwnershipProblem:
  def unapply(error: SemanticError): Option[(Expr, OwnershipError)] = error match
    case SemanticError.InvalidExpression(expr, ErrorFromCall(problem, _), _) =>
      (expr -> problem).some
    case SemanticError.InvalidExpression(expr, problem: OwnershipError, _) =>
      (expr -> problem).some
    case _ => none
