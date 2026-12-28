package mml.mmlclib.semantic

import cats.syntax.option.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.DeclarationQueries
import mml.mmlclib.compiler.CompilerState

object DuplicateNameChecker:

  private val phaseName          = "mml.mmlclib.semantic.DuplicateNameChecker"
  private val statementParamName = "__stmt"

  /** Rewrite module to replace duplicate members with invalid nodes, accumulating errors in the
    * state.
    */
  def rewriteModule(state: CompilerState): CompilerState =
    val (rewrittenMembers, errors) = processMembers(state.module.members)
    state
      .withModule(state.module.copy(members = rewrittenMembers))
      .addErrors(errors)

  private def processMembers(members: List[Member]): (List[Member], List[SemanticError]) =
    val errors = scala.collection.mutable.ListBuffer[SemanticError]()

    // Partition members into declarations and other nodes (like MemberError)
    val (decls, otherMembers) = members.partition(_.isInstanceOf[Decl & Resolvable])

    // First, handle duplicate member names on declarations only
    val membersByKey = groupMembersByKey(decls)

    // Process declarations in original order to preserve member ordering
    val membersAfterDuplicates = decls.map { member =>
      member match
        case d: (Decl & Resolvable) =>
          val key              = resolvableKey(d)
          val itemsWithSameKey = membersByKey(key)
          if itemsWithSameKey.size > 1 then
            // Report error only once per duplicate group (when we encounter the first occurrence)
            if itemsWithSameKey.head == member then
              errors += SemanticError.DuplicateName(
                key._1,
                itemsWithSameKey.collect { case d: (Decl & Resolvable) => d },
                phaseName
              )
            // Keep first valid, convert rest to DuplicateMember
            if itemsWithSameKey.head == member then member // First occurrence stays as-is
            else
              DuplicateMember(
                source = member match
                  case m: FromSource => m.source
                  case _ => SourceOrigin.Synth,
                originalMember  = member,
                firstOccurrence = itemsWithSameKey.head
              )
          else member
        case other => other
    }

    // Then, check for duplicate parameters and convert to InvalidMember if needed
    val finalDecls = membersAfterDuplicates.map {
      // Handle Bnd with Lambda (functions and operators)
      case bnd: Bnd if bnd.meta.isDefined =>
        extractLambdaParams(bnd) match
          case Some(params) if hasDuplicateParams(params) =>
            val displayName = DeclarationQueries.sourceName(bnd)
            errors += SemanticError.DuplicateName(
              displayName,
              params.filter(p => params.count(_.name == p.name) > 1),
              phaseName,
              bnd.some
            )
            InvalidMember(
              source         = bnd.source,
              originalMember = bnd,
              reason = MemberInvalidity.DuplicateParameters(
                params.filter(p => params.count(_.name == p.name) > 1)
              )
            )
          case _ => bnd

      case other => other
    }

    // Also check for functions that conflict with operators (by original name)
    val operatorOriginalNames = decls.collect {
      case bnd: Bnd if bnd.meta.exists(_.origin == BindingOrigin.Operator) =>
        DeclarationQueries.sourceName(bnd)
    }.toSet

    decls.collect {
      case bnd: Bnd
          if bnd.meta.exists(_.origin == BindingOrigin.Function) &&
            operatorOriginalNames.contains(bnd.name) =>
        val allWithSameName = decls
          .filter {
            case binding:     Bnd => DeclarationQueries.matchesName(binding, bnd.name)
            case declaration: (Decl & Resolvable) => declaration.name == bnd.name
            case _ => false
          }
          .collect { case d: (Decl & Resolvable) => d }
        errors += SemanticError.DuplicateName(bnd.name, allWithSameName, phaseName)
    }

    val localDuplicateErrors = (finalDecls ++ otherMembers).flatMap {
      case bnd:      Bnd => localDuplicateErrorsInExpr(bnd.value)
      case instance: ProtocolInstance =>
        instance.members.flatMap(member => localDuplicateErrorsInExpr(member.binding.value))
      case _ => Nil
    }

    (finalDecls ++ otherMembers, errors.toList ++ localDuplicateErrors)

  private def groupMembersByKey(members: List[Member]): Map[(String, String), List[Member]] =
    members
      .foldLeft(Map.empty[(String, String), List[Member]]) { (acc, member) =>
        member match
          case d: (Decl & Resolvable) =>
            val key = resolvableKey(d)
            acc.updatedWith(key) {
              case Some(existing) => Some(member :: existing)
              case None => Some(List(member))
            }
          case _ => acc
      }
      .view
      .mapValues(_.reverse)
      .toMap

  private def resolvableKey(r: Resolvable): (String, String) = r match
    case bnd: Bnd =>
      bnd.meta match
        case Some(m) if m.origin == BindingOrigin.Operator && m.arity == CallableArity.Binary =>
          (m.originalName, "bin")
        case Some(m) if m.origin == BindingOrigin.Operator && m.arity == CallableArity.Unary =>
          (m.originalName, "unary")
        case Some(m) if m.origin == BindingOrigin.Function =>
          (r.name, "fn")
        case _ =>
          (r.name, "bnd")
    case _: TypeDef => (r.name, "typedef")
    case _: TypeAlias => (r.name, "typealias")
    case _ => (r.name, "other")

  private def hasDuplicateParams(params: List[FnParam]): Boolean =
    params.groupBy(_.name).exists(_._2.size > 1)

  /** Extract lambda params from a Bnd with Lambda body */
  private def extractLambdaParams(bnd: Bnd): Option[List[FnParam]] =
    bnd.value.terms.headOption.collect { case lambda: Lambda =>
      lambda.params
    }

  private def localDuplicateErrorsInExpr(expr: Expr): List[SemanticError] =
    val (scopeBindings, nestedErrors) = walkScopeExpr(expr, Nil)
    duplicateBindingErrors(scopeBindings) ++ nestedErrors

  private def walkScopeExpr(
    expr:          Expr,
    scopeBindings: List[FnParam]
  ): (List[FnParam], List[SemanticError]) =
    expr.terms match
      case List(app: App) =>
        app.fn match
          case lambda: Lambda if isScopedBindingApp(app, lambda) =>
            val argErrors = localDuplicateErrorsInExpr(app.arg)
            lambda.params match
              case List(param) if param.name == statementParamName =>
                val (bodyBindings, bodyErrors) = walkScopeExpr(lambda.body, scopeBindings)
                (bodyBindings, argErrors ++ bodyErrors)
              case List(param) =>
                val (bodyBindings, bodyErrors) = walkScopeExpr(lambda.body, scopeBindings :+ param)
                (bodyBindings, argErrors ++ bodyErrors)
              case _ =>
                (scopeBindings, argErrors ++ localDuplicateErrorsInLambda(lambda))
          case _ =>
            (scopeBindings, expr.terms.flatMap(localDuplicateErrorsInTerm))
      case _ =>
        (scopeBindings, expr.terms.flatMap(localDuplicateErrorsInTerm))

  private def localDuplicateErrorsInTerm(term: Term): List[SemanticError] =
    term match
      case expr: Expr => localDuplicateErrorsInExpr(expr)
      case app:  App =>
        localDuplicateErrorsInExpr(
          Expr(
            source   = app.source,
            terms    = List(app),
            typeAsc  = app.typeAsc,
            typeSpec = app.typeSpec
          )
        )
      case lambda: Lambda => localDuplicateErrorsInLambda(lambda)
      case _: Sequence | _: Indexed =>
        TermTraversal.children(term).flatMap(localDuplicateErrorsInTerm)
      case group: TermGroup => localDuplicateErrorsInExpr(group.inner)
      case tuple: Tuple => tuple.elements.toList.flatMap(localDuplicateErrorsInExpr)
      case cond:  Cond =>
        localDuplicateErrorsInExpr(cond.cond) ++
          localDuplicateErrorsInExpr(cond.ifTrue) ++
          localDuplicateErrorsInExpr(cond.ifFalse)
      case invalid: InvalidExpression => localDuplicateErrorsInExpr(invalid.originalExpr)
      case ref:     Ref => ref.qualifier.toList.flatMap(localDuplicateErrorsInTerm)
      case _ => Nil

  private def localDuplicateErrorsInLambda(lambda: Lambda): List[SemanticError] =
    duplicateBindingErrors(lambda.params) ++ localDuplicateErrorsInExpr(lambda.body)

  private def duplicateBindingErrors(bindings: List[FnParam]): List[SemanticError] =
    bindings
      .groupBy(_.name)
      .toList
      .collect {
        case (name, duplicates) if duplicates.size > 1 =>
          val orderedDuplicates = duplicates.sortBy(bindingSourceIndex)
          (bindingSourceIndex(orderedDuplicates.head), name, orderedDuplicates)
      }
      .sortBy(_._1)
      .map { case (_, name, duplicates) =>
        SemanticError.DuplicateName(name, duplicates, phaseName)
      }

  private def bindingSourceIndex(param: FnParam): Int =
    param.source.spanOpt.map(_.start.index).getOrElse(Int.MaxValue)

  private def isScopedBindingApp(app: App, lambda: Lambda): Boolean =
    app.source == lambda.source
