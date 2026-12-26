package mml.mmlclib.semantic

import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.ApplicationQueries
import mml.mmlclib.compiler.CompilerState

/** Populates `Lambda.captures` for value-position lambdas that reference bindings from enclosing
  * scopes.
  *
  * Runs after RefResolver has resolved local bindings; protocol candidates await type selection.
  * Walks each top-level Bnd, tracking local scope (params introduced by scoped-binding chains).
  * When a value-position lambda is found (any Lambda NOT in App.fn position acting as
  * scoped-binding sugar), collects refs whose resolvedId points to a local-scope param rather than
  * a module-level member or the lambda's own params.
  *
  * For nested lambdas, inner captures that reference bindings outside the enclosing lambda
  * propagate outward: the enclosing lambda must also capture them.
  */
object CaptureAnalyzer:

  /** Recomputes captures for value-position lambdas in each initializer, starting with no locals.
    */
  def rewriteModule(state: CompilerState): CompilerState =
    val moduleIds      = collectModuleIds(state.module)
    val updatedMembers = state.module.members.map(rewriteMember(_, moduleIds))
    state.withModule(state.module.copy(members = updatedMembers))

  private def collectModuleIds(module: Module): Set[String] =
    module.members.collect { case bnd: Bnd => bnd.id }.flatten.toSet

  private def rewriteMember(member: Member, moduleIds: Set[String]): Member =
    member match
      case bnd: Bnd =>
        val value = analyzeExpr(bnd.value, Set.empty, moduleIds)
        if value ne bnd.value then bnd.copy(value = value) else bnd

      case other => other

  private def analyzeExpr(
    expr:      Expr,
    localIds:  Set[String],
    moduleIds: Set[String]
  ): Expr =
    val newTerms = expr.terms.map(analyzeTerm(_, localIds, moduleIds))
    if termsChanged(expr.terms, newTerms)
    then expr.copy(terms = newTerms)
    else expr

  private def analyzeTerm(
    term:      Term,
    localIds:  Set[String],
    moduleIds: Set[String]
  ): Term =
    term match
      case ref: Ref =>
        analyzeRef(ref, localIds, moduleIds)

      case app: App =>
        app.fn match
          // Let-desugaring: fn is a Lambda that extends scope
          case fnLambda: Lambda =>
            val bindingIds = fnLambda.params.flatMap(_.id)
            val newArg = ApplicationQueries.lambdaInitializer(app.arg) match

              case Some(value) =>
                val updated = analyzeLambda(value, localIds, moduleIds, selfIds = bindingIds.toSet)
                if updated ne value then app.arg.copy(terms = List(updated)) else app.arg

              case None => analyzeExpr(app.arg, localIds, moduleIds)

            val extendedIds = localIds ++ bindingIds
            val newBody     = analyzeExpr(fnLambda.body, extendedIds, moduleIds)
            val newFn =
              if newBody ne fnLambda.body then fnLambda.copy(body = newBody)
              else fnLambda
            if (newFn ne fnLambda) || (newArg ne app.arg) then app.copy(fn = newFn, arg = newArg)
            else app
          case _ =>
            val newFn  = analyzeAppFn(app.fn, localIds, moduleIds)
            val newArg = analyzeExpr(app.arg, localIds, moduleIds)
            if (newFn ne app.fn) || (newArg ne app.arg) then app.copy(fn = newFn, arg = newArg)
            else app

      // Value-position lambda — capture boundary
      case lambda: Lambda =>
        analyzeLambda(lambda, localIds, moduleIds)

      case cond: Cond =>
        val newC = analyzeExpr(cond.cond, localIds, moduleIds)
        val newT = analyzeExpr(cond.ifTrue, localIds, moduleIds)
        val newF = analyzeExpr(cond.ifFalse, localIds, moduleIds)
        if (newC ne cond.cond) || (newT ne cond.ifTrue) ||
          (newF ne cond.ifFalse)
        then cond.copy(cond = newC, ifTrue = newT, ifFalse = newF)
        else cond

      case e: Expr =>
        analyzeExpr(e, localIds, moduleIds)

      case invalid: InvalidExpression =>
        invalid.copy(originalExpr = analyzeExpr(invalid.originalExpr, localIds, moduleIds))

      case group: TermGroup =>
        val newInner = analyzeExpr(group.inner, localIds, moduleIds)
        if newInner ne group.inner then group.copy(inner = newInner)
        else group

      case t: Tuple =>
        val newElems =
          t.elements.map(analyzeExpr(_, localIds, moduleIds))
        if elementsChanged(t.elements.toList, newElems.toList) then t.copy(elements = newElems)
        else t

      case _ => term

  private def analyzeRef(
    ref:       Ref,
    localIds:  Set[String],
    moduleIds: Set[String]
  ): Ref =
    ref.qualifier match
      case Some(qualifier) =>
        val updated = analyzeTerm(qualifier, localIds, moduleIds)
        if updated ne qualifier then ref.copy(qualifier = Some(updated))
        else ref
      case None => ref

  /** Rebuilds a lambda's captures from its body and nested closures. A local function's own binding
    * is available inside its body. Nested closures can capture it, but the function itself gets its
    * recursive value from the current entry and environment.
    */
  private def analyzeLambda(
    lambda:    Lambda,
    localIds:  Set[String],
    moduleIds: Set[String],
    selfIds:   Set[String] = Set.empty
  ): Lambda =
    val ownParamIds   = lambda.params.flatMap(_.id).toSet
    val innerLocalIds = localIds ++ ownParamIds ++ selfIds
    val newBody       = analyzeExpr(lambda.body, innerLocalIds, moduleIds)

    // A lambda without enclosing locals can still introduce parameters for nested closures.
    val captures =
      if localIds.isEmpty then Nil
      else
        val direct = collectCaptureRefs(newBody, localIds, ownParamIds, moduleIds)
        val nested = collectNestedCaptures(newBody, localIds, ownParamIds)
        deduplicateRefs(direct ++ nested).map(Capture.CapturedRef(_))

    if captures.nonEmpty || lambda.captures.nonEmpty || (newBody ne lambda.body) then
      lambda.copy(body = newBody, captures = captures)
    else lambda

  private def collectCaptureRefs(
    expr:       Expr,
    targetIds:  Set[String],
    excludeIds: Set[String],
    moduleIds:  Set[String]
  ): List[Ref] =
    collectRefsFromExpr(expr).filter { ref =>
      ref.resolvedId.exists { id =>
        targetIds.contains(id) &&
        !excludeIds.contains(id) &&
        !moduleIds.contains(id)
      }
    }

  private def collectNestedCaptures(
    expr:        Expr,
    localIds:    Set[String],
    ownParamIds: Set[String]
  ): List[Ref] =
    collectNestedLambdas(expr).flatMap { nested =>
      nested.captures.map(_.ref).filter { ref =>
        ref.resolvedId.exists { id =>
          localIds.contains(id) && !ownParamIds.contains(id)
        }
      }
    }

  /** Collect all Refs from an expression, descending into scoped-binding lambdas but stopping at
    * value-position lambda boundaries (those are handled separately via nested capture
    * propagation).
    */
  private def collectRefsFromExpr(expr: Expr): List[Ref] =
    expr.terms.flatMap(collectRefsFromTerm)

  private def collectRefsFromTerm(term: Term): List[Ref] =
    term match
      case invalid: InvalidExpression => collectRefsFromExpr(invalid.originalExpr)
      case ref:     Ref =>
        val qualifierRefs = ref.qualifier.toList.flatMap(collectRefsFromTerm)
        ref :: qualifierRefs
      case e:   Expr => collectRefsFromExpr(e)
      case app: App =>
        app.fn match
          case fnLambda: Lambda =>
            val letParamIds = fnLambda.params.flatMap(_.id).toSet
            collectRefsFromExpr(app.arg) ++
              collectRefsFromExpr(fnLambda.body).filterNot { ref =>
                ref.resolvedId.exists(letParamIds.contains)
              }
          case _ =>
            collectRefsFromAppFn(app.fn) ++
              collectRefsFromExpr(app.arg)
      // Stop at value-position lambda boundaries
      case _:    Lambda => Nil
      case cond: Cond =>
        collectRefsFromExpr(cond.cond) ++
          collectRefsFromExpr(cond.ifTrue) ++
          collectRefsFromExpr(cond.ifFalse)
      case group: TermGroup => collectRefsFromExpr(group.inner)
      case t:     Tuple =>
        t.elements.toList.flatMap(collectRefsFromExpr)
      case _ => Nil

  private def collectRefsFromAppFn(fn: Callee): List[Ref] =
    fn match
      case ref: Ref =>
        val qualifierRefs = ref.qualifier.toList.flatMap(collectRefsFromTerm)
        ref :: qualifierRefs
      case app: App =>
        collectRefsFromAppFn(app.fn) ++ collectRefsFromExpr(app.arg)
      case _: Lambda => Nil

  /** Find nested value-position lambdas (not scoped-binding fn-lambdas). */
  private def collectNestedLambdas(expr: Expr): List[Lambda] =
    expr.terms.flatMap(collectNestedLambdasTerm)

  private def collectNestedLambdasTerm(term: Term): List[Lambda] =
    term match
      case invalid: InvalidExpression => collectNestedLambdas(invalid.originalExpr)
      case ref:     Ref => ref.qualifier.toList.flatMap(collectNestedLambdasTerm)
      case lambda:  Lambda => List(lambda)
      case app:     App =>
        app.fn match
          case fnLambda: Lambda =>
            collectNestedLambdas(app.arg) ++
              collectNestedLambdas(fnLambda.body)
          case _ =>
            collectNestedLambdasAppFn(app.fn) ++
              collectNestedLambdas(app.arg)
      case cond: Cond =>
        collectNestedLambdas(cond.cond) ++
          collectNestedLambdas(cond.ifTrue) ++
          collectNestedLambdas(cond.ifFalse)
      case e:     Expr => collectNestedLambdas(e)
      case group: TermGroup => collectNestedLambdas(group.inner)
      case t:     Tuple =>
        t.elements.toList.flatMap(collectNestedLambdas)
      case _ => Nil

  private def collectNestedLambdasAppFn(
    fn: Callee
  ): List[Lambda] =
    fn match
      case ref: Ref => collectNestedLambdasTerm(ref)
      case app: App =>
        collectNestedLambdasAppFn(app.fn) ++
          collectNestedLambdas(app.arg)
      case lambda: Lambda => List(lambda)

  private def analyzeAppFn(
    fn:        Callee,
    localIds:  Set[String],
    moduleIds: Set[String]
  ): Callee =
    fn match
      case ref: Ref => analyzeRef(ref, localIds, moduleIds)
      case app: App =>
        val newFn  = analyzeAppFn(app.fn, localIds, moduleIds)
        val newArg = analyzeExpr(app.arg, localIds, moduleIds)
        if (newFn ne app.fn) || (newArg ne app.arg) then app.copy(fn = newFn, arg = newArg)
        else app
      case lambda: Lambda =>
        analyzeLambda(lambda, localIds, moduleIds)

  // mutable set is used only locally within deduplication
  private def deduplicateRefs(refs: List[Ref]): List[Ref] =
    val seen = scala.collection.mutable.Set.empty[String]
    refs.filter { ref =>
      ref.resolvedId.exists(seen.add)
    }

  private def termsChanged(
    old:     List[Term],
    updated: List[Term]
  ): Boolean =
    old.zip(updated).exists { case (o, n) => o ne n }

  private def elementsChanged(
    old:     List[Expr],
    updated: List[Expr]
  ): Boolean =
    old.zip(updated).exists { case (o, n) => o ne n }
