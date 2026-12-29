package mml.mmlclib.semantic

import cats.syntax.all.*
import mml.mmlclib.ast.Term

/** One use of a value, for one of the borrows that it holds, with the error if that has ended. */
private[semantic] case class BorrowUse(
  site:   TermIdentity,
  error:  OwnershipError,
  borrow: BorrowSource
) derives CanEqual

/** Values by name: by the ID of a binding, a parameter or a capture, or by the name of a result. */
private[semantic] type Environment = Map[String, BorrowValue]

/** Every name of either environment. A name in both can have either value. */
private[semantic] def joinEnvironments(a: Environment, b: Environment): Environment =
  a ++ b.map((id, value) => id -> a.get(id).fold(value)(_.union(value)))

/** One call whose effects depend on a function that the caller of the current function supplies:
  * the called function, or one that native code or `array_init` receives. Two calls are equal when
  * the same expression passes the same arguments to the same functions, and gives the result the
  * same name.
  *
  * @param result
  *   The name of the returned value, or None when nothing refers to it.
  */
private[semantic] final class UnknownCall(
  val result:    Option[String],
  val stage:     CallStages.Stage,
  val function:  BorrowValue,
  val arguments: List[BorrowValue]
):
  /** Every owner and value that decides what the call does. The result and `contents` do not. */
  lazy val names: Set[String] = function.names ++ arguments.flatMap(_.names)

  override lazy val hashCode: Int =
    (result, System.identityHashCode(stage.result), function, arguments).hashCode()

  override def equals(other: Any): Boolean = other match
    case that: UnknownCall =>
      (this eq that) || (hashCode == that.hashCode && result == that.result &&
        (stage.result eq that.stage.result) && function == that.function &&
        arguments == that.arguments)
    case _ => false

  def map(change: BorrowValue => BorrowValue): UnknownCall =
    UnknownCall(result, stage, change(function), arguments.map(change))

  def withoutResult: UnknownCall = UnknownCall(none, stage, function, arguments)

  /** Every path in the call, with a label for the position where it occurs. */
  def occurrences: List[(String, OwnershipPath)] =
    function.occurrences("function") ++
      arguments.zipWithIndex.flatMap((value, i) => value.occurrences(s"argument $i"))

/** A write to storage, or everything that an unknown call can write. */
private[semantic] enum Write derives CanEqual:
  case Storage(path: OwnershipPath)
  case ByCall(call: UnknownCall)

/** A borrow that one value holds, with what has happened to it since it began.
  *
  * @param ended
  *   A write in the same function has ended the borrow.
  * @param undecided
  *   Later writes that end the borrow for some callers and leave it valid for others.
  * @param handedOverAt
  *   Uses that handed the borrow over after such a write. For a caller whose storage the write
  *   ends, that use is an error already.
  */
private[semantic] case class Loan(
  source:       BorrowSource,
  ended:        Boolean        = false,
  undecided:    Set[Write]     = Set.empty,
  handedOverAt: Set[BorrowUse] = Set.empty
):

  /** The borrow after more writes, in any order. */
  def after(writes: Set[Write], owners: VisibleOwners): Loan =
    writes.foldLeft(this) { (loan, write) =>
      owners.coverage(source, write) match
        case Coverage.Covered => loan.copy(ended = true)
        case Coverage.Separate => loan
        case Coverage.DependsOnCaller => loan.copy(undecided = loan.undecided + write)
    }

  /** The borrow as a new name receives it, or None when it has ended. The use that hands it over
    * reports the earlier writes, so only later ones count against the new name.
    */
  def handedOver: Option[Loan] = Option.unless(ended)(copy(undecided = Set.empty))

  /** The borrow in the result of a use, which can report an error for some callers. */
  def usedAt(term: Term, error: OwnershipError): Loan =
    if undecided.isEmpty then this
    else copy(handedOverAt = handedOverAt + BorrowUse(TermIdentity(term), error, source))

/** A lambda and the values bound to its captures when the closure was created. */
private[semantic] case class Closure(id: CallableIdentity, captures: Environment)

/** Closures that contain a closure of their own lambda, at any depth. A recursion can wrap its
  * previous closure on every call, so all of them share one entry for each lambda.
  *
  * @param ids
  *   The lambdas that calling these closures can run.
  * @param environments
  *   What the closures of each lambda captured. A closure in one of these values is listed by its
  *   lambda in the value's own `nested.ids`, and this map has its captures.
  */
private[semantic] case class NestedClosures(
  ids:          Set[CallableIdentity]              = Set.empty,
  environments: Map[CallableIdentity, Environment] = Map.empty
):

  /** Closures that can be either one. A lambda in both keeps what both captured. */
  def union(other: NestedClosures): NestedClosures =
    NestedClosures(
      ids ++ other.ids,
      NestedClosures.merge(environments.toList ++ other.environments)
    )

  /** The closures to call. The closures in their captures use this map in turn. */
  def callees: List[Closure] = ids.toList.map { id =>
    val captures = environments.getOrElse(id, Map.empty).view.mapValues { value =>
      if value.nested.ids.isEmpty then value
      else value.copy(nested = NestedClosures(value.nested.ids, environments))
    }
    Closure(id, captures.toMap)
  }

private[semantic] object NestedClosures:

  /** Shares one entry for each lambda among the closures and everything that they captured. */
  def of(closures: List[Closure], known: NestedClosures): NestedClosures =

    def withCaptured(closure: Closure): List[Closure] =
      closure :: closure.captures.values.toList.flatMap { value =>
        val shared = value.nested.environments.map(Closure(_, _))
        (value.closureList ++ shared).flatMap(withCaptured)
      }

    val all = (closures ++ known.environments.map(Closure(_, _))).flatMap(withCaptured)
    val environments = all.map { closure =>
      closure.id -> closure.captures.view.mapValues { value =>
        val ids = value.closures.keySet ++ value.nested.ids
        value.copy(closures = Map.empty, nested = NestedClosures(ids))
      }.toMap
    }
    NestedClosures(closures.map(_.id).toSet ++ known.ids, merge(environments))

  private def merge(
    environments: List[(CallableIdentity, Environment)]
  ): Map[CallableIdentity, Environment] =
    environments.groupMapReduce(_._1)(_._2)(joinEnvironments)

/** A property of a value that decides whether a use of it is an error. */
private[semantic] enum Fact derives CanEqual:

  /** The value is a borrowed element, or a closure that captured one. It cannot leave the scope of
    * the array.
    */
  case BorrowsElement

  /** The value is a struct that cannot transfer its storage, even when no element loan is active.
    */
  case BorrowedStruct

  /** The value can be a borrowed array element or a part of one. The loans of a closure do not show
    * this, because they include the loans of its captures.
    */
  case FromSlot

/** Possible storage paths and functions of an expression.
  *
  * @param paths
  *   The storage that the value can be.
  * @param loans
  *   The elements that the value borrows, including those that its closures captured.
  * @param closures
  *   The known functions that the value can be, with what each one captured.
  * @param nested
  *   Known functions that contain a closure of their own lambda.
  * @param unknowns
  *   Inputs and results of unknown calls whose function the value can be.
  * @param owners
  *   The structs without cleanup that the value owns. Each is a loan that ends when the struct
  *   moves.
  * @param facts
  *   Properties that the value has. Its loans show whether it borrows an element.
  * @param open
  *   Properties that the value has if the named input or result has them.
  * @param opaque
  *   The value can be a function that no other field lists.
  * @param contents
  *   Owners of what moved into a new value, and the expression that created it. Binding the value
  *   to a name records them as moves into that name.
  */
private[semantic] case class BorrowValue(
  paths:    Set[OwnershipPath]                 = Set.empty,
  loans:    Set[Loan]                          = Set.empty,
  closures: Map[CallableIdentity, Environment] = Map.empty,
  nested:   NestedClosures                     = NestedClosures(),
  unknowns: Set[String]                        = Set.empty,
  owners:   Set[Loan]                          = Set.empty,
  facts:    Set[Fact]                          = Set.empty,
  open:     Set[(Fact, String)]                = Set.empty,
  opaque:   Boolean                            = false,
  contents: Set[String]                        = Set.empty
) derives CanEqual:

  /** Values contain each other through captures. Keeping the hash avoids computing it again at
    * every level. The same holds for the properties below that include the captures.
    */
  override lazy val hashCode: Int = scala.util.hashing.MurmurHash3.caseClassHash(this)

  def closureList: List[Closure] = closures.map(Closure(_, _)).toList

  /** The known functions that calling this value can run. */
  def callees: List[Closure] = closureList ++ nested.callees

  /** True when no field says anything about the function that the value is. */
  def hasNoFunction: Boolean =
    closures.isEmpty && nested.ids.isEmpty && unknowns.isEmpty && !opaque

  /** True when the value can be a function that no field lists. */
  def canBeUnlisted: Boolean = opaque || hasNoFunction

  private def captured: Iterator[BorrowValue] =
    (closures.valuesIterator ++ nested.environments.valuesIterator).flatMap(_.valuesIterator)

  /** Functions that only a caller knows, including those that the closures in the value captured.
    */
  lazy val awaited: Set[String] = unknowns ++ captured.flatMap(_.awaited)

  /** The lambdas of the closures in the value, including those that they captured. */
  lazy val lambdas: Set[CallableIdentity] =
    closures.keySet ++ nested.ids ++ nested.environments.keySet ++ captured.flatMap(_.lambdas)

  /** Every owner and value that this value mentions, except in `contents`. */
  lazy val names: Set[String] =
    paths.map(_.ownerId) ++ (loans ++ owners).map(_.source.origin) ++ unknowns ++ open.map(_._2) ++
      captured.flatMap(_.names)

  /** Everything that moves when the value does, by owner. */
  def movesWith: Set[String] = paths.map(_.ownerId) ++ contents

  def has(fact: Fact): Boolean = fact match
    case Fact.BorrowsElement => loans.exists(_.source.part == HeldPart.Elements)
    case _ => facts(fact)

  /** The inputs and results that decide whether the value has a property. */
  def undecided(fact: Fact): Set[String] = fact match
    case Fact.BorrowsElement =>
      loans.map(_.source).collect { case BorrowSource.HeldBy(name, HeldPart.Unknown) => name }
    case _ => open.collect { case (`fact`, name) => name }

  /** The value with one property decided, for every caller. */
  def withFact(fact: Fact, holds: Boolean): BorrowValue =
    copy(facts = if holds then facts + fact else facts - fact, open = open.filterNot(_._1 == fact))

  /** The value after a move, which takes it out of its slot. */
  def withoutElement: BorrowValue = copy(loans = Set.empty).withFact(Fact.FromSlot, false)

  /** The value after a check that rejects borrowed elements. Native storage outlives functions, so
    * an accepted value can still borrow it.
    */
  def afterEscapeCheck: BorrowValue =
    if has(Fact.BorrowsElement) then withoutElement
    else
      copy(loans =
        loans.flatMap(loan => loan.source.nativePart.map(part => loan.copy(source = part)))
      )

  /** A value that can be either one. It keeps one closure for each lambda, whose captures hold what
    * the closures of both values captured.
    */
  def union(other: BorrowValue): BorrowValue =
    BorrowValue(
      paths ++ other.paths,
      loans ++ other.loans,
      other.closures.foldLeft(closures) { case (known, (id, captures)) =>
        known.updated(id, known.get(id).fold(captures)(joinEnvironments(_, captures)))
      },
      nested.union(other.nested),
      unknowns ++ other.unknowns,
      owners ++ other.owners,
      facts ++ other.facts,
      open ++ other.open,
      opaque || other.opaque,
      contents ++ other.contents
    )

  /** Only the functions that the value can be. */
  def functions: BorrowValue =
    BorrowValue(closures = closures, nested = nested, unknowns = unknowns, opaque = opaque)

  /** Only one property of the value. */
  def only(fact: Fact): BorrowValue =
    BorrowValue(facts = facts.filter(_ == fact), open = open.filter(_._1 == fact))

  /** What a source that names this value stands for, by its part. */
  def held(part: HeldPart): Set[BorrowSource] =
    val sources = loans.map(_.source)
    part match
      case HeldPart.Unknown => sources
      case HeldPart.Elements => sources.filter(_.part == HeldPart.Elements)
      case HeldPart.Native => sources.flatMap(_.nativePart)
      case HeldPart.Owners => owners.map(_.source)

  /** Applies a change to the values that every closure in this value captured. */
  def mapCaptures(change: BorrowValue => BorrowValue): BorrowValue =
    def all(environments: Map[CallableIdentity, Environment]) =
      environments.view.mapValues(_.view.mapValues(change).toMap).toMap
    copy(
      closures = all(closures),
      nested   = nested.copy(environments = all(nested.environments))
    )

  /** Shares one entry for each lambda when a closure contains another one of its own lambda. The
    * captured values share theirs already. This keeps values finite in a recursion, so everything
    * that puts a value inside a closure has to apply it: creating a closure, and replacing names.
    */
  def withSharedNesting: BorrowValue =
    val filledIn = nested.environments.valuesIterator.flatMap(_.valuesIterator).exists { value =>
      value.closures.nonEmpty || value.nested.environments.nonEmpty
    }
    val repeats = closures.exists((id, captures) => captures.valuesIterator.exists(_.lambdas(id)))
    if !filledIn && !repeats then this
    else copy(closures = Map.empty, nested = NestedClosures.of(closureList, nested))

  /** The value after more writes, including the values that its closures captured. */
  def after(writes: Set[Write], visible: VisibleOwners): BorrowValue =
    if writes.isEmpty then this
    else
      copy(
        loans  = loans.map(_.after(writes, visible)),
        owners = owners.map(_.after(writes, visible))
      ).mapCaptures(_.after(writes, visible))

  /** The value that an expression using it returns. */
  def usedAt(term: Term): BorrowValue =
    copy(
      loans  = loans.map(_.usedAt(term, OwnershipError.InvalidatedElement)),
      owners = owners.map(_.usedAt(term, OwnershipError.MovedIntoArray))
    )

  /** The value as a new name receives it, once the use that supplies it has been checked. */
  def handedOver: BorrowValue =
    copy(loans = loans.flatMap(_.handedOver), owners = owners.flatMap(_.handedOver))

  /** The value as a callee receives it. The call has checked its loans, so their earlier writes do
    * not matter inside.
    */
  def supplied: BorrowValue =
    copy(
      loans  = loans.map(loan => Loan(loan.source)),
      owners = owners.map(loan => Loan(loan.source))
    ).mapCaptures(_.supplied)

  /** One component of the value. It keeps the element loans. Owners and functions describe the
    * whole value, and the component's type decides whether it is a borrowed struct.
    */
  def project(step: Projection): BorrowValue =
    BorrowValue(paths = paths.map(_.project(step)), loans = loans, contents = contents)
      .union(only(Fact.FromSlot))

  /** Starts a path at the given binding when the value has none, as for a fresh array. An alias
    * keeps the paths of its source.
    */
  def rooted(id: String): BorrowValue =
    if paths.nonEmpty then this else copy(paths = Set(OwnershipPath(id, Nil)))

  /** Every path in the value, with a label for the position where it occurs. */
  def occurrences(place: String): List[(String, OwnershipPath)] =

    def sources(role: String, held: Set[Loan]): List[(String, OwnershipPath)] =
      held.toList.map(_.source).collect { case BorrowSource.Element(path) =>
        s"$place $role" -> path
      }

    def within(role: String, id: CallableIdentity, captures: Environment) =
      captures.toList.flatMap { (name, value) =>
        value.occurrences(s"$place $role ${id.hashCode} $name")
      }

    paths.toList.map(path => s"$place path" -> path) ++
      sources("loan", loans) ++ sources("owner", owners) ++
      closures.toList.flatMap(within("closure", _, _)) ++
      nested.environments.toList.flatMap(within("nested", _, _))

/** Replaces names in values and calls with what they stand for.
  *
  * @param storage
  *   The storage behind a path.
  * @param known
  *   The value behind an input or a result, or None to keep its name.
  */
private[semantic] final class Substitution(
  val storage: OwnershipPath => Set[OwnershipPath],
  val known:   String => Option[BorrowValue]
):

  def borrow(source: BorrowSource): Set[BorrowSource] = source match
    case BorrowSource.Element(path) => storage(path).map(BorrowSource.Element(_))
    case BorrowSource.HeldBy(name, part) => known(name).fold(Set(source))(_.held(part))

  /** The owners behind an owner, or everything that moves with a known value. */
  def behind(name: String): Set[String] =
    known(name).fold(storage(OwnershipPath(name, Nil)).map(_.ownerId))(_.movesWith)

  def value(original: BorrowValue): BorrowValue =
    def loans(all: Set[Loan]): Set[Loan] = all.flatMap(loan => borrow(loan.source)).map(Loan(_))

    val named = original
      .copy(
        paths    = original.paths.flatMap(storage),
        loans    = loans(original.loans),
        owners   = loans(original.owners),
        unknowns = Set.empty,
        open     = Set.empty,
        contents = original.contents.flatMap(behind)
      )
      .mapCaptures(value)

    val functions = original.unknowns.toList.map { name =>
      known(name).fold(BorrowValue(unknowns = Set(name)))(_.functions)
    }
    val properties = original.open.toList.map { (fact, name) =>
      known(name).fold(BorrowValue(open = Set(fact -> name)))(_.only(fact))
    }
    (functions ++ properties).foldLeft(named)(_.union(_)).withSharedNesting

  def call(original: UnknownCall): UnknownCall = original.map(value)

private[semantic] object Substitution:

  /** Renames owners. Values keep their names. */
  def ofOwners(rename: String => Set[String]): Substitution =
    Substitution(path => rename(path.ownerId).map(name => path.copy(ownerId = name)), _ => None)

/** Groups the local arrays that one condition or call mentions. Arrays of one binding that appear
  * in exactly the same places are in one group, so the number of groups has a limit even in a
  * recursion. The order depends only on the bindings and the places.
  */
private[semantic] def groupLocalStorage(
  occurrences: List[(String, OwnershipPath)],
  isLocal:     String => Boolean
): List[Set[String]] =
  occurrences
    .filter((_, path) => isLocal(path.ownerId))
    .groupMap((_, path) => path.ownerId)((place, path) => (place, path.projections, path.extent))
    .toList
    .groupMap((name, places) => OwnerNames.binding(name) -> places.map(_.toString).distinct.sorted)(
      (name, _) => name
    )
    .toList
    .sortBy { case ((binding, places), _) => (binding, places.mkString("\n")) }
    .map((_, names) => names.toSet)
