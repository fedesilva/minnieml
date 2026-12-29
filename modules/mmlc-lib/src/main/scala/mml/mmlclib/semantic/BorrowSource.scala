package mml.mmlclib.semantic

import cats.syntax.all.*

/** Names for owners and values that have no declaration of their own. Every other owner is named by
  * its binding ID.
  */
private[semantic] object OwnerNames:

  /** Storage owned by native code. Two calls can return the same array, so all native results share
    * this owner.
    */
  val native: String = "::native"

  /** The function in a parameter of function type, in a check without a caller, when the module
    * supplies functions for that parameter. The calls that supply one check what depends on it.
    */
  val suppliedByCallers: String = "::callers"

  /** The destination of whatever outlives the function without being in its result or an input:
    * what moves to a module value or to native code, and new storage that the function lets go.
    */
  val outside: String = "::outside"

  private val resultMark     = "::result:"
  private val newMark        = "::new:"
  private val argumentMark   = "::argument"
  private val unnamedMark    = "::unnamed:"
  private val capturedMark   = "::captured:"
  private val expressionMark = "::expression:"
  private val contentsMark   = "::contents:"
  private val numberMark     = "::#"
  private val anyNumber      = "*"

  /** The result of an unknown call, by the number of its call expression. */
  def result(call: Int): String = s"$resultMark$call"

  def isResult(name: String): Boolean = name.startsWith(resultMark)

  /** Keeps a result apart from the results of other calls to the same function. The calls lead from
    * the current function to the one that names the result.
    */
  def resultThrough(calls: List[Int], name: String): String =
    resultMark + (calls.map(_.toString) :+ name.stripPrefix(resultMark)).mkString("/")

  /** New storage that a known function returns, by the result that it replaces. */
  def newStorage(result: String): String = newMark + result.stripPrefix(resultMark)

  /** Local storage of a caller, as named inside the summary of one call. */
  def argument(number: Int): String = numbered(argumentMark, number)

  def isArgument(name: String): Boolean = name.startsWith(argumentMark)

  /** The storage of an argument that has no name, by the number of the call and its position. */
  def unnamed(call: Int, position: Int): String = s"$unnamedMark$call/$position"

  /** Storage that a closure owns, by the ID of the captured binding. All closures of one lambda
    * share this name, and it is the same in every function.
    */
  def captured(bindingId: String): String = capturedMark + bindingId

  def isCaptured(name: String): Boolean = name.startsWith(capturedMark)

  /** Storage that has no binding yet, by the number of the expression that creates it. */
  def expression(number: Int): String = s"$expressionMark$number"

  def isExpression(name: String): Boolean = name.startsWith(expressionMark)

  /** Whatever moved into the argument for an input, as named inside the summary of one call. */
  def contentsOf(inputId: String): String = contentsMark + inputId

  def isContents(name: String): Boolean = name.startsWith(contentsMark)

  /** Local storage in one condition or unknown call. Different numbers are different arrays. */
  def numbered(name: String, number: Int): String = s"${binding(name)}$numberMark$number"

  /** Local storage of one binding, when it is not known which call created it. */
  def ofAnyCall(name: String): String = s"${binding(name)}$numberMark$anyNumber"

  def isOfAnyCall(name: String): Boolean = suffix(name).contains(anyNumber)

  def number(name: String): Option[Int] = suffix(name).flatMap(_.toIntOption)

  /** The name without its number. */
  def binding(name: String): String = name.indexOf(numberMark) match
    case -1 => name
    case mark => name.take(mark)

  /** True when two names can stand for one owner: the same name, or a numbered one and the one for
    * any call of the same binding. A name without a number belongs to the function being evaluated,
    * and a numbered one to a function that it calls or to an argument, so these always differ.
    */
  def canMatch(a: String, b: String): Boolean =
    a == b || (binding(a) == binding(b) && List(a, b).forall(suffix(_).nonEmpty) &&
      List(a, b).exists(isOfAnyCall))

  private def suffix(name: String): Option[String] = name.indexOf(numberMark) match
    case -1 => none
    case mark => name.drop(mark + numberMark.length).some

/** One part of what a value borrows or owns. */
private[semantic] enum HeldPart derives CanEqual:

  /** Elements of MML arrays. The value does borrow at least one. */
  case Elements

  /** Storage that native code owns, which outlives every function. */
  case Native

  /** Everything that the value borrows. It is not known whether there is anything. */
  case Unknown

  /** The structs without cleanup that a function captured. */
  case Owners

/** Where a borrow of an array element comes from, as seen inside one function. */
private[semantic] enum BorrowSource derives CanEqual:

  /** An element that the function read at this path, or a struct that it owns there. */
  case Element(path: OwnershipPath)

  /** The value of an input or of an unknown call already had the borrow, or the struct that a
    * function input captured.
    */
  case HeldBy(name: String, held: HeldPart)

  /** The owner or value that the source refers to. */
  def origin: String = this match
    case Element(path) => path.ownerId
    case HeldBy(name, _) => name

  def part: HeldPart = this match
    case Element(path) =>
      if path.ownerId == OwnerNames.native then HeldPart.Native else HeldPart.Elements
    case HeldBy(_, held) => held

  /** The native storage that the source can stand for. */
  def nativePart: Option[BorrowSource] = (this, part) match
    case (_, HeldPart.Native) => this.some
    case (HeldBy(name, _), HeldPart.Unknown) => HeldBy(name, HeldPart.Native).some
    case _ => none

/** Whether a write ends a borrow. */
private[semantic] enum Coverage derives CanEqual:
  case Covered, Separate

  /** The answer depends on the storage or the functions that a caller supplies. */
  case DependsOnCaller

/** The owners that a function knows by name but does not create. Storage that a closure took over
  * is one of them in every function, because a caller can supply it through that closure.
  *
  * @param inputs
  *   IDs of its parameters and captures. Callers can supply the same storage for several of them.
  * @param isShared
  *   True for module and native storage, which a caller can also supply for an input.
  */
private[semantic] case class VisibleOwners(inputs: Set[String], isShared: String => Boolean):

  /** True for storage that a caller can name. Any other owner is local to the function. */
  def contains(ownerId: String): Boolean =
    isSupplied(ownerId) || isShared(ownerId) || OwnerNames.isCaptured(ownerId)

  /** True for the storage of an input or of a result that a caller decides. */
  def isSupplied(ownerId: String): Boolean = inputs(ownerId) || OwnerNames.isResult(ownerId)

  /** Decides whether a write ends a borrow. Two shared owners are always separate storage here, so
    * a module value that aliases another one must list the paths of both.
    */
  def coverage(borrow: BorrowSource, write: Write): Coverage = (borrow, write) match

    case (BorrowSource.Element(path), Write.Storage(written))
        if OwnerNames.canMatch(path.ownerId, written.ownerId) =>
      val sameOwner = written.copy(ownerId = path.ownerId)
      // Two parts of a value from native code can be the same array.
      if path.atOrBelow(sameOwner) then Coverage.Covered
      else dependsOnCaller(isSupplied(path.ownerId))

    case (BorrowSource.Element(path), Write.Storage(written)) =>
      dependsOnCaller(canShareStorage(path.ownerId, written.ownerId))

    // A borrow that existed before the call cannot come from storage that the function created. The
    // result of an unknown call can borrow from it, because the function can pass it to that call.
    case (BorrowSource.HeldBy(name, _), Write.Storage(written)) =>
      dependsOnCaller(contains(written.ownerId) || OwnerNames.isResult(name))

    // An unknown function can reach local storage only through the values that the call mentions.
    case (BorrowSource.Element(path), Write.ByCall(call)) =>
      dependsOnCaller(
        contains(path.ownerId) || call.names.exists { name =>
          OwnerNames.isResult(name) || OwnerNames.canMatch(name, path.ownerId)
        }
      )

    case (_: BorrowSource.HeldBy, _: Write.ByCall) => Coverage.DependsOnCaller

  private def dependsOnCaller(possible: Boolean): Coverage =
    if possible then Coverage.DependsOnCaller else Coverage.Separate

  /** True when two different owners can be the same storage for some caller. */
  private def canShareStorage(a: String, b: String): Boolean =
    val either = List(a, b)
    either.exists(OwnerNames.isResult) || (either.forall(contains) && either.exists(inputs))
