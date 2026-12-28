package mml.mmlclib.semantic

import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.TypeQueries

/** Type equality follows aliases while preserving nominal declarations and rigid variable IDs. */
object TypeCompatibility:

  /** Function and tuple components use the same identity rule. Native primitives also support
    * programmatically constructed signatures whose leaves have no nominal declaration. Function
    * inputs must also agree on eager or by-name evaluation at every position.
    */
  def same(left: Type, right: Type, index: ResolvablesIndex): Boolean =
    (ProtocolRegistry.typeKey(left, index), ProtocolRegistry.typeKey(right, index)) match
      case (Right(a), Right(b)) => a == b
      case _ =>
        (TypeQueries.canonical(left, index), TypeQueries.canonical(right, index)) match
          case (Some(a: NativePrimitive), Some(b: NativePrimitive)) => a.llvmType == b.llvmType
          case (Some(a: TypeFn), Some(b: TypeFn)) if a.sameInputModes(b) =>
            sameChildren(a, b, index)
          case (Some(a: TypeTuple), Some(b: TypeTuple)) if a.elements.size == b.elements.size =>
            sameChildren(a, b, index)
          case (Some(a: TypeArray), Some(b: TypeArray)) => sameChildren(a, b, index)
          case (Some(a: TypeApplication), Some(b: TypeApplication)) if a.args.size == b.args.size =>
            sameChildren(a, b, index)
          case (Some(a: TypeVariable), Some(b: TypeVariable)) =>
            a.resolvedId.nonEmpty && a.resolvedId == b.resolvedId
          case _ => false

  private def sameChildren(left: Type, right: Type, index: ResolvablesIndex): Boolean =
    TypeTraversal
      .children(left)
      .zip(TypeTraversal.children(right))
      .forall { case (a, b) => same(a, b, index) }
