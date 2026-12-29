package mml.mmlclib.semantic

import mml.mmlclib.test.BaseEffFunSuite

class WorklistTests extends BaseEffFunSuite:

  /** The items that one item uses, and what it finds by itself. */
  private case class Node(uses: Set[String], finds: Set[Int])

  /** What a node and all that it uses find. */
  private case class Found(numbers: Set[Int], uses: Set[String]) derives CanEqual

  private def complete(nodes: Map[String, Node], start: String, known: Map[String, Found]) =
    Worklist.complete[String, Found](Set(start), known)(
      (name, results) =>
        val node  = nodes(name)
        val below = node.uses.flatMap(results.get).flatMap(_.numbers)
        Found(node.finds ++ below, node.uses)
      ,
      _.uses,
      (a, b) => Found(a.numbers ++ b.numbers, a.uses ++ b.uses)
    )

  private def numbers(nodes: Map[String, Node], start: String): Map[String, Set[Int]] =
    complete(nodes, start, Map.empty).view.mapValues(_.numbers).toMap

  test("an item has the results of all that it uses") {
    val nodes = Map(
      "a" -> Node(Set("b", "c"), Set(1)),
      "b" -> Node(Set("c"), Set(2)),
      "c" -> Node(Set.empty, Set(3)),
      "unused" -> Node(Set.empty, Set(4))
    )
    assertEquals(numbers(nodes, "a"), Map("a" -> Set(1, 2, 3), "b" -> Set(2, 3), "c" -> Set(3)))
  }

  test("every item of a recursion has the results of the others") {
    val nodes = Map(
      "a" -> Node(Set("b"), Set(1)),
      "b" -> Node(Set("c", "a"), Set(2)),
      "c" -> Node(Set("b", "d"), Set(3)),
      "d" -> Node(Set("d"), Set(4))
    )
    val cycle = Set(1, 2, 3, 4)
    assertEquals(
      numbers(nodes, "a"),
      Map("a" -> cycle, "b" -> cycle, "c" -> cycle, "d" -> Set(4))
    )
  }

  /** One entry for each result that was kept for an item, true if all that it uses had a result. */
  private case class Computed(uses: Set[Int], complete: List[Boolean]) derives CanEqual

  // Each item uses all before it.
  test("an item is computed after all that it uses") {
    val results = Worklist.complete[Int, Computed](Set(40), Map.empty)(
      (item, results) =>
        val uses = (1 until item).toSet
        Computed(uses, List(uses.forall(results.contains)))
      ,
      _.uses,
      (a, b) => Computed(a.uses ++ b.uses, a.complete ++ b.complete)
    )
    val once = (1 to 40).map(_ -> List(true)).toMap
    assertEquals(results.view.mapValues(_.complete).toMap, once)
  }

  test("an earlier result is used and not computed again") {
    val nodes = Map("a" -> Node(Set("b"), Set(1)))
    val known = Map("b" -> Found(Set(9), Set("missing")))
    assertEquals(
      complete(nodes, "a", known),
      known + ("a" -> Found(Set(1, 9), Set("b")))
    )
  }

  // Without the join, the result would alternate between 1 and 2.
  test("a recursion whose result depends on its own earlier result ends") {
    val results = Worklist.complete[String, Found](Set("a"), Map.empty)(
      (_, results) =>
        val last = results.get("a").toSet.flatMap(_.numbers)
        Found(if last.contains(1) then Set(2) else Set(1), Set("a"))
      ,
      _.uses,
      (a, b) => Found(a.numbers ++ b.numbers, a.uses ++ b.uses)
    )
    assertEquals(results, Map("a" -> Found(Set(1, 2), Set("a"))))
  }
