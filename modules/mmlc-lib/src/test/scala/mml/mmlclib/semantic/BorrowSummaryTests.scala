package mml.mmlclib.semantic

import mml.mmlclib.test.BaseEffFunSuite

class BorrowSummaryTests extends BaseEffFunSuite:

  private val slot = Projection.Element
  private val kids = Projection.Field("kids")
  private val tags = Projection.Field("tags")

  private def path(owner: String, steps: Projection*): OwnershipPath =
    OwnershipPath(owner, steps.toList)

  private def element(owner: String, steps: Projection*): BorrowSource =
    BorrowSource.Element(path(owner, steps*))

  private val owners = VisibleOwners(Set("a", "b"), Set("words", "table"))

  private def write(owner: String, steps: Projection*): Write = Write.Storage(path(owner, steps*))

  private def held(name: String): BorrowSource = BorrowSource.HeldBy(name, HeldPart.Elements)

  test("a write through the owner of a borrow is decided inside the function") {
    assertEquals(owners.coverage(element("a", slot), write("a", slot)), Coverage.Covered)
  }

  test("two parts of an input can be one array only if native code supplies it") {
    val borrow = element("a", kids, slot)
    val other  = write("a", tags)

    assertEquals(owners.coverage(borrow, other), Coverage.DependsOnCaller)
    assertEquals(Cause.ofWrite(borrow, other), Cause.FromNative("a"))
    assertEquals(
      owners.coverage(element("words", kids), write("words", tags)),
      Coverage.Separate
    )
    assertEquals(
      owners.coverage(element("local", kids), write("local", tags)),
      Coverage.Separate
    )
  }

  test("two inputs, or an input and a module value, can be the same storage for a caller") {
    assertEquals(owners.coverage(element("a", slot), write("b", slot)), Coverage.DependsOnCaller)
    assertEquals(
      owners.coverage(element("a", slot), write("words", slot)),
      Coverage.DependsOnCaller
    )
    assertEquals(
      owners.coverage(element("words", slot), write("a", slot)),
      Coverage.DependsOnCaller
    )
  }

  test("different module values and local arrays are separate storage") {
    assertEquals(owners.coverage(element("words", slot), write("table", slot)), Coverage.Separate)
    assertEquals(owners.coverage(element("local", slot), write("a", slot)), Coverage.Separate)
    assertEquals(owners.coverage(element("a", slot), write("local", slot)), Coverage.Separate)
  }

  test("only storage that a caller can name can end a borrow that an argument holds") {
    assertEquals(owners.coverage(held("a"), write("b", slot)), Coverage.DependsOnCaller)
    assertEquals(owners.coverage(held("a"), write("words", slot)), Coverage.DependsOnCaller)
    assertEquals(owners.coverage(held("a"), write("local", slot)), Coverage.Separate)
  }

  test("the result of an unknown call can be any storage, and borrow from it") {
    val result = OwnerNames.result(1)
    assertEquals(
      owners.coverage(element("local", slot), write(result, slot)),
      Coverage.DependsOnCaller
    )
    assertEquals(owners.coverage(held(result), write("local", slot)), Coverage.DependsOnCaller)
    assertEquals(owners.coverage(element(result, slot), write(result, slot)), Coverage.Covered)
  }

  test("numbers tell the local arrays of one condition apart") {
    val first  = OwnerNames.numbered("ys", 1)
    val second = OwnerNames.numbered("ys", 2)
    val anyOne = OwnerNames.ofAnyCall(second)

    assertEquals(owners.coverage(element(first, slot), write(first, slot)), Coverage.Covered)
    assertEquals(owners.coverage(element(first, slot), write(second, slot)), Coverage.Separate)
    assertEquals(owners.coverage(element(first, slot), write(anyOne, slot)), Coverage.Covered)
    assertEquals(owners.coverage(element("ys", slot), write(anyOne, slot)), Coverage.Separate)
  }

  test("local arrays in exactly the same places count as one") {
    val ys = (1 to 3).map(OwnerNames.numbered("ys", _)).toList
    val places = List(
      "borrow" -> path(ys(0), slot),
      "argument 0" -> path(ys(1), slot),
      "argument 0" -> path(ys(2), slot),
      "argument 0" -> path("a", slot)
    )
    val groups = groupLocalStorage(places, !owners.contains(_))
    assertEquals(groups.toSet, Set(Set(ys(0)), Set(ys(1), ys(2))))
  }

  test("a borrow keeps the writes that only a caller can decide") {
    val writes = Set(write("b", slot), write("local", slot), write("words", slot))
    val loan   = Loan(element("a", slot)).after(writes, owners)

    assertEquals(loan.ended, false)
    assertEquals(loan.undecided, Set(write("b", slot), write("words", slot)))
    assert(loan.after(Set(write("a", slot)), owners).ended)
  }

  test("a new name for a borrow answers only for later writes") {
    val loan  = Loan(element("a", slot)).after(Set(write("b", slot)), owners)
    val alias = loan.handedOver.map(_.after(Set(write("words", slot)), owners))

    assertEquals(alias.map(_.undecided), Some(Set(write("words", slot))))
    assertEquals(loan.after(Set(write("a", slot)), owners).handedOver, None)
  }

  test("a substitution replaces an input with every path, borrow and property of its argument") {
    val argument = BorrowValue(
      paths = Set(path("x"), path("y", kids)),
      loans = Set(Loan(element("z", slot))),
      facts = Set(Fact.FromSlot)
    )
    val names = Substitution(
      original =>
        if original.ownerId == "a" then argument.paths.map(_.continuedBy(original))
        else Set(original),
      name => Option.when(name == "a")(argument)
    )
    val value = names.value(
      BorrowValue(
        paths = Set(path("a", slot), path("words")),
        loans = Set(Loan(held("a"))),
        open  = Set(Fact.FromSlot -> "a", Fact.BorrowedStruct -> "a")
      )
    )

    assertEquals(value.paths, Set(path("x", slot), path("y", kids, slot), path("words")))
    assertEquals(value.loans, Set(Loan(element("z", slot))))
    assertEquals(value.facts, Set(Fact.FromSlot))
    assertEquals(value.open, Set.empty)
  }

  test("a path that enters a field twice is cut at the argument of the recursive call") {
    val argument = path("t", kids, slot)
    val written  = argument.continuedBy(path("t", kids, slot, tags))

    assertEquals(written, path("t", kids, slot, kids, slot, tags))
    assertEquals(written.cutAt(Set(path("t"), argument)), argument.below)
    assertEquals(written.cutAt(Set(written)), written)
    assertEquals(written.cutAt(Set(path("u"))), argument.below)
  }

  test("repeated rounds of a recursion over a tree reach a fixed set of writes") {
    val argument = path("t", kids, slot, kids, slot)
    def round(writes: Set[OwnershipPath]): Set[OwnershipPath] =
      writes ++ writes.map(argument.continuedBy(_).cutAt(Set(argument)))

    val second = round(Set(path("t", tags, slot)))
    assertEquals(second, Set(path("t", tags, slot), argument.below))
    assertEquals(round(second), second)
  }

  test("the cut keeps a sibling field outside the write") {
    val argument = path("t", kids, slot, kids, slot)
    assert(!path("t", kids, slot, tags, slot).atOrBelow(argument.below))
  }

  test("a path that enters a field twice can end before the second time") {
    assertEquals(
      path("t", kids, slot, kids, slot, tags).withoutRepeatedField,
      path("t", kids, slot).below
    )
    assertEquals(path("t", kids, slot, tags).withoutRepeatedField, path("t", kids, slot, tags))
  }
