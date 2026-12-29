package mml.mmlclib.semantic

import mml.mmlclib.ast.Term

/** One term object in the module. Another term with the same content is a different one. */
private[semantic] final class TermIdentity(val term: Term) derives CanEqual:
  override def hashCode(): Int = System.identityHashCode(term)

  override def equals(other: Any): Boolean = other match
    case that: TermIdentity => term eq that.term
    case _ => false
