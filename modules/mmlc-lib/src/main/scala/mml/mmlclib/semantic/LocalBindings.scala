package mml.mmlclib.semantic

import cats.syntax.all.*
import mml.mmlclib.ast.*

import BindingIds.Allocation

object LocalBindings:

  /** Sequence cleanup expressions in declaration order and return Unit. */
  def cleanup(calls: List[Term], owner: BindingOwner, unitType: Type): Allocation[Expr] =
    val source = SourceOrigin.Synth
    val result = Expr(source, List(LiteralUnit(source, Some(unitType))), typeSpec = Some(unitType))
    calls.foldRight(result.pure[Allocation]) { (call, rest) =>
      rest.flatMap(sequence(call, _, owner, unitType))
    }

  /** A generated definition stays synthetic; its uses retain the expression they replace. */
  final class Local private[LocalBindings] (val param: FnParam, source: SourceOrigin):

    def ref: Ref = parameterRef(param, source.derived)

    def expression: Expr =
      val reference = ref
      Expr(reference.source, List(reference), typeSpec = reference.typeSpec)

  /** Apply a local scope once, retaining the parameter identity and its consuming contract. */
  def bind(
    param:  FnParam,
    value:  Expr,
    body:   Expr,
    source: SourceOrigin = SourceOrigin.Synth
  ): App =
    val signature = for
      input <- param.typeSpec.orElse(param.typeAsc)
      output <- body.typeSpec
    yield TypeFn.unary(source, param, input, output)

    val scope = Lambda(source, List(param), body, Nil, typeSpec = signature)
    App(source, scope, value, typeSpec = body.typeSpec)

  /** Run one Unit-valued effect before the body. */
  def sequence(
    call:     Term,
    body:     Expr,
    owner:    BindingOwner,
    unitType: Type,
    source:   SourceOrigin = SourceOrigin.Synth,
    purpose:  String       = "cleanup"
  ): Allocation[Expr] =
    param(owner, "_", typeSpec = unitType.some, purpose = purpose).map { discard =>
      val argument = Expr(source, List(call), typeSpec = unitType.some)
      body.copy(terms = List(bind(discard, argument, body, source)))
    }

  /** Create a synthetic parameter with a fresh identity. */
  def param(
    owner:      BindingOwner,
    name:       String,
    typeSpec:   Option[Type] = None,
    typeAsc:    Option[Type] = None,
    consuming:  Boolean      = false,
    purpose:    String       = "local",
    evaluation: Evaluation   = Evaluation.Eager
  ): Allocation[FnParam] =
    BindingIds.fresh(
      FnParam(
        SourceOrigin.Synth,
        Name.synth(name),
        typeSpec   = typeSpec,
        typeAsc    = typeAsc,
        consuming  = consuming,
        evaluation = evaluation
      ),
      owner,
      purpose
    )

  /** A resolved reference requires an assigned definition identity. */
  def reference(param: FnParam): Either[SemanticError, Ref] =
    param.id
      .toRight(
        SemanticError.InvalidExpression(
          Expr(param.source, List(parameterRef(param))),
          ExpressionProblem.MissingBindingIdentity(param),
          "local-construction"
        )
      )
      .map(_ => parameterRef(param))

  private def parameterRef(param: FnParam, source: SourceOrigin = SourceOrigin.Synth): Ref =
    val resolvedId = param.id
    Ref(
      source,
      param.name,
      typeAsc      = param.typeAsc,
      typeSpec     = param.typeSpec.orElse(param.typeAsc),
      resolvedId   = resolvedId,
      candidateIds = resolvedId.toList
    )

  /** Freshen a parameter template and construct references to the new definition. */
  def fresh(template: FnParam, owner: BindingOwner, purpose: String): Allocation[Local] =
    BindingIds.fresh(template, owner, purpose).map(new Local(_, SourceOrigin.Synth))

  /** Creates a fresh synthetic parameter with the given ownership and evaluation mode. `Local.ref`
    * and `Local.expression` derive their source origins from `source`.
    */
  def local(
    owner:      BindingOwner,
    name:       String,
    typeSpec:   Option[Type] = None,
    typeAsc:    Option[Type] = None,
    consuming:  Boolean      = false,
    purpose:    String       = "local",
    source:     SourceOrigin = SourceOrigin.Synth,
    evaluation: Evaluation   = Evaluation.Eager
  ): Allocation[Local] =
    LocalBindings
      .param(
        owner,
        name,
        typeSpec   = typeSpec,
        typeAsc    = typeAsc,
        consuming  = consuming,
        purpose    = purpose,
        evaluation = evaluation
      )
      .map(new Local(_, source))
