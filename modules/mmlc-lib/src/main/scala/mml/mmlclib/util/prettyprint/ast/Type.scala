package mml.mmlclib.util.prettyprint.ast

import mml.mmlclib.ast.*
import mml.mmlclib.util.error.print.diagnosticMessage

def prettyPrintTypeSpec(
  typeSpec:        Option[Type],
  showSourceSpans: Boolean = false,
  showTypes:       Boolean = false,
  indent:          Int     = 0
): String =
  typeSpec match {
    case Some(TypeRef(sp, name, resolvedId, _)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      val resolvedStr = resolvedId match
        case None => "(unresolved)"
        case Some(id) => s" => $id"
      s"TypeRef $name$spanStr$resolvedStr"

    case Some(TypeArray(_, element)) =>
      "Array " + formatTypeSpecInline(element, showSourceSpans, showTypes)

    case Some(TypeApplication(sp, base, args)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"TypeApplication$spanStr\n" +
        s"  base: ${prettyPrintTypeSpec(Some(base), showSourceSpans, showTypes, indent)}\n" +
        s"  args: ${args.map(arg => prettyPrintTypeSpec(Some(arg), showSourceSpans, showTypes, indent)).mkString(", ")}"

    case Some(tf: TypeFn) =>
      formatTypeSpecInline(tf, showSourceSpans, showTypes)

    case Some(TypeTuple(sp, elements)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"TypeTuple$spanStr\n" +
        s"  elements: ${elements.map(e => prettyPrintTypeSpec(Some(e), showSourceSpans, showTypes, indent)).mkString(", ")}"

    case Some(TypeOpenRecord(sp, fields)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"TypeOpenRecord$spanStr\n" +
        fields
          .map { case (name, tp) =>
            s"  $name: ${prettyPrintTypeSpec(Some(tp), showSourceSpans, showTypes, indent)}"
          }
          .mkString("\n")

    case Some(tr: TypeStruct) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(tr.source)}" else ""
      val visStr  = visibilityToString(tr.visibility)
      val fieldsStr =
        if tr.fields.isEmpty then "{}"
        else
          val indentStr = "  " * (indent + 1)
          val fieldLines = tr.fields
            .map { field =>
              s"$indentStr${field.name}: " +
                s"${prettyPrintTypeSpec(Some(field.typeSpec), showSourceSpans, showTypes, indent + 1)}"
            }
            .mkString(",\n")
          s"{\n$fieldLines\n${"  " * indent}}"
      s"$visStr TypeRecord ${tr.name} $fieldsStr$spanStr"

    case Some(TypeRefinement(sp, id, expr)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"TypeRefinement$spanStr${id.map(i => s" ($i)").getOrElse("")}\n" +
        prettyPrintExpr(expr, 1, showSourceSpans, showTypes)

    case Some(Union(sp, types)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"Union$spanStr\n" +
        types
          .map(t => prettyPrintTypeSpec(Some(t), showSourceSpans, showTypes, indent))
          .mkString(" | ")

    case Some(Intersection(sp, types)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"Intersection$spanStr\n" +
        types
          .map(t => prettyPrintTypeSpec(Some(t), showSourceSpans, showTypes, indent))
          .mkString(" & ")

    case Some(TypeUnit(sp)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"TypeUnit$spanStr"

    case Some(TypeGroup(sp, types)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"TypeGroup$spanStr\n" +
        types
          .map(t => prettyPrintTypeSpec(Some(t), showSourceSpans, showTypes, indent))
          .mkString(", ")

    case Some(error: ParseTypeError) =>
      val spanStr    = if showSourceSpans then s" ${printSourceOrigin(error.source)}" else ""
      val failedCode = error.failedCode.fold("")(code => s"\n  code: $code")
      s"ParseTypeError$spanStr\n  message: ${diagnosticMessage(error)}$failedCode"

    case Some(inv: TypeResolutionError) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(inv.source)}" else ""
      val label = inv match
        case _: RecursiveArrayAliasError => "RecursiveArrayAliasError"
        case _: UndefinedTypeError => "UndefinedTypeError"
        case _: AmbiguousTypeError => "AmbiguousTypeError"
      s"$label$spanStr\n" +
        s"  original: ${prettyPrintTypeSpec(Some(inv.originalType), showSourceSpans, showTypes, indent)}"

    case Some(NativePrimitive(sp, llvmType, _, _)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"@metal:repr[t=$llvmType]$spanStr"

    case Some(NativePointer(sp, llvmType, _, _)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"@metal:repr[t=*$llvmType]$spanStr"

    case Some(NativeStruct(sp, fields, _, _)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      if fields.isEmpty then s"@metal:repr {}$spanStr"
      else
        val indentStr = "  " * (indent + 1)
        val fieldStrs = fields
          .map { case (name, tp) =>
            s"$indentStr$name: ${prettyPrintTypeSpec(Some(tp), showSourceSpans, showTypes, indent + 1)}"
          }
          .mkString(",\n")
        s"@metal:repr {\n$fieldStrs\n${"  " * indent}}$spanStr"

    case Some(TypeVariable(sp, name, _)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"$name$spanStr"

    case Some(TypeScheme(sp, vars, bodyType)) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      val varsStr = if vars.nonEmpty then s"∀${vars.map(_.name).mkString(" ")}. " else ""
      s"$varsStr${prettyPrintTypeSpec(Some(bodyType), showSourceSpans, showTypes, indent)}$spanStr"

    case None =>
      "None"

    case _ => ???

  }

private def formatTypeSpecInline(
  typeSpec:        Type,
  showSourceSpans: Boolean,
  showTypes:       Boolean
): String =
  typeSpec match
    case tf: TypeFn =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(tf.source)}" else ""
      s"${formatTypeFnInline(tf, showSourceSpans, showTypes)}$spanStr"
    case TypeGroup(sp, types) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      val inner   = types.map(formatTypeSpecInline(_, showSourceSpans, showTypes)).mkString(", ")
      s"($inner)$spanStr"
    case TypeScheme(sp, vars, bodyType) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      val varsStr = if vars.nonEmpty then s"∀${vars.map(_.name).mkString(" ")}. " else ""
      s"$varsStr${formatTypeSpecInline(bodyType, showSourceSpans, showTypes)}$spanStr"
    case TypeRef(sp, name, resolvedId, _) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      val resolvedStr = resolvedId match
        case None => "(unresolved)"
        case Some(id) => s" => $id"
      s"TypeRef $name$spanStr$resolvedStr"
    case TypeUnit(sp) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"Unit$spanStr"
    case TypeVariable(sp, name, _) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"$name$spanStr"
    case NativePrimitive(sp, llvmType, _, _) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"@metal:repr[t=$llvmType]$spanStr"
    case NativePointer(sp, llvmType, _, _) =>
      val spanStr = if showSourceSpans then s" ${printSourceOrigin(sp)}" else ""
      s"@metal:repr[t=*$llvmType]$spanStr"
    case other =>
      prettyPrintTypeSpec(Some(other), showSourceSpans, showTypes)

private def formatTypeFnInline(
  typeFn:          TypeFn,
  showSourceSpans: Boolean,
  showTypes:       Boolean
): String =
  val paramsStr =
    typeFn.parameters
      .map(p => p.evaluation.prefix + formatArrowParamType(p.tpe, showSourceSpans, showTypes))
      .toList
      .mkString(" -> ")
  val returnStr = formatArrowReturnType(typeFn.returnType, showSourceSpans, showTypes)
  s"$paramsStr -> $returnStr"

private def formatArrowParamType(
  typeSpec:        Type,
  showSourceSpans: Boolean,
  showTypes:       Boolean
): String =
  typeSpec match
    case _: TypeFn | _: TypeScheme | _: Union | _: Intersection | _: TypeRefinement =>
      s"(${formatTypeSpecInline(typeSpec, showSourceSpans, showTypes)})"
    case _ =>
      formatTypeSpecInline(typeSpec, showSourceSpans, showTypes)

private def formatArrowReturnType(
  typeSpec:        Type,
  showSourceSpans: Boolean,
  showTypes:       Boolean
): String =
  typeSpec match
    case _: Union | _: Intersection | _: TypeRefinement | _: TypeScheme =>
      s"(${formatTypeSpecInline(typeSpec, showSourceSpans, showTypes)})"
    case _ =>
      formatTypeSpecInline(typeSpec, showSourceSpans, showTypes)

/** Lists quantified variables in the order used for explicit type arguments. */
def prettyPrintTypeParams(variables: List[TypeVariable], indent: Int): String =
  if variables.isEmpty then ""
  else s"\n${"  " * indent}typeParams: ${variables.map(_.name).mkString(", ")}"

/** Formats the requirements carried by a declaration in signature order. */
def prettyPrintConstraints(constraints: List[TypeVariableConstraints], indent: Int): String =
  val indentStr = "  " * indent
  constraints.map { entry =>
    val names = entry.constraints.map(_.nameNode.value).mkString(" & ")
    s"\n${indentStr}where ${entry.variable.name}: $names"
  }.mkString
