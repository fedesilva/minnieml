package mml.mmlclib.errors

import cats.data.State
import cats.syntax.all.*
import mml.mmlclib.ast.{ArrayOp, Bnd, FromSource, SrcSpan}
import mml.mmlclib.semantic.{GenericInference, SemanticError, TypeError}
import mml.mmlclib.util.error.print.diagnosticMessage

/** Identity of a diagnostic occurrence within one compilation. */
final case class DiagnosticId(value: Long) derives CanEqual

enum DiagnosticRelation derives CanEqual:
  case Primary
  case Consequence(roots: Vector[DiagnosticId])

/** Original error evidence and its relationship to the compilation's primary failures. */
final case class DiagnosticRecord(
  id:       DiagnosticId,
  error:    CompilationError,
  relation: DiagnosticRelation
):

  def causes: Vector[DiagnosticId] = relation match
    case DiagnosticRelation.Primary => Vector.empty
    case DiagnosticRelation.Consequence(roots) => roots

/** Retains raw diagnostics independently of presentation filtering. */
final case class DiagnosticStore(
  records: Vector[DiagnosticRecord] = Vector.empty,
  nextId:  Long                     = 0L
):

  def errors: Vector[CompilationError] = records.map(_.error)

  def lookup(id: DiagnosticId): Option[DiagnosticRecord] = records.find(_.id == id)

  private def primaryRoots(record: DiagnosticRecord): Option[Vector[DiagnosticId]] =
    record.relation match
      case DiagnosticRelation.Primary => Vector(record.id).some
      case DiagnosticRelation.Consequence(roots) =>
        Option
          .when(roots.nonEmpty)(roots)
          .flatMap(_.traverse { id =>
            lookup(id).filter(_.relation == DiagnosticRelation.Primary).as(id)
          })

  /** Resolve occurrences to primary roots in emission order. Empty input yields Some(empty);
    * missing occurrences or invalid root relations yield None, preserving incomplete evidence.
    */
  def roots(ids: Iterable[DiagnosticId]): Option[Vector[DiagnosticId]] =
    ids.toVector
      .traverse { id =>
        lookup(id).flatMap(primaryRoots)
      }
      .map(_.flatten.distinct.sortBy(_.value))

  /** Written uses retain their consequences. For one failure, a specific diagnostic covers a
    * generic fallback in the same expression, and smaller fallback locations cover enclosing ones.
    * Repeated consequences are coalesced; raw records and independent primary errors stay intact.
    */
  def visibleRecords: Vector[DiagnosticRecord] =

    val roots = records.map(record => record.id -> primaryRoots(record)).toMap
    val sources = records.map { record =>
      record.id -> diagnosticSources(record.error).filter(_.isFromSource).flatMap(_.spanOpt)
    }.toMap

    def contains(outer: SrcSpan, inner: SrcSpan): Boolean =
      outer.start.index <= inner.start.index && inner.end.index <= outer.end.index

    def covered(record: DiagnosticRecord): Boolean =
      fallbackSpan(record.error).exists { area =>
        records.exists { other =>
          val related = roots(record.id).exists { known =>
            roots(other.id).exists(_.exists(known.contains))
          }
          record.id != other.id && related && sources(other.id).nonEmpty &&
          (fallbackSpan(other.error) match
            case Some(smaller) =>
              contains(area, smaller) &&
              (!contains(smaller, area) || other.id.value < record.id.value)
            case None =>
              sources(other.id).exists { specific =>
                contains(area, specific) || contains(specific, area)
              })
        }
      }

    records
      .filter { record =>
        record.relation match
          case DiagnosticRelation.Primary => true
          case DiagnosticRelation.Consequence(_) =>
            roots(record.id).isEmpty || (sources(record.id).nonEmpty && !covered(record))
      }
      .distinctBy { record =>
        roots(record.id) match
          case Some(known) =>
            (known, sources(record.id), diagnosticMessage(record.error)).asRight
          case None => record.id.asLeft
      }

  /** Fallback diagnostics describe an unavailable enclosing result. A binding's failure area
    * includes its annotation and value even when the diagnostic points only at the binding's name.
    * A generic callback missing its expected type points at its own name, which a related
    * diagnostic on the enclosing call can cover.
    */
  private def fallbackSpan(error: CompilationError): Option[SrcSpan] =
    def covering(spans: List[SrcSpan]): Option[SrcSpan] =
      spans.reduceOption { (left, right) =>
        SrcSpan(
          List(left.start, right.start).minBy(_.index),
          List(left.end, right.end).maxBy(_.index)
        )
      }

    error match
      case SemanticError.TypeCheckingError(error) => fallbackSpan(error)
      case TypeError.UnresolvableType(binding: Bnd, _, _) =>
        covering(
          binding.spanOpt.toList ++ binding.typeAsc.flatMap(_.spanOpt) ++ binding.value.spanOpt
        )
      case TypeError.UnresolvableType(node: FromSource, _, _) =>
        covering(node.spanOpt.toList ++ node.typeAsc.flatMap(_.spanOpt))
      case TypeError.GenericInferenceFailed(ref, _: GenericInference.Failure.MissingArguments, _) =>
        ref.spanOpt
      // An untyped empty array is itself the mistake, so it hides related fallback errors.
      case TypeError.ArrayInferenceFailed(_, ArrayOp.Empty, _, _) => None
      case TypeError.ArrayInferenceFailed(
            site,
            _,
            _: GenericInference.Failure.MissingArguments,
            _
          ) =>
        site.spanOpt
      case TypeError.ConditionalBranchTypeUnknown(cond, _) => cond.spanOpt
      case SemanticError.InvalidExpressionFound(error, _) => error.originalExpr.spanOpt
      case SemanticError.InvalidExpression(expr, _, _) => expr.spanOpt
      case _ => None

  def visibleErrors: Vector[CompilationError] = visibleRecords.map(_.error)

  /** Register an occurrence and return the primary roots its failed result carries. */
  def emit(
    error:  CompilationError,
    causes: Vector[DiagnosticId] = Vector.empty
  ): (DiagnosticStore, Vector[DiagnosticId]) =
    val id         = DiagnosticId(nextId)
    val knownRoots = roots(causes).filter(_.nonEmpty)
    val relation = knownRoots.fold[DiagnosticRelation](DiagnosticRelation.Primary)(
      DiagnosticRelation.Consequence.apply
    )
    val record = DiagnosticRecord(id, error, relation)
    (copy(records = records :+ record, nextId = nextId + 1), knownRoots.getOrElse(Vector(id)))

object DiagnosticStore:

  /** Emit through explicitly threaded immutable diagnostic state. */
  def report(
    error:  CompilationError,
    causes: Vector[DiagnosticId] = Vector.empty
  ): State[DiagnosticStore, Vector[DiagnosticId]] = State(_.emit(error, causes))

  def reportAll(errors: Iterable[CompilationError]): State[DiagnosticStore, Vector[DiagnosticId]] =
    errors.toVector.traverse(report(_)).map(_.flatten.distinct)
