package mml.mmlclib.semantic

import cats.data.NonEmptyList
import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.ApplicationQueries
import mml.mmlclib.compiler.CompilerState
import mml.mmlclib.semantic.stdlib.stdlibTypeId

/** Converts checked, concrete by-name inputs to ordinary borrowed nullary functions. The index
  * stays at the source types throughout this pass. The next phases rebuild it and infer captures
  * for the new lambdas, which introduce no named parameters.
  */
object ByNameElaborator:

  /** Lower executable declarations using their checked signatures and resolved identities. Clear
    * capture lists because deferred bodies change which references cross lambda boundaries.
    */
  def rewriteModule(state: CompilerState): CompilerState =
    val lower = new Lowering(state.module.resolvables)
    state.withModule(state.module.copy(members = state.module.members.map(lower.member)))

  private def unit(source: SourceOrigin): Type =
    TypeRef(source.derived, "Unit", stdlibTypeId("Unit"))

  private def thunk(source: SourceOrigin, result: Type): TypeFn =
    TypeFn(source.derived, NonEmptyList.one(unit(source)), result)

  /** Lower every nested signature, including the result of a function-valued argument. */
  private def lowerType(tpe: Type): Type =
    TypeTraversal.rewrite(tpe):

      case fn: TypeFn =>
        val inputs = fn.parameters.map: param =>
          val value = lowerType(param.tpe)
          if param.evaluation == Evaluation.ByName then thunk(param.tpe.source, value) else value
        TypeFn(fn.source, inputs, lowerType(fn.returnType))

  private final class Lowering(index: ResolvablesIndex):

    def member(value: Member): Member = value match

      case b: Bnd =>
        b.copy(
          value    = expr(b.value),
          typeSpec = b.typeSpec.map(lowerType),
          typeAsc  = b.typeAsc.map(lowerType)
        )

      case a: TypeAlias =>
        a.copy(
          typeRef  = lowerType(a.typeRef),
          typeSpec = a.typeSpec.map(lowerType),
          typeAsc  = a.typeAsc.map(lowerType)
        )

      case d: TypeDef =>
        d.copy(typeSpec = d.typeSpec.map(lowerType), typeAsc = d.typeAsc.map(lowerType))

      case s: TypeStruct =>
        s.copy(fields = s.fields.map(field => field.copy(typeSpec = lowerType(field.typeSpec))))

      case other => other

    private def deferred(id: String): Boolean =
      index
        .lookup(id)
        .exists:
          case p: FnParam => p.evaluation == Evaluation.ByName
          case _ => false

    /** Convert a deferred input into a borrowed function. A malformed marker retains the written
      * flags and annotation for diagnostics on the invalid declaration.
      */
    private def parameter(p: FnParam): FnParam =
      val delayed = p.evaluation == Evaluation.ByName

      def input(tpe: Type): Type =
        if delayed then thunk(p.source, lowerType(tpe)) else lowerType(tpe)

      if p.markerError.nonEmpty then p
      else
        p.copy(
          typeSpec   = p.typeSpec.map(input),
          typeAsc    = p.typeAsc.map(input),
          consuming  = p.consuming && !delayed,
          evaluation = Evaluation.Eager
        )

    /** A direct partial application borrows the wrapper. Move its ID from transferred captures to
      * borrowed captures because the consuming marker belongs to each result.
      */
    private def metadata(meta: LambdaMeta): LambdaMeta =
      val wrappers = meta.transferredCaptures.filter(deferred)
      meta.copy(
        transferredCaptures = meta.transferredCaptures -- wrappers,
        borrowedCaptures    = meta.borrowedCaptures ++ wrappers
      )

    private def expr(e: Expr): Expr =
      e.copy(
        terms    = e.terms.map(term),
        typeSpec = e.typeSpec.map(lowerType),
        typeAsc  = e.typeAsc.map(lowerType)
      )

    private def reference(ref: Ref, spec: Option[Type], asc: Option[Type]): Ref =
      ref.copy(
        typeSpec         = spec,
        typeAsc          = asc,
        qualifier        = ref.qualifier.map(term),
        typeArgs         = ref.typeArgs.map(lowerType),
        explicitTypeArgs = ref.explicitTypeArgs.map(_.map(lowerType)),
        protocolType     = ref.protocolType.map(lowerType)
      )

    private def isDeferred(ref: Ref): Boolean =
      ref.qualifier.isEmpty && ref.resolvedId.exists(deferred)

    private def wrapper(ref: Ref, result: Type): Ref =
      reference(ref, thunk(ref.source, result).some, none)

    /** Force a value read at the original use site. A written ascription constrains the result of
      * this call, so the wrapper reference carries only the generated signature.
      */
    private def read(ref: Ref): Callee =
      ref.typeSpec match

        case Some(tpe) if isDeferred(ref) =>
          val result   = lowerType(tpe)
          val source   = ref.source.derived
          val input    = unit(source).some
          val argument = Expr(source, List(LiteralUnit(source, input)), typeSpec = input)
          App(ref.source, wrapper(ref, result), argument, ref.typeAsc.map(lowerType), result.some)

        case _ => reference(ref, ref.typeSpec.map(lowerType), ref.typeAsc.map(lowerType))

    @scala.annotation.tailrec
    private def forwarded(value: Term): Option[Ref] = value match

      case ref:        Ref if isDeferred(ref) => ref.some
      case group:      TermGroup => forwarded(group.inner)
      case expression: Expr =>
        expression.terms match
          case List(single) => forwarded(single)
          case _ => none
      case _ => none

    /** Eager inputs evaluate normally. A by-name input forwards a whole by-name reference,
      * including across a loop back edge. Every other argument to that input becomes one wrapper
      * around the complete expression, including any nested reads.
      */
    private def argument(app: App): Expr =
      val input = ApplicationQueries.signature(app.fn, index).map(_.parameters.head)

      input match
        case Some(ParameterType(tpe, Evaluation.ByName)) =>
          val arg       = app.arg
          val result    = lowerType(tpe)
          val signature = thunk(arg.source, result).some

          val value = forwarded(arg) match
            case Some(ref) => wrapper(ref, result)
            case None => Lambda(arg.source.derived, Nil, expr(arg), Nil, typeSpec = signature)

          Expr(arg.source, List(value), typeSpec = signature)

        case _ => expr(app.arg)

    private def callee(value: Callee): Callee = value match

      case r: Ref => read(r)

      case a: App =>
        a.copy(
          fn                = callee(a.fn),
          arg               = argument(a),
          typeSpec          = a.typeSpec.map(lowerType),
          typeAsc           = a.typeAsc.map(lowerType),
          calleeAscriptions = a.calleeAscriptions.map(lowerType)
        )

      case l: Lambda =>
        l.copy(
          params   = l.params.map(parameter),
          body     = expr(l.body),
          captures = Nil,
          typeSpec = l.typeSpec.map(lowerType),
          typeAsc  = l.typeAsc.map(lowerType),
          meta     = l.meta.map(metadata)
        )

    private def term(value: Term): Term = value match

      case e: Expr => expr(e)
      case c: (Ref | App | Lambda) => callee(c)

      case c: Cond =>
        c.copy(
          cond     = expr(c.cond),
          ifTrue   = expr(c.ifTrue),
          ifFalse  = expr(c.ifFalse),
          typeSpec = c.typeSpec.map(lowerType),
          typeAsc  = c.typeAsc.map(lowerType)
        )

      case g: TermGroup => g.copy(inner = expr(g.inner), typeAsc = g.typeAsc.map(lowerType))

      case t: Tuple =>
        t.copy(
          elements = t.elements.map(expr),
          typeSpec = t.typeSpec.map(lowerType),
          typeAsc  = t.typeAsc.map(lowerType)
        )

      case h: Hole =>
        h.copy(typeSpec = h.typeSpec.map(lowerType), typeAsc = h.typeAsc.map(lowerType))

      case d: DataConstructor => d.copy(typeSpec = d.typeSpec.map(lowerType))

      case n: NativeImpl =>
        n.copy(typeSpec = n.typeSpec.map(lowerType), typeAsc = n.typeAsc.map(lowerType))

      // Invalid expressions keep their original terms and diagnostic causes intact.
      // Ownership and destruction nodes arise only after this pass.
      case other => other
