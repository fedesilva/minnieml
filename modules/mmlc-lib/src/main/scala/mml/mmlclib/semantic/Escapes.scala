package mml.mmlclib.semantic

import mml.mmlclib.ast.Term

/** Storage that moves into other storage. Both are named by their owners. */
private[semantic] case class Move(owner: String, into: String) derives CanEqual

private[semantic] object Move:

  /** One move for each owner and destination. Moving storage into itself changes nothing. */
  def all(owners: Set[String], destinations: Set[String]): Set[Move] =
    for
      owner <- owners
      into <- destinations
      if owner != into
    yield Move(owner, into)

  /** The given names, and every owner that moves into one of them, also through other owners. */
  @scala.annotation.tailrec
  def sources(names: Set[String], moves: Set[Move]): Set[String] =
    val found = names ++ moves.collect { case Move(owner, into) if names(into) => owner }
    if found.size == names.size then names else sources(found, moves)

/** What can outlive the function that receives or creates it, in one module. Only a value that
  * moves can. Being returned, stored in an argument or a module value, and moving to native code
  * count. So does being stored in an array that a closure owns, even if the closure stays in the
  * function, because all closures of one lambda share a name for that array.
  *
  * @param parameters
  *   IDs of parameters. If only a function that a caller supplies decides, the parameter is left
  *   out. What such callers pass is listed instead: their own parameters here, and new values in
  *   `created`.
  * @param created
  *   The calls and lambdas that create the values.
  */
private[semantic] case class Escapes(parameters: Set[String], created: Set[TermIdentity]):
  def isCreatedBy(term: Term): Boolean = created(TermIdentity(term))
