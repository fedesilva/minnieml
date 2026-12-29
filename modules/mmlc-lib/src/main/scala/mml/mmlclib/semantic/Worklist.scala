package mml.mmlclib.semantic

import scala.collection.immutable.SortedMap

/** Items to compute, highest position first. An item that another one needs is placed above it, so
  * that it is ready before the other one is computed.
  *
  * @param positions
  *   The place of every item found so far, including those already computed.
  */
private[semantic] case class Worklist[K] private (
  queue:     SortedMap[Int, K],
  positions: Map[K, Int],
  highest:   Int
):
  /** Places items above all others. */
  private def first(needed: Set[K]): Worklist[K] =
    needed.foldLeft(this) { (list, item) =>
      val position = list.highest + 1
      Worklist(
        list.queue -- list.positions.get(item) + (position -> item),
        list.positions.updated(item, position),
        position
      )
    }

  /** Adds items again, each one at its own place. */
  private def again(items: Set[K]): Worklist[K] =
    copy(queue = queue ++ items.flatMap(item => positions.get(item).map(_ -> item)))

  private def next: Option[(K, Worklist[K])] =
    queue.lastOption.map((position, item) => item -> copy(queue = queue - position))

  /** True for an item that has a place and is not in the queue: it waits for others, or is done. */
  private def isStarted(item: K): Boolean = positions.get(item).exists(!queue.contains(_))

private[semantic] object Worklist:

  /** Computes results that can depend on each other, for the given items and all that they need. An
    * item starts without a result. Whatever uses a result is computed again when it changes, until
    * nothing changes.
    *
    * The new result of an item is joined with the earlier one. This ends if a join keeps everything
    * from the earlier result and there is a limit to what a result can hold.
    *
    * @param known
    *   Complete results from before.
    * @param compute
    *   Gives the result of an item, using the results found so far.
    * @param uses
    *   The items whose results a computation used, or would use if they had one.
    */
  def complete[K, R](needed: Set[K], known: Map[K, R])(
    compute: (K, Map[K, R]) => R,
    uses:    R => Set[K],
    join:    (R, R) => R
  )(using CanEqual[R, R]): Map[K, R] =

    @scala.annotation.tailrec
    def rounds(list: Worklist[K], results: Map[K, R], users: Map[K, Set[K]]): Map[K, R] =
      list.next match

        case None => results

        case Some((item, rest)) =>
          val result = compute(item, results)
          val used   = uses(result)
          val readers = used.foldLeft(users) { (readers, other) =>
            readers.updated(other, readers.getOrElse(other, Set.empty) + item)
          }
          val missing = used.filterNot(other => results.contains(other) || rest.isStarted(other))
          val earlier = results.get(item)
          val joined  = earlier.fold(result)(join(_, result))

          // Without the missing results this one says little. It is computed again after them,
          // because it uses them, and each one adds its users to the queue when it is stored.
          if missing.nonEmpty then rounds(rest.first(missing), results, readers)
          else if earlier.contains(joined) then rounds(rest, results, readers)
          else
            val waiting = rest.again(readers.getOrElse(item, Set.empty))
            rounds(waiting, results.updated(item, joined), readers)

    rounds(Worklist(SortedMap.empty, Map.empty, 0).first(needed), known, Map.empty)
