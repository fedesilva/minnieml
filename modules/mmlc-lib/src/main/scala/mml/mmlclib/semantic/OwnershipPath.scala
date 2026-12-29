package mml.mmlclib.semantic

/** One step from a value to a part of it: a struct field or an array element. A field's ID is that
  * of its declaration. A field of a native struct has no declaration ID, so its name takes that
  * place. Element covers every index in one array.
  */
enum Projection derives CanEqual:
  case Field(id: String)
  case Element

/** How much storage a path covers at its last step. Exact names that position. Reachable adds
  * everything below it. Below covers only what lies below it, at an unknown position.
  */
enum Extent derives CanEqual:
  case Exact, Reachable, Below

/** Storage under one owner. The owner is usually a resolved binding. An analysis can also use its
  * own IDs, for example for native storage. The projections lead from the owner to a known
  * position, and the extent says how much storage the path covers there.
  */
case class OwnershipPath(
  ownerId:     String,
  projections: List[Projection],
  extent:      Extent = Extent.Exact
) derives CanEqual:

  /** True when the path names a known position, where Element stands for every index. */
  def isExact: Boolean = extent == Extent.Exact

  /** True when this path can be the given path or its descendant under the same owner. */
  def atOrBelow(other: OwnershipPath): Boolean =
    ownerId == other.ownerId && {
      val descends = projections.startsWith(other.projections)
      if !isExact then descends || other.projections.startsWith(projections)
      else if other.extent == Extent.Below then
        descends && projections.size > other.projections.size
      else descends
    }

  def overlaps(other: OwnershipPath): Boolean = atOrBelow(other) || other.atOrBelow(this)

  /** Shortens a path that goes through one field twice, as in a tree of nested structs. It then
    * ends before the second time and covers everything below that position.
    */
  def withoutRepeatedField: OwnershipPath =
    val repeated = projections.indices.find { i =>
      projections(i) != Projection.Element && projections.take(i).contains(projections(i))
    }
    repeated.fold(this)(i => copy(projections = projections.take(i)).below)

  /** Limits a path that goes through one field twice, because each round of a recursion can add
    * steps. The path then covers everything below the longest argument of the recursive call that
    * it starts with. An argument itself stays as it is. A path that starts with no argument ends
    * before the field repeats.
    */
  def cutAt(arguments: Set[OwnershipPath]): OwnershipPath =
    val limited = withoutRepeatedField
    if limited == this then this
    else
      arguments
        .filter(start => ownerId == start.ownerId && projections.startsWith(start.projections))
        .maxByOption(_.projections.size)
        .fold(limited)(start => if start.projections == projections then this else start.below)

  /** Continues this path with the steps of one that starts at a name for it. */
  def continuedBy(path: OwnershipPath): OwnershipPath =
    path.replacePrefix(OwnershipPath(path.ownerId, Nil), this)

  /** Adds one step. A step from an unknown position leads strictly below the last known one. */
  def project(step: Projection): OwnershipPath =
    if isExact then copy(projections = projections :+ step) else below

  /** Covers this storage and everything below it. */
  def reachable: OwnershipPath = if isExact then copy(extent = Extent.Reachable) else this

  /** Covers everything below the last known position. */
  def below: OwnershipPath = copy(extent = Extent.Below)

  /** Moves a path at or below prefix to a new root, retaining the steps after that prefix. When the
    * prefix is not exact, or this path is known only down to a position above it, the result covers
    * everything at or below the root.
    */
  def replacePrefix(prefix: OwnershipPath, root: OwnershipPath): OwnershipPath =
    val contained = prefix.isExact && projections.startsWith(prefix.projections)
    if !contained then root.reachable
    else
      val moved = projections.drop(prefix.projections.size).foldLeft(root)(_.project(_))
      extent match
        case Extent.Exact => moved
        case Extent.Reachable => moved.reachable
        case Extent.Below => moved.below
