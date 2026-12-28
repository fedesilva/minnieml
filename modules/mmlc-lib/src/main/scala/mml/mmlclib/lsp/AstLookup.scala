package mml.mmlclib.lsp

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{DeclarationQueries, SourceQueries, TypeQueries}
import mml.mmlclib.compiler.CompilerState

/** Source type and location at an editor position. A parameter and its resolved uses share the
  * declaration's evaluation mode independently of the value type.
  */
case class LookupResult(
  typeSpec:   Option[Type],
  name:       Option[String],
  span:       Option[SrcSpan],
  evaluation: Evaluation = Evaluation.Eager
)

object AstLookup:

  /** Find the deepest AST node at the given position (1-based line and column). Returns type info
    * if available.
    */
  def findAt(module: Module, line: Int, col: Int): Option[LookupResult] =
    findInMembers(SourceDeclarations.members(module), line, col).map { result =>
      val reference = findInnermostRefAt(module, line, col)
        .filter(_.spanOpt.zip(result.span).exists { (reference, found) =>
          reference.start.index == found.start.index && reference.end.index == found.end.index
        })
      val sourceName = reference
        .flatMap(_.sourceId)
        .flatMap(module.resolvables.lookup)
        .map(DeclarationQueries.sourceName)
      val mode = reference
        .flatMap(_.resolvedId)
        .flatMap(module.resolvables.lookup)
        .collect { case p: FnParam => p.evaluation }
      result.copy(
        name       = sourceName.orElse(result.name),
        evaluation = mode.getOrElse(result.evaluation)
      )
    }

  /** Find a written definition. Selected protocol calls lead to their required signature. */
  def findDefinitionAt(state: CompilerState, line: Int, col: Int): List[SrcSpan] =

    val module = state.module
    val column = navigationColumn(state, line, col)
    val ref    = findInnermostRefAt(module, line, column)
    val signature = ref
      .filter(_.qualifier.isEmpty)
      .flatMap(ref => ref.sourceId.orElse(ref.resolvedId))
      .flatMap(state.protocols.signatureIdForBinding)
      .flatMap(module.resolvables.lookup)
      .collect { case signature: ProtocolSignature => signature }

    val spans = signature match
      case Some(declaration) => declaration.nameNode.spanOpt.toList
      case None if ref.exists(isNonSourceRef(_, module)) => Nil
      case None => findDefinitionInMembers(SourceDeclarations.members(module), line, column, module)

    sourceOrderedSpans(spans)

  /** Find instance headers for a protocol, or concrete members for a protocol signature. */
  def findImplementationsAt(state: CompilerState, line: Int, col: Int): List[SrcSpan] =

    val module = state.module
    val target =
      findReferenceTargetInMembers(
        SourceDeclarations.members(module),
        line,
        navigationColumn(state, line, col),
        module
      )
    val spans = target match
      case Some(value: ValueTarget) =>
        val signatureId = state.protocols.signatureIdForBinding(value.id).getOrElse(value.id)
        val instanceIds = state.protocols.instanceIds(value.id)
        val bindingIds  = state.protocols.memberBindingIds(signatureId)
        SourceDeclarations.members(module).flatMap {
          case instance: ProtocolInstance if instance.id.exists(instanceIds.contains) =>
            instance.protocol.nameNode.spanOpt.toList
          case binding: Bnd if binding.id.exists(bindingIds.contains) =>
            spanForResolvable(binding, module).toList
          case _ => Nil
        }
      case _ => Nil

    sourceOrderedSpans(spans)

  /** Semantic processing can reorder declarations; editor results follow written source order. */
  private def sourceOrderedSpans(spans: List[SrcSpan]): List[SrcSpan] =
    spans.filter(SourceQueries.hasCoordinates).distinct.sortBy(_.start.index)

  /** A selected navigation destination leaves the caret at its exclusive end in some editors.
    * Prefer the token under the caret; otherwise accept the immediately preceding written name.
    * Source text distinguishes names from enclosing declaration spans returned by hover lookup. For
    * structs, type definitions and values that lookup returns the whole declaration, so also
    * compare the caret with the declared names.
    */
  private def navigationColumn(state: CompilerState, line: Int, col: Int): Int =

    def selectedName(result: LookupResult): Option[String] =
      result.name.orElse(result.typeSpec.collect { case variable: TypeVariable => variable.name })

    def writtenToken(result: LookupResult): Option[SrcSpan] =
      result.span.filter { span =>
        selectedName(result).forall { name =>
          state.sourceInfo.text.slice(span.end.index - name.length, span.end.index) == name
        }
      }

    if col <= 1 || findAt(state.module, line, col).flatMap(writtenToken).nonEmpty then col
    else
      val precedingName = for
        result <- findAt(state.module, line, col - 1)
        if selectedName(result).nonEmpty
        span <- writtenToken(result)
        if span.end.line == line && span.end.col == col
      yield col - 1

      val afterDeclaredName = SourceDeclarations.members(state.module).exists {
        case declaration: Resolvable =>
          declaration.nameNode.spanOpt
            .exists(span => span.end.line == line && span.end.col == col)
        case _ => false
      }

      precedingName.getOrElse(if afterDeclaredName then col - 1 else col)

  private def isNonSourceRef(ref: Ref, module: Module): Boolean =
    ref.qualifier.isEmpty && ref.sourceId
      .orElse(ref.resolvedId)
      .flatMap(module.resolvables.lookup)
      .exists(resolvable => spanForResolvable(resolvable, module).isEmpty)

  private def findInnermostRefAt(module: Module, line: Int, col: Int): Option[Ref] =
    val refs = SourceDeclarations.members(module).flatMap(findRefsInMemberAt(_, line, col))
    refs
      .sortBy(ref => ref.spanOpt.map(s => s.end.index - s.start.index).getOrElse(Int.MaxValue))
      .headOption

  private def findRefsInMemberAt(member: Member, line: Int, col: Int): List[Ref] =
    member match
      case instance: ProtocolInstance =>
        instance.members.flatMap(member => findRefsInMemberAt(member.binding, line, col))
      case bnd: Bnd =>
        findRefsInExprAt(bnd.value, line, col)
      case dm: DuplicateMember =>
        findRefsInMemberAt(dm.originalMember, line, col)
      case im: InvalidMember =>
        findRefsInMemberAt(im.originalMember, line, col)
      case _ => Nil

  private def findRefsInExprAt(expr: Expr, line: Int, col: Int): List[Ref] =
    expr.terms.flatMap(findRefsInTermAt(_, line, col))

  private def findRefsInTermAt(term: Term, line: Int, col: Int): List[Ref] =
    term match
      case ref: Ref =>
        val current =
          if isValidSpan(ref) && containsPosition(ref, line, col) then List(ref) else Nil
        current ++ ref.qualifier.toList.flatMap(findRefsInTermAt(_, line, col))
      case app: App =>
        findRefsInAppFnAt(app.fn, line, col) ++ findRefsInExprAt(app.arg, line, col)
      case application: FnTypeApp =>
        findRefsInTermAt(application.fn, line, col)
      case binding: BindOwnership =>
        findRefsInExprAt(binding.initializer, line, col) ++
          findRefsInExprAt(binding.body, line, col)
      case yielded: YieldOwnership =>
        findRefsInExprAt(yielded.value, line, col) ++ findRefsInExprAt(yielded.owns, line, col)
      case lambda: Lambda =>
        findRefsInExprAt(lambda.body, line, col)
      case cond: Cond =>
        findRefsInExprAt(cond.cond, line, col) ++
          findRefsInExprAt(cond.ifTrue, line, col) ++
          findRefsInExprAt(cond.ifFalse, line, col)
      case group: TermGroup =>
        findRefsInExprAt(group.inner, line, col)
      case tuple: Tuple =>
        tuple.elements.toList.flatMap(findRefsInExprAt(_, line, col))
      case d: Destruction =>
        findRefsInExprAt(d.operand, line, col)

      case expr: Expr =>
        findRefsInExprAt(expr, line, col)
      case inv: InvalidExpression =>
        findRefsInExprAt(inv.originalExpr, line, col)
      case _ => Nil

  private def findRefsInAppFnAt(fn: Callee, line: Int, col: Int): List[Ref] =
    fn match
      case ref: Ref =>
        findRefsInTermAt(ref, line, col)
      case app: App =>
        findRefsInAppFnAt(app.fn, line, col) ++ findRefsInExprAt(app.arg, line, col)
      case lambda: Lambda =>
        findRefsInExprAt(lambda.body, line, col)

  /** Find references to a symbol or type. A protocol signature includes calls to each concrete
    * implementation. An instance header includes calls to all its members; a concrete member
    * declaration or selected call keeps that member's scope. includeDeclaration adds the selected
    * declaration, not the other implementations' declarations.
    */
  def findReferencesAt(
    state:              CompilerState,
    line:               Int,
    col:                Int,
    includeDeclaration: Boolean
  ): List[SrcSpan] =
    val module = state.module
    val target =
      findReferenceTargetInMembers(
        SourceDeclarations.members(module),
        line,
        navigationColumn(state, line, col),
        module
      )
    val spans = target
      .map {
        case value: ValueTarget =>
          value.copy(implementationIds =
            state.protocols.memberBindingIds(value.id) ++
              state.protocols.instanceMemberBindingIds(value.id)
          )
        case other => other
      }
      .map(collectReferences(module, _, includeDeclaration))
      .getOrElse(Nil)

    val declaration = target.collect { case variable: VariableTarget => variable.declaration }
    sourceOrderedSpans(spans.filterNot(span => !includeDeclaration && declaration.contains(span)))

  private def containsOrInvalid(span: SrcSpan, line: Int, col: Int): Boolean =
    !SourceQueries.hasCoordinates(span) || SourceQueries.containsPosition(span, line, col)

  private def isGeneratedReference(node: FromSource): Boolean = node match
    case ref: Ref => !ref.source.isFromSource
    case tpe: Type => !tpe.source.isFromSource
    case _ => false

  private def containsPosition(node: FromSource, line: Int, col: Int): Boolean =
    !isGeneratedReference(node) && node.spanOpt.exists(SourceQueries.containsPosition(_, line, col))

  private def isValidSpan(node: FromSource): Boolean =
    node.spanOpt.exists(SourceQueries.hasCoordinates)

  private def containsOrInvalid(node: FromSource, line: Int, col: Int): Boolean =
    !isGeneratedReference(node) && node.spanOpt.forall(containsOrInvalid(_, line, col))

  private sealed trait ReferenceTarget
  private case class ValueTarget(id: String, implementationIds: Set[String] = Set.empty)
      extends ReferenceTarget
  private case class VariableTarget(id: String, declaration: SrcSpan) extends ReferenceTarget

  private case class TypeTarget(id: String)                             extends ReferenceTarget
  private case class FieldTarget(structName: String, fieldName: String) extends ReferenceTarget

  /** Finds the declaration span for a type variable by its scoped identity. A protocol header
    * declares its parameter explicitly. Members and functions bind each remaining name at its first
    * occurrence in their signature, including when an instance omits all annotations.
    */
  private def variableTarget(variable: TypeVariable, module: Module): Option[VariableTarget] =
    variable.resolvedId.flatMap { id =>
      val protocolVariables = module.members.iterator.collect { case protocol: Protocol =>
        protocol.typeParameter :: protocol.signatures.flatMap(_.typeParams)
      }.flatten
      def functionVariables = DeclarationQueries
        .genericFunctions(module.resolvables)
        .iterator
        .flatMap(_.value.terms.collect { case lambda: Lambda => lambda.typeParams }.flatten)
      (protocolVariables ++ functionVariables)
        .find(binder => binder.source.isFromSource && binder.resolvedId.contains(id))
        .flatMap(_.spanOpt)
        .map(VariableTarget(id, _))
    }

  private def findInMembers(members: List[Member], line: Int, col: Int): Option[LookupResult] =
    members.collectFirst {
      case m if memberContains(m, line, col) => findInMember(m, line, col)
    }.flatten

  private def memberContains(m: Member, line: Int, col: Int): Boolean =
    m match
      case instance: ProtocolInstance if instance.memberIds.nonEmpty =>
        // Lowered implementations are module bindings; this declaration owns their shared header.
        containsPosition(instance.protocol, line, col) ||
        containsPosition(instance.concreteType, line, col)
      case bnd: Bnd =>
        // Function/operator spans cover names; value spans include parameters and bodies.
        containsPosition(bnd, line, col) || containsPosition(bnd.value, line, col)
      case fs: FromSource => fs.source.spanOpt.exists(SourceQueries.containsPosition(_, line, col))
      case _ => false

  private def findInMember(member: Member, line: Int, col: Int): Option[LookupResult] =
    member match
      case protocol: Protocol =>
        if containsPosition(protocol.nameNode, line, col) then
          Some(LookupResult(None, Some(protocol.name), protocol.nameNode.spanOpt))
        else
          findInType(protocol.typeParameter, line, col)
            .orElse(findInConstraints(protocol.constraints, line, col))
            .orElse(findInMembers(protocol.signatures, line, col))
      case signature: ProtocolSignature =>
        if containsPosition(signature.nameNode, line, col) then
          Some(LookupResult(None, Some(signature.name), signature.nameNode.spanOpt))
        else
          findInParams(signature.params, line, col)
            .orElse(findInType(signature.returnType, line, col))
            .orElse(findInConstraints(signature.constraints, line, col))
      case instance: ProtocolInstance =>
        if containsPosition(instance.protocol.nameNode, line, col) then
          Some(
            LookupResult(
              None,
              Some(instance.protocol.nameNode.value),
              instance.protocol.nameNode.spanOpt
            )
          )
        else findInMembers(instance.members.map(_.binding), line, col)
      case bnd: Bnd =>
        // Member let spans include trivia outside the value; those positions return binding info.
        if containsPosition(bnd.value, line, col) then findInExpr(bnd.value, line, col)
        else if bnd.source == SourceOrigin.Synth then None
        else
          val name = DeclarationQueries.sourceName(bnd)
          Some(LookupResult(bnd.typeSpec, Some(name), bnd.spanOpt))

      case td: TypeDef =>
        Some(LookupResult(td.typeSpec, Some(td.name), td.spanOpt))

      case ta: TypeAlias =>
        Some(LookupResult(ta.typeSpec, Some(ta.name), ta.spanOpt))

      case ts: TypeStruct =>
        // Only fall back to struct info if not inside any field span
        findInFields(ts.fields.toList, line, col) match
          case some @ Some(_) => some
          case None =>
            // Check if we're inside any field's span (comment between fields)
            val insideField = ts.fields.exists(f => containsPosition(f, line, col))
            if insideField then None
            else Some(LookupResult(Some(ts), Some(ts.name), ts.spanOpt))

      case dm: DuplicateMember =>
        findInMember(dm.originalMember, line, col)

      case im: InvalidMember =>
        findInMember(im.originalMember, line, col)

      case _ => None

  private def constraintAt(
    constraints: List[TypeVariableConstraints],
    line:        Int,
    col:         Int
  ): Option[ProtocolRef] =
    constraints
      .filter(_.source.isFromSource)
      .flatMap(_.constraints)
      .find(constraint => containsPosition(constraint.nameNode, line, col))

  private def findInConstraints(
    constraints: List[TypeVariableConstraints],
    line:        Int,
    col:         Int
  ): Option[LookupResult] =
    constraintAt(constraints, line, col)
      .map { constraint =>
        LookupResult(None, Some(constraint.nameNode.value), constraint.nameNode.spanOpt)
      }
      .orElse(constraintVariableAt(constraints, line, col).flatMap(findInType(_, line, col)))

  private def constraintVariableAt(
    constraints: List[TypeVariableConstraints],
    line:        Int,
    col:         Int
  ): Option[TypeVariable] =
    constraints
      .find(entry => entry.source.isFromSource && containsPosition(entry.variable, line, col))
      .map(_.variable)

  private def findDefinitionInConstraints(
    constraints: List[TypeVariableConstraints],
    line:        Int,
    col:         Int,
    module:      Module
  ): List[SrcSpan] =
    constraintAt(constraints, line, col)
      .flatMap(_.resolvedId)
      .flatMap(module.resolvables.lookup)
      .flatMap(spanForResolvable(_, module))
      .orElse(
        constraintVariableAt(constraints, line, col)
          .flatMap(variableTarget(_, module))
          .map(_.declaration)
      )
      .toList

  private def findReferenceTargetInConstraints(
    constraints: List[TypeVariableConstraints],
    line:        Int,
    col:         Int,
    module:      Module
  ): Option[ReferenceTarget] =
    constraintAt(constraints, line, col)
      .flatMap(_.resolvedId)
      .flatMap(module.resolvables.lookup)
      .flatMap(valueTargetFromResolvable)
      .orElse(constraintVariableAt(constraints, line, col).flatMap(variableTarget(_, module)))

  private def collectReferencesInConstraints(
    constraints: List[TypeVariableConstraints],
    target:      ReferenceTarget
  ): List[SrcSpan] =
    constraints.filter(_.source.isFromSource).flatMap { entry =>
      target match
        case value: ValueTarget =>
          entry.constraints.filter(_.resolvedId.contains(value.id)).flatMap(_.nameNode.spanOpt)
        case variable: VariableTarget if entry.variable.resolvedId.contains(variable.id) =>
          entry.variable.spanOpt.toList
        case _ => Nil
    }

  private def findInFields(fields: List[Field], line: Int, col: Int): Option[LookupResult] =
    fields.collectFirst {
      case f if containsPosition(f, line, col) =>
        LookupResult(Some(f.typeSpec), Some(f.name), f.spanOpt)
    }

  private def findInExpr(expr: Expr, line: Int, col: Int): Option[LookupResult] =
    if !termContains(expr, line, col) then None
    else
      expr.typeAsc.flatMap(findInType(_, line, col)).orElse {
        expr.terms.collectFirst {
          case t if termContains(t, line, col) => findInTerm(t, line, col)
        }.flatten
      }

  /** Checked references retain explicit type arguments and ascriptions outside the name span. */
  private def writtenRefTypes(ref: Ref): List[Type] =
    ref.typeAsc.toList ++ ref.explicitTypeArgs.toList.flatten

  private def termContains(t: Term, line: Int, col: Int): Boolean = t match
    case ref: Ref =>
      containsOrInvalid(ref, line, col) ||
      (ref.source.isFromSource && writtenRefTypes(ref).exists(containsPosition(_, line, col)))
    case app: App =>
      containsOrInvalid(app, line, col) ||
      app.writtenAscriptions.exists(containsPosition(_, line, col))
    case expr: Expr =>
      // A grouped call such as (length xs): Count keeps the annotation on its wrapper. An
      // operand such as xs.[0]: Count keeps it on the inner term, outside the wrapper's span.
      containsOrInvalid(expr, line, col) || expr.typeAsc.exists(containsPosition(_, line, col)) ||
      expr.terms.match
        case List(operand) => termContains(operand, line, col)
        case _ => false
    case other => containsOrInvalid(other, line, col)

  private def findInTerm(term: Term, line: Int, col: Int): Option[LookupResult] =
    term match
      case _: IntrinsicImpl => None
      case _: Indexed | _: Sequence =>
        TermTraversal
          .children(term)
          .iterator
          .filter(termContains(_, line, col))
          .flatMap(findInTerm(_, line, col))
          .nextOption()
      case ref: Ref =>
        val explicit = ref.explicitTypeArgs.toList.flatten
        explicit.iterator.flatMap(findInType(_, line, col)).nextOption().orElse {
          if !containsOrInvalid(ref, line, col) then None
          else
            ref.qualifier match
              case Some(q) if containsPosition(q, line, col) => findInTerm(q, line, col)
              case _ => Some(LookupResult(ref.typeSpec, Some(ref.name), ref.spanOpt))
        }

      case app: App =>
        findInApp(app, line, col)

      case application: FnTypeApp =>
        application.args
          .find(containsPosition(_, line, col))
          .map(tpe => LookupResult(Some(tpe), None, tpe.spanOpt))
          .orElse {
            Option
              .when(termContains(application.fn, line, col))(application.fn)
              .flatMap(findInTerm(_, line, col))
          }

      case binding: BindOwnership =>
        findInExpr(binding.initializer, line, col)
          .orElse(findInExpr(binding.body, line, col))
          .orElse(findInParams(List(binding.valueParam, binding.witnessParam), line, col))

      case yielded: YieldOwnership =>
        findInExpr(yielded.value, line, col).orElse(findInExpr(yielded.owns, line, col))

      case cond: Cond =>
        findInExpr(cond.cond, line, col)
          .orElse(findInExpr(cond.ifTrue, line, col))
          .orElse(findInExpr(cond.ifFalse, line, col))

      case lambda: Lambda =>
        // Check body first - params may have overly broad spans
        findInExpr(lambda.body, line, col)
          .orElse(findInParams(lambda.params, line, col))
          .orElse(lambda.typeAsc.flatMap(findInType(_, line, col)))
          .orElse(findInConstraints(lambda.constraints, line, col))

      case group: TermGroup =>
        findInExpr(group.inner, line, col)

      case tuple: Tuple =>
        tuple.elements.toList.collectFirst {
          case e if containsPosition(e, line, col) => findInExpr(e, line, col)
        }.flatten

      case expr: Expr =>
        findInExpr(expr, line, col)

      case lit: LiteralValue =>
        LookupResult(lit.typeSpec, none, lit.spanOpt).some

      case hole: Hole =>
        Some(LookupResult(hole.typeSpec, Some("???"), hole.spanOpt))

      case ph: Placeholder =>
        Some(LookupResult(ph.typeSpec, Some("_"), ph.spanOpt))

      case dc: DataConstructor =>
        Some(LookupResult(dc.typeSpec, None, dc.spanOpt))

      case d: Destruction =>
        findInExpr(d.operand, line, col)

      case ni: NativeImpl =>
        Some(LookupResult(ni.typeSpec, Some(ni.annotationName), ni.spanOpt))

      case inv: InvalidExpression =>
        findInExpr(inv.originalExpr, line, col)

      case _: ParseTermError =>
        None

  private def findInApp(app: App, line: Int, col: Int): Option[LookupResult] =
    val annotation = app.writtenAscriptions.iterator.flatMap(findInType(_, line, col)).nextOption()
    // A lowered let can give the callee the entire enclosing span. Prefer written operands.
    val argResult =
      if !termContains(app.arg, line, col) then None
      else
        app.arg.terms match
          // Empty brackets supply a generated unit. The written expression is the array.
          case List(unit: LiteralUnit) if !unit.source.isFromSource && app.source.isFromSource =>
            Some(LookupResult(app.typeSpec, None, app.spanOpt))
          case _ => findInExpr(app.arg, line, col)

    annotation.orElse(argResult).orElse {
      app.fn match
        case ref:      Ref if termContains(ref, line, col) => findInTerm(ref, line, col)
        case innerApp: App if termContains(innerApp, line, col) =>
          findInApp(innerApp, line, col)
        case lambda: Lambda if containsOrInvalid(lambda, line, col) =>
          findInExpr(lambda.body, line, col)
            .orElse(findInParams(lambda.params, line, col))
        case _ => None
    }

  private def findInParams(params: List[FnParam], line: Int, col: Int): Option[LookupResult] =
    params.iterator
      .flatMap { param =>
        param.typeAsc.flatMap(findInType(_, line, col)).orElse {
          Option.when(param.source.isFromSource && containsPosition(param, line, col))(
            LookupResult(param.typeSpec, Some(param.name), param.spanOpt, param.evaluation)
          )
        }
      }
      .nextOption()

  private def findInType(tpe: Type, line: Int, col: Int): Option[LookupResult] =
    if !containsPosition(tpe, line, col) then None
    else
      TypeTraversal
        .children(tpe)
        .iterator
        .flatMap(findInType(_, line, col))
        .nextOption()
        .orElse(Some(LookupResult(Some(tpe), None, tpe.spanOpt)))

  private def findDefinitionInMembers(
    members: List[Member],
    line:    Int,
    col:     Int,
    module:  Module
  ): List[SrcSpan] =
    members
      .collectFirst {
        case m if memberContains(m, line, col) => findDefinitionInMember(m, line, col, module)
      }
      .getOrElse(Nil)

  private def findDefinitionInMember(
    member: Member,
    line:   Int,
    col:    Int,
    module: Module
  ): List[SrcSpan] =
    member match
      case protocol: Protocol =>
        definitionAtName(protocol, line, col, module) ++
          findDefinitionInType(protocol.typeParameter, line, col, module) ++
          findDefinitionInConstraints(protocol.constraints, line, col, module) ++
          findDefinitionInMembers(protocol.signatures, line, col, module)
      case signature: ProtocolSignature =>
        definitionAtName(signature, line, col, module) ++
          findDefinitionInConstraints(signature.constraints, line, col, module) ++
          findDefinitionInParams(signature.params, line, col, module) ++
          findDefinitionInType(signature.returnType, line, col, module)
      case instance: ProtocolInstance =>
        val protocol =
          if containsPosition(instance.protocol.nameNode, line, col) then
            instance.protocol.resolvedId
              .flatMap(module.resolvables.lookup)
              .flatMap(spanForResolvable(_, module))
              .toList
          else Nil
        protocol ++ findDefinitionInType(instance.concreteType, line, col, module) ++
          findDefinitionInMembers(instance.members.map(_.binding), line, col, module)
      case bnd: Bnd =>
        val typeDefs = bnd.typeAsc.toList.flatMap(findDefinitionInType(_, line, col, module))
        if typeDefs.nonEmpty then typeDefs
        else if containsPosition(bnd.value, line, col) then
          val exprDefs = findDefinitionInExpr(bnd.value, line, col, module)
          if exprDefs.nonEmpty then exprDefs else definitionAtName(bnd, line, col, module)
        else definitionAtName(bnd, line, col, module)

      case td: TypeDef =>
        val typeDefs = td.typeSpec.toList.flatMap(findDefinitionInType(_, line, col, module))
        if typeDefs.nonEmpty then typeDefs else definitionAtName(td, line, col, module)

      case ta: TypeAlias =>
        val typeDefs = findDefinitionInType(ta.typeRef, line, col, module)
        if typeDefs.nonEmpty then typeDefs else definitionAtName(ta, line, col, module)

      case ts: TypeStruct =>
        val fieldDefs = findDefinitionInFields(ts.fields.toList, line, col, module)
        if fieldDefs.nonEmpty then fieldDefs else definitionAtName(ts, line, col, module)

      case dm: DuplicateMember =>
        findDefinitionInMember(dm.originalMember, line, col, module)

      case im: InvalidMember =>
        findDefinitionInMember(im.originalMember, line, col, module)

      case _ => Nil

  private def findDefinitionInFields(
    fields: List[Field],
    line:   Int,
    col:    Int,
    module: Module
  ): List[SrcSpan] =
    fields
      .collectFirst {
        case field if containsPosition(field, line, col) =>
          val typeDefs = findDefinitionInType(field.typeSpec, line, col, module)
          if typeDefs.nonEmpty then typeDefs else definitionAtName(field, line, col, module)
      }
      .getOrElse(Nil)

  private def findDefinitionInExpr(
    expr:   Expr,
    line:   Int,
    col:    Int,
    module: Module
  ): List[SrcSpan] =
    val annotation = expr.typeAsc.toList.flatMap(findDefinitionInType(_, line, col, module))
    if annotation.nonEmpty || !termContains(expr, line, col) then annotation
    else
      val fromValidSpan = expr.terms.collectFirst {
        case t if isValidSpan(t) && termContains(t, line, col) =>
          findDefinitionInTerm(t, line, col, module)
      }

      fromValidSpan.getOrElse {
        expr.terms
          .collectFirst {
            case t if !isValidSpan(t) && termContains(t, line, col) =>
              findDefinitionInTerm(t, line, col, module)
          }
          .getOrElse(Nil)
      }

  private def findDefinitionInTerm(
    term:   Term,
    line:   Int,
    col:    Int,
    module: Module
  ): List[SrcSpan] =
    term match
      case ref: Ref =>
        findDefinitionInRef(ref, line, col, module)

      case app: App =>
        findDefinitionInApp(app, line, col, module)

      case application: FnTypeApp =>
        application.args.flatMap(findDefinitionInType(_, line, col, module)) ++
          Option
            .when(termContains(application.fn, line, col))(application.fn)
            .toList
            .flatMap(findDefinitionInTerm(_, line, col, module))

      case binding: BindOwnership =>
        val definitions = findDefinitionInExpr(binding.initializer, line, col, module) ++
          findDefinitionInExpr(binding.body, line, col, module)
        if definitions.nonEmpty then definitions
        else
          findDefinitionInParams(List(binding.valueParam, binding.witnessParam), line, col, module)

      case yielded: YieldOwnership =>
        findDefinitionInExpr(yielded.value, line, col, module) ++
          findDefinitionInExpr(yielded.owns, line, col, module)

      case cond: Cond =>
        val condDefs = findDefinitionInExpr(cond.cond, line, col, module)
        if condDefs.nonEmpty then condDefs
        else
          val trueDefs = findDefinitionInExpr(cond.ifTrue, line, col, module)
          if trueDefs.nonEmpty then trueDefs
          else findDefinitionInExpr(cond.ifFalse, line, col, module)

      case lambda: Lambda =>
        val typeDefs = findDefinitionInConstraints(lambda.constraints, line, col, module) ++
          lambda.typeAsc.toList.flatMap(findDefinitionInType(_, line, col, module))
        if typeDefs.nonEmpty then typeDefs
        else
          val bodyDefs = findDefinitionInExpr(lambda.body, line, col, module)
          if bodyDefs.nonEmpty then bodyDefs
          else findDefinitionInParams(lambda.params, line, col, module)

      case group: TermGroup =>
        findDefinitionInExpr(group.inner, line, col, module)

      case tuple: Tuple =>
        tuple.elements.toList
          .collectFirst {
            case e if containsPosition(e, line, col) =>
              findDefinitionInExpr(e, line, col, module)
          }
          .getOrElse(Nil)

      case d: Destruction =>
        findDefinitionInExpr(d.operand, line, col, module)

      case expr: Expr =>
        findDefinitionInExpr(expr, line, col, module)

      case inv: InvalidExpression =>
        findDefinitionInExpr(inv.originalExpr, line, col, module)

      case _: ParseTermError =>
        Nil

      case _ =>
        Nil

  private def findDefinitionInRef(
    ref:    Ref,
    line:   Int,
    col:    Int,
    module: Module
  ): List[SrcSpan] =
    writtenRefTypes(ref).find(containsPosition(_, line, col)) match
      case Some(tpe) => findDefinitionInType(tpe, line, col, module)
      case None =>
        ref.qualifier match
          case Some(qualifier) if containsPosition(qualifier, line, col) =>
            findDefinitionInTerm(qualifier, line, col, module)
          case Some(qualifier) =>
            val baseType = qualifier.typeSpec
            baseType.flatMap(resolveStructType(_, module)) match
              case Some(struct) =>
                struct.fields.find(_.name == ref.name).flatMap(_.spanOpt).toList
              case None =>
                Nil
          case None =>
            val resolved =
              ref.sourceId
                .orElse(ref.resolvedId)
                .flatMap(module.resolvables.lookup)
                .toList
                .flatMap(spanForResolvable(_, module))
            if resolved.nonEmpty then resolved
            else
              ref.candidateIds
                .flatMap(module.resolvables.lookup)
                .flatMap(spanForResolvable(_, module))

  private def findDefinitionInApp(
    app:    App,
    line:   Int,
    col:    Int,
    module: Module
  ): List[SrcSpan] =
    def findFnRefAtCursor(fn: Callee): Option[Ref] =
      fn match
        case ref:      Ref if isValidSpan(ref) && termContains(ref, line, col) => Some(ref)
        case innerApp: App => findFnRefAtCursor(innerApp.fn)
        case _ => None

    val typeDefs = app.writtenAscriptions.flatMap(findDefinitionInType(_, line, col, module))
    if typeDefs.nonEmpty then typeDefs
    else
      findFnRefAtCursor(app.fn) match
        case Some(ref) =>
          findDefinitionInRef(ref, line, col, module)
        case None =>
          val argResult = findDefinitionInExpr(app.arg, line, col, module)

          if argResult.nonEmpty then argResult
          else
            app.fn match
              case ref: Ref if termContains(ref, line, col) =>
                findDefinitionInRef(ref, line, col, module)
              case innerApp: App if termContains(innerApp, line, col) =>
                findDefinitionInApp(innerApp, line, col, module)
              case lambda: Lambda if containsOrInvalid(lambda, line, col) =>
                val typeDefs =
                  lambda.typeAsc.toList.flatMap(findDefinitionInType(_, line, col, module))
                if typeDefs.nonEmpty then typeDefs
                else
                  val bodyDefs = findDefinitionInExpr(lambda.body, line, col, module)
                  if bodyDefs.nonEmpty then bodyDefs
                  else findDefinitionInParams(lambda.params, line, col, module)
              case _ => Nil

  /** Finds definitions for parameter names and their written types. Lowered local bindings have
    * name-only parameter spans, so annotation lookup uses each type's own span.
    */
  private def findDefinitionInParams(
    params: List[FnParam],
    line:   Int,
    col:    Int,
    module: Module
  ): List[SrcSpan] =
    params
      .filter(_.source.isFromSource)
      .iterator
      .map { p =>
        val typeDefs = p.typeAsc.toList.flatMap(findDefinitionInType(_, line, col, module))
        if typeDefs.nonEmpty then typeDefs else definitionAtName(p, line, col, module)
      }
      .find(_.nonEmpty)
      .getOrElse(Nil)

  private def findDefinitionInType(
    typeSpec: Type,
    line:     Int,
    col:      Int,
    module:   Module
  ): List[SrcSpan] =
    if !containsPosition(typeSpec, line, col) then Nil
    else
      typeSpec match
        case variable: TypeVariable => variableTarget(variable, module).map(_.declaration).toList
        case tr:       TypeRef =>
          definitionForTypeRef(tr, module).toList

        case fn: TypeFn =>
          fn.paramTypes
            .collectFirst {
              case t if containsPosition(t, line, col) =>
                findDefinitionInType(t, line, col, module)
            }
            .getOrElse(findDefinitionInType(fn.returnType, line, col, module))

        case TypeTuple(_, elements) =>
          elements
            .collectFirst {
              case t if containsPosition(t, line, col) =>
                findDefinitionInType(t, line, col, module)
            }
            .getOrElse(Nil)

        case TypeOpenRecord(_, fields) =>
          fields
            .collectFirst {
              case (_, t) if containsPosition(t, line, col) =>
                findDefinitionInType(t, line, col, module)
            }
            .getOrElse(Nil)

        case ts: TypeStruct =>
          findDefinitionInFields(ts.fields.toList, line, col, module)

        case NativeStruct(_, fields, _, _) =>
          fields
            .collectFirst {
              case (_, t) if containsPosition(t, line, col) =>
                findDefinitionInType(t, line, col, module)
            }
            .getOrElse(Nil)

        case TypeArray(_, element) => findDefinitionInType(element, line, col, module)
        case TypeApplication(_, base, args) =>
          val baseDefs = findDefinitionInType(base, line, col, module)
          if baseDefs.nonEmpty then baseDefs
          else
            args
              .collectFirst {
                case t if containsPosition(t, line, col) =>
                  findDefinitionInType(t, line, col, module)
              }
              .getOrElse(Nil)

        case Union(_, types) =>
          types
            .collectFirst {
              case t if containsPosition(t, line, col) =>
                findDefinitionInType(t, line, col, module)
            }
            .getOrElse(Nil)

        case Intersection(_, types) =>
          types
            .collectFirst {
              case t if containsPosition(t, line, col) =>
                findDefinitionInType(t, line, col, module)
            }
            .getOrElse(Nil)

        case TypeGroup(_, types) =>
          types
            .collectFirst {
              case t if containsPosition(t, line, col) =>
                findDefinitionInType(t, line, col, module)
            }
            .getOrElse(Nil)

        case TypeRefinement(_, _, expr) =>
          if containsPosition(expr, line, col) then findDefinitionInExpr(expr, line, col, module)
          else Nil

        case error: TypeResolutionError =>
          findDefinitionInType(error.originalType, line, col, module)

        case _ =>
          Nil

  private def definitionForTypeRef(ref: TypeRef, module: Module): Option[SrcSpan] =
    ref.resolvedId.flatMap(module.resolvables.lookupType) match
      case Some(resolvable: FromSource) => resolvable.source.spanOpt
      case _ =>
        typeDeclarationByName(ref.name, module)
          .collect { case declaration: FromSource => declaration }
          .flatMap(_.spanOpt)

  /** A failed inner lookup does not turn annotation text into a declaration reference. */
  private def definitionAtName(
    declaration: Resolvable,
    line:        Int,
    col:         Int,
    module:      Module
  ): List[SrcSpan] =
    if containsPosition(declaration.nameNode, line, col) then
      spanForResolvable(declaration, module).toList
    else Nil

  private def spanForResolvable(resolvable: Resolvable, module: Module): Option[SrcSpan] =
    resolvable match
      case protocol:  Protocol => protocol.nameNode.spanOpt
      case signature: ProtocolSignature => signature.nameNode.spanOpt
      case bnd:       Bnd if bnd.source == SourceOrigin.Synth =>
        bnd.meta match
          case Some(m) if m.origin == BindingOrigin.Constructor =>
            module.members.collectFirst {
              case ts: TypeStruct if ts.name == m.originalName =>
                ts.nameNode.source.spanOpt.orElse(ts.spanOpt)
            }.flatten
          case _ => None
      case param: FnParam if param.source == SourceOrigin.Synth => None
      case fs:    FromSource => fs.source.spanOpt
      case _ => None

  /** Resolves field owners by identity. Partial editor trees can lack indexed declarations, so
    * unmatched references recover through the first source-name declaration. Recovered alias names
    * are guarded separately from the canonical query's resolved-ID cycle check.
    */
  private def resolveStructType(typeSpec: Type, module: Module): Option[TypeStruct] =

    def recover(current: Type, seenNames: Set[String]): Option[TypeStruct] =
      TypeQueries.canonical(current, module.resolvables).flatMap {
        case struct: TypeStruct => Some(struct)

        case ref: TypeRef =>
          val declaration = ref.resolvedId
            .flatMap(module.resolvables.lookupType)
            .orElse(typeDeclarationByName(ref.name, module))

          declaration match
            case Some(struct: TypeStruct) => Some(struct)
            case Some(alias: TypeAlias) if !seenNames.contains(alias.name) =>
              recover(alias.typeSpec.getOrElse(alias.typeRef), seenNames + alias.name)
            case _ => None

        case _ => None
      }

    recover(typeSpec, Set.empty)

  /** Source-name lookup is editor recovery for incomplete indexes, never canonical identity. */
  private def typeDeclarationByName(name: String, module: Module): Option[ResolvableType] =
    module.members.collectFirst {
      case alias:      TypeAlias if alias.name == name => alias
      case definition: TypeDef if definition.name == name => definition
      case struct:     TypeStruct if struct.name == name => struct
    }

  private def findReferenceTargetInMembers(
    members: List[Member],
    line:    Int,
    col:     Int,
    module:  Module
  ): Option[ReferenceTarget] =
    members.collectFirst {
      case m if memberContains(m, line, col) => findReferenceTargetInMember(m, line, col, module)
    }.flatten

  private def findReferenceTargetInMember(
    member: Member,
    line:   Int,
    col:    Int,
    module: Module
  ): Option[ReferenceTarget] =
    member match
      case protocol: Protocol =>
        if containsPosition(protocol.nameNode, line, col) then valueTargetFromResolvable(protocol)
        else
          findReferenceTargetInConstraints(protocol.constraints, line, col, module)
            .orElse(findReferenceTargetInType(protocol.typeParameter, line, col, module))
            .orElse(findReferenceTargetInMembers(protocol.signatures, line, col, module))
      case signature: ProtocolSignature =>
        if containsPosition(signature.nameNode, line, col) then valueTargetFromResolvable(signature)
        else
          findReferenceTargetInConstraints(signature.constraints, line, col, module)
            .orElse(findReferenceTargetInParams(signature.params, line, col, module))
            .orElse(findReferenceTargetInType(signature.returnType, line, col, module))
      case instance: ProtocolInstance =>
        if containsPosition(instance.protocol.nameNode, line, col) then
          instance.id.map(ValueTarget(_))
        else
          findReferenceTargetInType(instance.concreteType, line, col, module)
            .orElse(
              findReferenceTargetInMembers(instance.members.map(_.binding), line, col, module)
            )
      case bnd: Bnd =>
        bnd.typeAsc match
          case Some(t) if containsPosition(t, line, col) =>
            findReferenceTargetInType(t, line, col, module)
          case _ =>
            if containsPosition(bnd.value, line, col) then
              findReferenceTargetInExpr(bnd.value, line, col, module)
            else valueTargetFromResolvable(bnd)

      case td: TypeDef =>
        td.typeSpec match
          case Some(t) if containsPosition(t, line, col) =>
            findReferenceTargetInType(t, line, col, module)
          case _ => td.id.map(TypeTarget(_))

      case ta: TypeAlias =>
        if containsPosition(ta.typeRef, line, col) then
          findReferenceTargetInType(ta.typeRef, line, col, module)
        else ta.id.map(TypeTarget(_))

      case ts: TypeStruct =>
        if containsPosition(ts.nameNode, line, col) then ts.id.map(TypeTarget(_))
        else findReferenceTargetInStructFields(ts, line, col, module)

      case dm: DuplicateMember =>
        findReferenceTargetInMember(dm.originalMember, line, col, module)

      case im: InvalidMember =>
        findReferenceTargetInMember(im.originalMember, line, col, module)

      case _ => None

  private def findReferenceTargetInStructFields(
    struct: TypeStruct,
    line:   Int,
    col:    Int,
    module: Module
  ): Option[ReferenceTarget] =

    struct.fields.toList.collectFirst {
      case field if containsPosition(field, line, col) =>
        if containsPosition(field.typeSpec, line, col) then
          findReferenceTargetInType(field.typeSpec, line, col, module)
        else Some(FieldTarget(struct.name, field.name))
    }.flatten

  private def findReferenceTargetInExpr(
    expr:   Expr,
    line:   Int,
    col:    Int,
    module: Module
  ): Option[ReferenceTarget] =
    if !termContains(expr, line, col) then None
    else
      expr.typeAsc.flatMap(findReferenceTargetInType(_, line, col, module)).orElse {
        expr.terms.collectFirst {
          case t if termContains(t, line, col) =>
            findReferenceTargetInTerm(t, line, col, module)
        }.flatten
      }

  private def findReferenceTargetInTerm(
    term:   Term,
    line:   Int,
    col:    Int,
    module: Module
  ): Option[ReferenceTarget] =
    term match
      case ref: Ref =>
        writtenRefTypes(ref).find(containsPosition(_, line, col)) match
          case Some(t) =>
            findReferenceTargetInType(t, line, col, module)
          case _ =>
            ref.qualifier match
              case Some(q) if containsPosition(q, line, col) =>
                findReferenceTargetInTerm(q, line, col, module)
              case Some(q) =>
                q.typeSpec.flatMap(resolveStructType(_, module)) match
                  case Some(struct) =>
                    struct.fields
                      .find(_.name == ref.name)
                      .map(field => FieldTarget(struct.name, field.name))
                  case None => None
              case None =>
                val resolved =
                  ref.sourceId
                    .orElse(ref.resolvedId)
                    .flatMap(module.resolvables.lookup)
                    .flatMap(valueTargetFromResolvable)
                resolved.orElse {
                  val candidates = ref.candidateIds.flatMap(module.resolvables.lookup)
                  if candidates.size == 1 then valueTargetFromResolvable(candidates.head)
                  else None
                }

      case app: App =>
        findReferenceTargetInApp(app, line, col, module)

      case application: FnTypeApp =>
        application.args.iterator
          .flatMap(findReferenceTargetInType(_, line, col, module))
          .nextOption()
          .orElse {
            Option
              .when(termContains(application.fn, line, col))(application.fn)
              .flatMap(findReferenceTargetInTerm(_, line, col, module))
          }

      case binding: BindOwnership =>
        findReferenceTargetInExpr(binding.initializer, line, col, module)
          .orElse(findReferenceTargetInExpr(binding.body, line, col, module))
          .orElse(
            findReferenceTargetInParams(
              List(binding.valueParam, binding.witnessParam),
              line,
              col,
              module
            )
          )

      case yielded: YieldOwnership =>
        findReferenceTargetInExpr(yielded.value, line, col, module)
          .orElse(findReferenceTargetInExpr(yielded.owns, line, col, module))

      case cond: Cond =>
        findReferenceTargetInExpr(cond.cond, line, col, module) match
          case some @ Some(_) => some
          case None =>
            findReferenceTargetInExpr(cond.ifTrue, line, col, module) match
              case some @ Some(_) => some
              case None => findReferenceTargetInExpr(cond.ifFalse, line, col, module)

      case lambda: Lambda =>
        findReferenceTargetInConstraints(lambda.constraints, line, col, module)
          .orElse(lambda.typeAsc.flatMap(findReferenceTargetInType(_, line, col, module)))
          .orElse(findReferenceTargetInExpr(lambda.body, line, col, module))
          .orElse(findReferenceTargetInParams(lambda.params, line, col, module))

      case group: TermGroup =>
        findReferenceTargetInExpr(group.inner, line, col, module)

      case tuple: Tuple =>
        tuple.elements.toList.collectFirst {
          case e if containsPosition(e, line, col) =>
            findReferenceTargetInExpr(e, line, col, module)
        }.flatten

      case d: Destruction =>
        findReferenceTargetInExpr(d.operand, line, col, module)

      case expr: Expr =>
        findReferenceTargetInExpr(expr, line, col, module)

      case inv: InvalidExpression =>
        findReferenceTargetInExpr(inv.originalExpr, line, col, module)

      case _: ParseTermError =>
        None

      case _ =>
        None

  private def findReferenceTargetInApp(
    app:    App,
    line:   Int,
    col:    Int,
    module: Module
  ): Option[ReferenceTarget] =
    app.writtenAscriptions
      .find(containsPosition(_, line, col))
      .flatMap(findReferenceTargetInType(_, line, col, module))
      .orElse {
        if termContains(app.arg, line, col) then
          findReferenceTargetInExpr(app.arg, line, col, module)
        else
          app.fn match
            case ref: Ref if termContains(ref, line, col) =>
              findReferenceTargetInTerm(ref, line, col, module)
            case innerApp: App if termContains(innerApp, line, col) =>
              findReferenceTargetInApp(innerApp, line, col, module)
            case lambda: Lambda if containsOrInvalid(lambda, line, col) =>
              findReferenceTargetInTerm(lambda, line, col, module)
            case _ => None
      }

  /** Selects the symbol referenced by a parameter name or its written type. Lowered local bindings
    * have name-only parameter spans, so annotation lookup uses each type's own span.
    */
  private def findReferenceTargetInParams(
    params: List[FnParam],
    line:   Int,
    col:    Int,
    module: Module
  ): Option[ReferenceTarget] =
    params.iterator
      .map { p =>
        p.typeAsc.flatMap(findReferenceTargetInType(_, line, col, module)).orElse {
          Option
            .when(containsPosition(p.nameNode, line, col))(p)
            .flatMap(valueTargetFromResolvable)
        }
      }
      .collectFirst { case Some(target) => target }

  private def findReferenceTargetInType(
    typeSpec: Type,
    line:     Int,
    col:      Int,
    module:   Module
  ): Option[ReferenceTarget] =
    if !containsPosition(typeSpec, line, col) then None
    else
      typeSpec match
        case variable: TypeVariable => variableTarget(variable, module)
        case tr:       TypeRef =>
          typeTargetFromRef(tr, module)

        case fn: TypeFn =>
          fn.paramTypes
            .collectFirst {
              case t if containsPosition(t, line, col) =>
                findReferenceTargetInType(t, line, col, module)
            }
            .flatten
            .orElse(findReferenceTargetInType(fn.returnType, line, col, module))

        case TypeTuple(_, elements) =>
          elements.collectFirst {
            case t if containsPosition(t, line, col) =>
              findReferenceTargetInType(t, line, col, module)
          }.flatten

        case TypeOpenRecord(_, fields) =>
          fields.collectFirst {
            case (_, t) if containsPosition(t, line, col) =>
              findReferenceTargetInType(t, line, col, module)
          }.flatten

        case ts: TypeStruct =>
          findReferenceTargetInStructFields(ts, line, col, module)

        case NativeStruct(_, fields, _, _) =>
          fields.collectFirst {
            case (_, t) if containsPosition(t, line, col) =>
              findReferenceTargetInType(t, line, col, module)
          }.flatten

        case TypeArray(_, element) => findReferenceTargetInType(element, line, col, module)
        case TypeApplication(_, base, args) =>
          findReferenceTargetInType(base, line, col, module).orElse {
            args.collectFirst {
              case t if containsPosition(t, line, col) =>
                findReferenceTargetInType(t, line, col, module)
            }.flatten
          }

        case Union(_, types) =>
          types.collectFirst {
            case t if containsPosition(t, line, col) =>
              findReferenceTargetInType(t, line, col, module)
          }.flatten

        case Intersection(_, types) =>
          types.collectFirst {
            case t if containsPosition(t, line, col) =>
              findReferenceTargetInType(t, line, col, module)
          }.flatten

        case TypeGroup(_, types) =>
          types.collectFirst {
            case t if containsPosition(t, line, col) =>
              findReferenceTargetInType(t, line, col, module)
          }.flatten

        case TypeRefinement(_, _, expr) =>
          findReferenceTargetInExpr(expr, line, col, module)

        case error: TypeResolutionError =>
          findReferenceTargetInType(error.originalType, line, col, module)

        case _ =>
          None

  private def collectReferences(
    module:             Module,
    target:             ReferenceTarget,
    includeDeclaration: Boolean
  ): List[SrcSpan] =
    SourceDeclarations
      .members(module)
      .flatMap(collectReferencesInMember(_, target, includeDeclaration, module))

  private def collectReferencesInMember(
    member:             Member,
    target:             ReferenceTarget,
    includeDeclaration: Boolean,
    module:             Module
  ): List[SrcSpan] =
    member match
      case protocol: Protocol =>
        val declaration = target match
          case value: ValueTarget if includeDeclaration && protocol.id.contains(value.id) =>
            protocol.nameNode.spanOpt.toList
          case _ => Nil
        declaration ++ collectReferencesInType(protocol.typeParameter, target, module) ++
          collectReferencesInConstraints(protocol.constraints, target) ++
          protocol.signatures.flatMap(
            collectReferencesInMember(_, target, includeDeclaration, module)
          )
      case signature: ProtocolSignature =>
        val declaration = target match
          case value: ValueTarget if includeDeclaration && signature.id.contains(value.id) =>
            signature.nameNode.spanOpt.toList
          case _ => Nil
        declaration ++ collectReferencesInParams(
          signature.params,
          target,
          includeDeclaration,
          module
        ) ++
          collectReferencesInType(signature.returnType, target, module) ++
          collectReferencesInConstraints(signature.constraints, target)
      case instance: ProtocolInstance =>
        val reference = target match
          case value: ValueTarget if includeDeclaration && instance.id.contains(value.id) =>
            instance.protocol.nameNode.spanOpt.toList
          case value: ValueTarget if instance.protocol.resolvedId.contains(value.id) =>
            instance.protocol.nameNode.spanOpt.toList
          case _ => Nil
        reference ++ collectReferencesInType(instance.concreteType, target, module) ++
          instance.members.flatMap(member =>
            collectReferencesInMember(member.binding, target, includeDeclaration, module)
          )
      case bnd: Bnd =>
        val declSpan =
          if includeDeclaration then
            target match
              case value: ValueTarget if bnd.id.contains(value.id) =>
                spanForResolvable(bnd, module).toList
              case _ => Nil
          else Nil
        val typeRefs  = bnd.typeAsc.toList.flatMap(collectReferencesInType(_, target, module))
        val valueRefs = collectReferencesInExpr(bnd.value, target, includeDeclaration, module)
        declSpan ++ typeRefs ++ valueRefs

      case td: TypeDef =>
        val declSpan =
          if includeDeclaration then
            target match
              case TypeTarget(targetId) if td.id.contains(targetId) =>
                spanForResolvable(td, module).toList
              case _ => Nil
          else Nil
        val typeRefs = td.typeSpec.toList.flatMap(collectReferencesInType(_, target, module))
        declSpan ++ typeRefs

      case ta: TypeAlias =>
        val declSpan =
          if includeDeclaration then
            target match
              case TypeTarget(targetId) if ta.id.contains(targetId) =>
                spanForResolvable(ta, module).toList
              case _ => Nil
          else Nil
        val typeRefs = collectReferencesInType(ta.typeRef, target, module)
        declSpan ++ typeRefs

      case ts: TypeStruct =>
        val declSpan =
          if includeDeclaration then
            target match
              case TypeTarget(targetId) if ts.id.contains(targetId) =>
                spanForResolvable(ts, module).toList
              case _ => Nil
          else Nil
        val fieldDecls =
          if includeDeclaration then
            target match
              case FieldTarget(structName, fieldName) if structName == ts.name =>
                ts.fields.toList.flatMap {
                  case field if field.name == fieldName => field.spanOpt.toList
                  case _ => Nil
                }
              case _ => Nil
          else Nil
        val fieldTypes =
          ts.fields.toList.flatMap(field => collectReferencesInType(field.typeSpec, target, module))
        declSpan ++ fieldDecls ++ fieldTypes

      case dm: DuplicateMember =>
        collectReferencesInMember(dm.originalMember, target, includeDeclaration, module)

      case im: InvalidMember =>
        collectReferencesInMember(im.originalMember, target, includeDeclaration, module)

      case _ => Nil

  private def collectReferencesInExpr(
    expr:               Expr,
    target:             ReferenceTarget,
    includeDeclaration: Boolean,
    module:             Module
  ): List[SrcSpan] =
    expr.terms.flatMap(collectReferencesInTerm(_, target, includeDeclaration, module)) ++
      expr.typeAsc.toList.flatMap(collectReferencesInType(_, target, module))

  private def collectReferencesInTerm(
    term:               Term,
    target:             ReferenceTarget,
    includeDeclaration: Boolean,
    module:             Module
  ): List[SrcSpan] =
    term match
      case ref: Ref =>
        val qualifierRefs =
          ref.qualifier.toList.flatMap(
            collectReferencesInTerm(_, target, includeDeclaration, module)
          )
        val typeRefs = writtenRefTypes(ref).flatMap(collectReferencesInType(_, target, module))
        val refSpan =
          if ref.source.isFromSource && matchesReferenceTarget(ref, target, module) then
            ref.spanOpt.toList
          else Nil
        qualifierRefs ++ typeRefs ++ refSpan

      case app: App =>
        collectReferencesInApp(app, target, includeDeclaration, module)

      case application: FnTypeApp =>
        collectReferencesInTerm(application.fn, target, includeDeclaration, module) ++
          application.args.flatMap(collectReferencesInType(_, target, module))

      case binding: BindOwnership =>
        collectReferencesInParams(
          List(binding.valueParam, binding.witnessParam),
          target,
          includeDeclaration,
          module
        ) ++ collectReferencesInExpr(binding.initializer, target, includeDeclaration, module) ++
          collectReferencesInExpr(binding.body, target, includeDeclaration, module)

      case yielded: YieldOwnership =>
        collectReferencesInExpr(yielded.value, target, includeDeclaration, module) ++
          collectReferencesInExpr(yielded.owns, target, includeDeclaration, module)

      case cond: Cond =>
        collectReferencesInExpr(cond.cond, target, includeDeclaration, module) ++
          collectReferencesInExpr(cond.ifTrue, target, includeDeclaration, module) ++
          collectReferencesInExpr(cond.ifFalse, target, includeDeclaration, module)

      case lambda: Lambda =>
        collectReferencesInParams(lambda.params, target, includeDeclaration, module) ++
          lambda.typeAsc.toList.flatMap(collectReferencesInType(_, target, module)) ++
          collectReferencesInExpr(lambda.body, target, includeDeclaration, module) ++
          collectReferencesInConstraints(lambda.constraints, target)

      case group: TermGroup =>
        collectReferencesInExpr(group.inner, target, includeDeclaration, module)

      case tuple: Tuple =>
        tuple.elements.toList.flatMap(
          collectReferencesInExpr(_, target, includeDeclaration, module)
        )

      case d: Destruction =>
        collectReferencesInExpr(d.operand, target, includeDeclaration, module)

      case expr: Expr =>
        collectReferencesInExpr(expr, target, includeDeclaration, module)

      case inv: InvalidExpression =>
        collectReferencesInExpr(inv.originalExpr, target, includeDeclaration, module)

      case _ =>
        Nil

  private def collectReferencesInApp(
    app:                App,
    target:             ReferenceTarget,
    includeDeclaration: Boolean,
    module:             Module
  ): List[SrcSpan] =
    val argRefs = collectReferencesInExpr(app.arg, target, includeDeclaration, module)
    val fnRefs = app.fn match
      case ref: Ref =>
        collectReferencesInTerm(ref, target, includeDeclaration, module)
      case innerApp: App =>
        collectReferencesInApp(innerApp, target, includeDeclaration, module)
      case lambda: Lambda =>
        collectReferencesInTerm(lambda, target, includeDeclaration, module)
    val typeRefs = app.writtenAscriptions.flatMap(
      collectReferencesInType(_, target, module)
    )
    argRefs ++ fnRefs ++ typeRefs

  private def collectReferencesInParams(
    params:             List[FnParam],
    target:             ReferenceTarget,
    includeDeclaration: Boolean,
    module:             Module
  ): List[SrcSpan] =
    params.flatMap { param =>
      val declSpan =
        if includeDeclaration then
          target match
            case value: ValueTarget if param.id.contains(value.id) =>
              spanForResolvable(param, module).toList
            case _ => Nil
        else Nil
      val typeRefs = param.typeAsc.toList.flatMap(collectReferencesInType(_, target, module))
      declSpan ++ typeRefs
    }

  private def collectReferencesInType(
    typeSpec: Type,
    target:   ReferenceTarget,
    module:   Module
  ): List[SrcSpan] =
    typeSpec match
      case tpe if !tpe.source.isFromSource => Nil
      case variable: TypeVariable =>
        target match
          case binder: VariableTarget if variable.resolvedId.contains(binder.id) =>
            variable.spanOpt.toList
          case _ => Nil
      case tr: TypeRef =>
        if matchesTypeTarget(tr, target, module) then tr.spanOpt.toList else Nil

      case fn: TypeFn =>
        fn.paramTypes.toList.flatMap(collectReferencesInType(_, target, module)) ++
          collectReferencesInType(fn.returnType, target, module)

      case TypeTuple(_, elements) =>
        elements.flatMap(collectReferencesInType(_, target, module))

      case TypeOpenRecord(_, fields) =>
        fields.flatMap { case (_, t) => collectReferencesInType(t, target, module) }

      case ts: TypeStruct =>
        ts.fields.toList.flatMap(field => collectReferencesInType(field.typeSpec, target, module))

      case NativeStruct(_, fields, _, _) =>
        fields.flatMap { case (_, t) => collectReferencesInType(t, target, module) }

      case TypeArray(_, element) => collectReferencesInType(element, target, module)
      case TypeApplication(_, base, args) =>
        collectReferencesInType(base, target, module) ++
          args.flatMap(collectReferencesInType(_, target, module))

      case Union(_, types) =>
        types.flatMap(collectReferencesInType(_, target, module))

      case Intersection(_, types) =>
        types.flatMap(collectReferencesInType(_, target, module))

      case TypeGroup(_, types) =>
        types.flatMap(collectReferencesInType(_, target, module))

      case TypeRefinement(_, _, expr) =>
        collectReferencesInExpr(expr, target, includeDeclaration = false, module)

      case error: TypeResolutionError =>
        collectReferencesInType(error.originalType, target, module)

      case _ =>
        Nil

  private def matchesReferenceTarget(
    ref:    Ref,
    target: ReferenceTarget,
    module: Module
  ): Boolean =
    target match
      case value: ValueTarget =>
        val targetIds = value.implementationIds + value.id
        ref.qualifier.isEmpty && (
          ref.sourceId.orElse(ref.resolvedId).exists(targetIds.contains) ||
            (ref.resolvedId.isEmpty && ref.candidateIds.exists(targetIds.contains))
        )

      case FieldTarget(structName, fieldName) =>
        ref.qualifier match
          case Some(qualifier) =>
            ref.name == fieldName &&
            qualifier.typeSpec.flatMap(resolveStructType(_, module)).exists(_.name == structName)
          case None => false

      case _ => false

  private def matchesTypeTarget(
    typeRef: TypeRef,
    target:  ReferenceTarget,
    module:  Module
  ): Boolean =
    target match
      case TypeTarget(targetId) =>
        typeRef.resolvedId.contains(targetId) ||
        (typeRef.resolvedId.isEmpty && module.resolvables
          .lookupType(targetId)
          .exists(_.name == typeRef.name))
      case _ => false

  private def valueTargetFromResolvable(resolvable: Resolvable): Option[ValueTarget] =
    resolvable match
      case bnd:   Bnd if bnd.source == SourceOrigin.Synth => None
      case param: FnParam if param.source == SourceOrigin.Synth => None
      case _ => resolvable.id.map(ValueTarget(_))

  private def typeTargetFromRef(ref: TypeRef, module: Module): Option[ReferenceTarget] =
    ref.resolvedId
      .map(TypeTarget(_))
      .orElse(typeDeclarationByName(ref.name, module).flatMap(_.id).map(TypeTarget(_)))

  /** Collect all symbols in a module for workspace/symbol. Uses indexes, skips stdlib. */
  def collectSymbols(module: Module, uri: String): List[SymbolInformation] =
    val instanceOperators = module.members
      .collect { case instance: ProtocolInstance => instance }
      .flatMap(_.members)
      .filter(_.origin == BindingOrigin.Operator)
      .flatMap(_.binding.id)
      .toSet
    val valueSymbols = module.resolvables.resolvables.values.toList.collect {
      case protocol: Protocol if protocol.source.isFromSource =>
        protocol.nameNode.spanOpt.map(span =>
          SymbolInformation(
            protocol.name,
            SymbolKind.Interface,
            Location(uri, Range.fromSrcSpan(span))
          )
        )
      case signature: ProtocolSignature if signature.source.isFromSource =>
        val kind =
          if signature.meta.origin == BindingOrigin.Operator then SymbolKind.Operator
          else SymbolKind.Function
        signature.nameNode.spanOpt.map(span =>
          SymbolInformation(signature.name, kind, Location(uri, Range.fromSrcSpan(span)))
        )
      case bnd: Bnd if !isStdlib(bnd.id) && bnd.source.isFromSource =>
        val isFunction = bnd.value.terms.headOption.exists(_.isInstanceOf[Lambda])
        val isOperator = bnd.meta.exists(_.origin == BindingOrigin.Operator) ||
          bnd.id.exists(instanceOperators.contains)
        val kind =
          if isOperator then SymbolKind.Operator
          else if isFunction then SymbolKind.Function
          else SymbolKind.Variable
        bnd.spanOpt.map(span =>
          val name = DeclarationQueries.sourceName(bnd)
          SymbolInformation(name, kind, Location(uri, Range.fromSrcSpan(span)))
        )
    }.flatten

    val typeSymbols = module.resolvables.resolvableTypes.values.toList.collect {
      case ts: TypeStruct if !isStdlib(ts.id) =>
        ts.spanOpt.map(span =>
          SymbolInformation(ts.name, SymbolKind.Struct, Location(uri, Range.fromSrcSpan(span)))
        )
      case td: TypeDef if !isStdlib(td.id) =>
        td.spanOpt.map(span =>
          SymbolInformation(
            td.name,
            SymbolKind.TypeParameter,
            Location(uri, Range.fromSrcSpan(span))
          )
        )
      case ta: TypeAlias if !isStdlib(ta.id) =>
        ta.spanOpt.map(span =>
          SymbolInformation(
            ta.name,
            SymbolKind.TypeParameter,
            Location(uri, Range.fromSrcSpan(span))
          )
        )
    }.flatten

    valueSymbols ++ typeSymbols

  private def isStdlib(id: Option[String]): Boolean =
    id.exists(_.startsWith("stdlib::"))

  /** Format a type for display in hover. */
  def formatType(typeSpec: Option[Type]): String =
    typeSpec match
      case None => "unknown"
      case Some(t) => formatTypeInner(t)

  private def formatTypeInner(t: Type): String =
    t match
      case TypeRef(_, name, _, _) => name

      case TypeFn(_, params, ret) =>
        def component(tpe: Type): String = tpe match
          case _: TypeFn => s"(${formatTypeInner(tpe)})"
          case _ => formatTypeInner(tpe)

        val inputs = params.toList.map(p => p.evaluation.prefix + component(p.tpe))
        (inputs :+ component(ret)).mkString(" -> ")

      case TypeTuple(_, elements) =>
        elements.map(formatTypeInner).mkString("(", ", ", ")")

      case TypeOpenRecord(_, fields) =>
        val fieldStr = fields.map { case (n, t) => s"$n: ${formatTypeInner(t)}" }.mkString(", ")
        s"{ $fieldStr }"

      case ts: TypeStruct =>
        ts.name

      case TypeUnit(_) => "Unit"

      case TypeVariable(_, name, _) => name

      case TypeScheme(_, vars, body) =>
        if vars.isEmpty then formatTypeInner(body)
        else s"∀${vars.map(_.name).mkString(" ")}. ${formatTypeInner(body)}"

      case Union(_, types) =>
        types.map(formatTypeInner).mkString(" | ")

      case Intersection(_, types) =>
        types.map(formatTypeInner).mkString(" & ")

      case TypeArray(_, element) =>
        element match
          case _: TypeFn | _: TypeArray => s"Array (${formatTypeInner(element)})"
          case _ => s"Array ${formatTypeInner(element)}"
      case TypeApplication(_, base, args) =>
        s"${formatTypeInner(base)} ${args.map(formatTypeInner).mkString(" ")}"

      case TypeGroup(_, types) =>
        types.map(formatTypeInner).mkString("(", " ", ")")

      case NativePrimitive(_, llvm, _, _) => s"@metal:repr[t=$llvm]"

      case NativePointer(_, llvm, _, _) => s"@metal:repr[t=*$llvm]"

      case NativeStruct(_, fields, _, _) =>
        val fieldStr = fields.map { case (n, t) => s"$n: ${formatTypeInner(t)}" }.mkString(", ")
        s"@metal:repr { $fieldStr }"

      case TypeRefinement(_, id, _) =>
        id.map(i => s"$i refined").getOrElse("refined")

      case error: TypeResolutionError =>
        s"invalid(${formatTypeInner(error.originalType)})"

      case _: ParseTypeError => "malformed type"
