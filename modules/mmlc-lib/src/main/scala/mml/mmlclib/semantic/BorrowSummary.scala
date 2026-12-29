package mml.mmlclib.semantic

import cats.syntax.all.*
import mml.mmlclib.ast.*

/** An error at one term object. Evaluating the term again gives an equal report, so a repeated
  * evaluation adds nothing. An error that several calls cause has a report for each of them.
  *
  * @param borrow
  *   The borrow that has ended, for an error of that kind.
  * @param handedOverAt
  *   The earlier uses that handed the borrow over, as in `Loan`. An error at one of them explains
  *   this one.
  * @param at
  *   Replaces the term's own source when that names no written expression.
  * @param call
  *   One call that causes the error, if there can be calls of the function that do not.
  */
private[semantic] case class BorrowReport(
  site:         TermIdentity,
  error:        OwnershipError,
  borrow:       Option[BorrowSource] = None,
  handedOverAt: Set[BorrowUse]       = Set.empty,
  at:           Option[SourceOrigin] = None,
  call:         Option[SourceOrigin] = None
) derives CanEqual:
  def term: Term = site.term

  /** The use that the error is about, for an ended borrow. */
  def use: Option[BorrowUse] = borrow.map(BorrowUse(site, error, _))

  def source: SourceOrigin = at.getOrElse(term.source)

  /** An error of an operand can be at the call itself, which then needs no second mention. */
  def toError: SemanticError =
    val expr   = Expr(source, List(term), typeSpec = term.typeSpec)
    val caller = call.flatMap(_.spanOpt).filterNot(source.spanOpt.contains)
    val reason = caller.fold(error)(ErrorFromCall(error, _))
    SemanticError.InvalidExpression(expr, reason, "ownership-analyzer")

  /** Names a written call as the cause. The innermost one that is named stays. */
  def causedBy(caller: Term): BorrowReport = caller match
    case app: App if call.isEmpty && app.spanOpt.nonEmpty => copy(call = app.source.some)
    case _ => this

  /** Moves an error to the call when the callee has no written expression for it. Generated code
    * has no span, or a forwarding lambda has the span where the function value was created. An
    * error at a written expression inside the callee stays there.
    */
  def atCall(caller: Term, lambda: Lambda): BorrowReport =
    val creation  = lambda.spanOpt.filter(_ => lambda.meta.exists(_.forwardsCall))
    val generated = Expr(source, List(term)).spanOpt.forall(creation.contains)
    if generated && caller.spanOpt.nonEmpty then copy(at = caller.source.derived.some) else this

private[semantic] object BorrowReport:
  def apply(term: Term, error: OwnershipError): BorrowReport =
    BorrowReport(TermIdentity(term), error)

/** What makes a use an error for some callers. */
private[semantic] enum Cause derives CanEqual:

  /** The values of one call cause the error for certain. `Effect.causedBy` makes it a report that
    * names this call, so no caller has to decide it.
    */
  case ThisCall

  /** The write ends the borrow, before the use. */
  case Ended(borrow: BorrowSource, write: Write)

  /** The value of an input or of an unknown call has the property. */
  case Holds(name: String, fact: Fact)

  /** The value of an input or of an unknown call is storage of native code. Any two parts of it can
    * be the same array, so a write to one ends the borrows of the other.
    */
  case FromNative(name: String)

  /** The result of an unknown call borrows from a local owner whose block ends before the use. */
  case Outlives(result: String, owner: String)

private[semantic] object Cause:

  /** What decides whether a write ends a borrow, when that depends on the caller. */
  def ofWrite(borrow: BorrowSource, write: Write): Cause = (borrow, write) match
    case (BorrowSource.Element(path), Write.Storage(written)) if path.ownerId == written.ownerId =>
      FromNative(path.ownerId)
    case _ => Ended(borrow, write)

/** An error that only some callers cause. */
private[semantic] case class Condition(report: BorrowReport, cause: Cause):

  /** Every owner and value that decides the condition. */
  def names: Set[String] = cause match
    case Cause.ThisCall => Set.empty
    case Cause.Ended(borrow, Write.Storage(path)) => Set(borrow.origin, path.ownerId)
    case Cause.Ended(borrow, Write.ByCall(call)) => call.names + borrow.origin
    case Cause.Holds(name, _) => Set(name)
    case Cause.FromNative(name) => Set(name)
    case Cause.Outlives(result, owner) => Set(result, owner)

  /** Every path that decides the condition, with a label for the position where it occurs. */
  def occurrences: List[(String, OwnershipPath)] = cause match

    case Cause.Ended(borrow, write) =>
      val borrowed = borrow match
        case BorrowSource.Element(path) => List("borrow" -> path)
        case _: BorrowSource.HeldBy => Nil

      val written = write match
        case Write.Storage(path) => List("write" -> path)
        case Write.ByCall(call) => call.occurrences

      borrowed ++ written

    case _: (Cause.Holds | Cause.FromNative) | Cause.ThisCall => Nil
    case Cause.Outlives(_, owner) => List("block" -> OwnershipPath(owner, Nil))

/** What a summary describes: a function body, or one call. The summary is an `Effect` that holds
  * for every caller. Its conditions and unknown calls are what each caller still has to decide.
  */
private[semantic] sealed trait Summarized derives CanEqual

/** A function body, with the kinds of its parameters and then of its captures. */
private[semantic] case class SummarizedBody(id: CallableIdentity, inputs: List[InputKind])
    extends Summarized

/** One call of a function that calls functions supplied by its caller. Such calls can lead to each
  * other in a recursion, so each one has its own summary.
  *
  * @param inputs
  *   The supplied values, whose local storage has the names of `OwnerNames.argument`.
  * @param callerInputs
  *   IDs of the parameters and captures of the evaluated function, where `calls` starts.
  * @param recursive
  *   True when the function belongs to the same recursion as its caller.
  * @param calls
  *   The call expressions that lead to the function, without repeated rounds of a recursion.
  */
private[semantic] case class SummarizedCall(
  body:         SummarizedBody,
  inputs:       Environment,
  callerInputs: Set[String],
  recursive:    Boolean,
  calls:        List[Int]
) extends Summarized:
  override lazy val hashCode: Int = scala.util.hashing.MurmurHash3.caseClassHash(this)

/** The properties of an argument or a capture that change how the body is checked. The storage and
  * the functions behind it are left out, because conditions and unknown calls cover them.
  *
  * @param borrows
  *   Which kinds of borrows the value brings along.
  * @param ownsStruct
  *   True when it owns a struct without cleanup, which can move into a slot.
  * @param facts
  *   Properties that the value has.
  * @param open
  *   Properties that only a caller of the calling function can decide.
  */
private[semantic] case class InputKind(
  borrows:    Set[HeldPart],
  ownsStruct: Boolean,
  facts:      Set[Fact],
  open:       Set[Fact]
) derives CanEqual:
  /** True for an input without any of these properties, as in a check without a caller. */
  def isPlain: Boolean = this == InputKind(Set.empty, false, Set.empty, Set.empty)

  /** The unknown value of an input of this kind. A struct owns its own storage, and a function the
    * structs that it captured.
    */
  def input(id: String, isFunction: Boolean): BorrowValue =
    val root = OwnershipPath(id, Nil)
    val owner =
      if isFunction then BorrowSource.HeldBy(id, HeldPart.Owners) else BorrowSource.Element(root)
    BorrowValue(
      paths    = Set(root),
      loans    = borrows.map(part => Loan(BorrowSource.HeldBy(id, part))),
      unknowns = Option.when(isFunction)(id).toSet,
      owners   = Option.when(ownsStruct)(Loan(owner)).toSet,
      facts    = facts,
      open     = open.map(_ -> id)
    )

private[semantic] object InputKind:
  def of(value: BorrowValue): InputKind = InputKind(
    value.loans.map(_.source.part),
    value.owners.nonEmpty,
    value.facts,
    value.open.map((fact, _) => fact)
  )

/** Evaluating a term yields a value, writes to storage, errors and conditions. Moving a value also
  * counts as a write to its storage, except native storage. Writes affect existing loans before the
  * result enters scope.
  *
  * @param unknownCalls
  *   The calls that a caller has to complete. They include those of closures that the term creates
  *   and does not call, whose writes do not apply.
  * @param moves
  *   Transfers between owners, without their order.
  * @param uses
  *   The summaries that the evaluation used or needs.
  */
private[semantic] case class Effect(
  value:        BorrowValue       = BorrowValue(),
  writes:       Set[Write]        = Set.empty,
  reports:      Set[BorrowReport] = Set.empty,
  conditions:   Set[Condition]    = Set.empty,
  unknownCalls: Set[UnknownCall]  = Set.empty,
  moves:        Set[Move]         = Set.empty,
  uses:         Set[Summarized]   = Set.empty
) derives CanEqual:
  def followedBy(next: Effect): Effect =
    Effect(
      next.value,
      writes ++ next.writes,
      reports ++ next.reports,
      conditions ++ next.conditions,
      unknownCalls ++ next.unknownCalls,
      moves ++ next.moves,
      uses ++ next.uses
    )

  def alternative(other: Effect): Effect =
    followedBy(other).copy(value = value.union(other.value))

  /** The storage that is written without waiting for a caller. */
  def storage: Set[OwnershipPath] = writes.collect { case Write.Storage(path) => path }

  def reject(term: Term, error: OwnershipError, condition: Boolean): Effect =
    if condition then copy(reports = reports + BorrowReport(term, error)) else this

  /** Rejects a value that has a property. If only a caller knows whether it has, this adds a
    * condition for that caller.
    */
  def reject(term: Term, error: OwnershipError, value: BorrowValue, fact: Fact): Effect =
    rejectWith(BorrowReport(term, error), value, fact)

  /** Rejects a value that has a property, with the given report. */
  def rejectWith(report: BorrowReport, value: BorrowValue, fact: Fact): Effect =
    if value.has(fact) then copy(reports = reports + report)
    else
      val open = value.undecided(fact).map(name => Condition(report, Cause.Holds(name, fact)))
      copy(conditions = conditions ++ open)

  /** Checks an operand whose loans can have ended. An ended element borrow and a moved aggregate
    * are separate errors.
    */
  def checkUse(term: Term, operand: BorrowValue): Effect =
    val elements = operand.loans.map(_ -> OwnershipError.InvalidatedElement)
    val owners   = operand.owners.map(_ -> OwnershipError.MovedIntoArray)
    (elements ++ owners).foldLeft(this) { case (effect, (loan, error)) =>
      val report =
        BorrowReport(TermIdentity(term), error, loan.source.some, loan.handedOverAt)
      effect.checkLoans(report, Set(loan))
    }

  /** Adds the report if one of the loans has ended, and a condition for each write that ends one
    * for some callers.
    */
  def checkLoans(report: BorrowReport, loans: Set[Loan]): Effect =
    val undecided = for
      loan <- loans
      if !loan.ended
      write <- loan.undecided
    yield Condition(report, Cause.ofWrite(loan.source, write))
    copy(
      reports    = if loans.exists(_.ended) then reports + report else reports,
      conditions = conditions ++ undecided
    )

  /** Reports the errors that the values of one call cause.
    *
    * @param forItsValues
    *   True when the summary of the callee is only for values with these properties, so that they
    *   can cause its other errors too. An error that they do not cause is also reported by the
    *   check without a caller, which names no call.
    */
  def causedBy(caller: Term, forItsValues: Boolean): Effect =
    val (caused, open) = conditions.partition(_.cause == Cause.ThisCall)
    val inside         = if forItsValues then reports.map(_.causedBy(caller)) else reports
    copy(reports = inside ++ caused.map(_.report.causedBy(caller)), conditions = open)

  /** Moves each error without a written expression in the callee to the call. */
  def atCall(caller: Term, lambda: Lambda): Effect =
    copy(
      reports = reports.map(_.atCall(caller, lambda)),
      conditions = conditions.map(condition =>
        condition.copy(report = condition.report.atCall(caller, lambda))
      )
    )

  /** Changes the unknown calls, wherever they occur. */
  def mapCalls(change: UnknownCall => UnknownCall): Effect =
    copy(
      writes = writes.map {
        case Write.ByCall(call) => Write.ByCall(change(call))
        case write => write
      },
      conditions = conditions.map {
        case Condition(report, Cause.Ended(borrow, Write.ByCall(call))) =>
          Condition(report, Cause.Ended(borrow, Write.ByCall(change(call))))
        case condition => condition
      },
      unknownCalls = unknownCalls.map(change)
    )

  /** The effect without the moves of storage that a callee created. The callee's own summary lists
    * those.
    */
  def withoutCreated: Effect =
    copy(moves = moves.filterNot(move => OwnerNames.isExpression(move.owner)))

  /** Applies one substitution to the value, writes, moves, unknown calls and conditions. It must
    * keep the names of inputs and results, because some conditions keep theirs.
    */
  def renamed(names: Substitution): Effect =
    copy(
      value = names.value(value),
      writes = writes.flatMap {
        case Write.Storage(path) => names.storage(path).map(Write.Storage(_))
        case Write.ByCall(call) => Set(Write.ByCall(names.call(call)))
      },
      conditions   = conditions.flatMap(Effect.renamed(_, names)),
      unknownCalls = unknownCalls.map(names.call),
      moves = moves.flatMap(move => Move.all(names.behind(move.owner), names.behind(move.into)))
    )

  /** Replaces the names that no caller knows. Each condition and each unknown call numbers the
    * local storage that it mentions, and results that nothing refers to lose their names.
    */
  def withoutLocalNames(isLocal: String => Boolean): Effect =

    def numbers(occurrences: List[(String, OwnershipPath)]): Substitution =
      val known = groupLocalStorage(occurrences, isLocal).zipWithIndex.flatMap { (names, number) =>
        names.map(name => name -> OwnerNames.numbered(name, number + 1))
      }.toMap
      Substitution.ofOwners(name => Set(known.getOrElse(name, name)))

    val open = conditions.flatMap { condition =>
      Effect.renamed(condition, numbers(condition.occurrences))
    }
    val numbered = mapCalls(call => numbers(call.occurrences).call(call)).copy(conditions = open)
    val calls    = numbered.unknownCalls
    val moved = moves.flatMap(move => Set(move.owner, move.into)) ++ value.contents ++
      calls.flatMap(_.arguments).flatMap(_.contents)
    val written = storage.map(_.ownerId)
    val mentioned =
      value.names ++ written ++ calls.flatMap(_.names) ++ open.flatMap(_.names) ++ moved
    numbered.mapCalls { call =>
      if call.result.forall(mentioned) then call else call.withoutResult
    }

private[semantic] object Effect:

  private def renamed(condition: Condition, names: Substitution): Set[Condition] =
    val causes = condition.cause match

      case Cause.Ended(borrow, Write.Storage(path)) =>
        for
          source <- names.borrow(borrow)
          written <- names.storage(path)
        yield Cause.Ended(source, Write.Storage(written))

      case Cause.Ended(borrow, Write.ByCall(call)) =>
        names.borrow(borrow).map(Cause.Ended(_, Write.ByCall(names.call(call))))

      case Cause.ThisCall | _: (Cause.Holds | Cause.FromNative) => Set(condition.cause)

      case Cause.Outlives(result, owner) =>
        names.storage(OwnershipPath(owner, Nil)).map(path => Cause.Outlives(result, path.ownerId))

    causes.map(Condition(condition.report, _))
