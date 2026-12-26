package mml.mmlclib.util.prettyprint.ast

import mml.mmlclib.ast.*

def visibilityToString(visibility: Visibility): String =
  visibility match
    case Visibility.Public => "pub"
    case Visibility.Protected => "prot"
    case Visibility.Private => "priv"

/** Extract a simple name representation from a TypeSpec */
def typeSpecToSimpleName(typeSpec: Type): String =
  typeSpec match
    case TypeRef(_, name, _, _) => name
    case NativePrimitive(_, llvmType, _, _) => s"@metal:repr[t=$llvmType]"
    case NativePointer(_, llvmType, _, _) => s"@metal:repr[t=*$llvmType]"
    case NativeStruct(_, fields, _, _) => s"@metal:repr {${fields.size} fields}"
    case TypeUnit(_) => "Unit"
    case TypeFn(_, params, ret) =>
      val inputs = params.toList.map(p => p.evaluation.prefix + typeSpecToSimpleName(p.tpe))
      s"(${inputs.mkString(" -> ")}) -> ${typeSpecToSimpleName(ret)}"
    case TypeGroup(_, types) => types.map(typeSpecToSimpleName).mkString("(", ", ", ")")
    case TypeTuple(_, elems) => s"(${elems.map(typeSpecToSimpleName).mkString(", ")})"
    case _ => typeSpec.getClass.getSimpleName

def prettyPrintMember(
  member:          Member,
  indent:          Int,
  showSourceSpans: Boolean = false,
  showTypes:       Boolean = false
): String =
  val indentStr = "  " * indent
  member match {
    case protocol: Protocol =>
      val source      = if showSourceSpans then printSourceOrigin(protocol.source) else ""
      val constraints = prettyPrintConstraints(protocol.constraints, indent + 1)
      s"${indentStr}Protocol ${protocol.name} ${protocol.typeParameter.name}$source$constraints\n" +
        protocol.signatures
          .map(prettyPrintMember(_, indent + 1, showSourceSpans, showTypes))
          .mkString("\n")

    case signature: ProtocolSignature =>
      val source = if showSourceSpans then printSourceOrigin(signature.source) else ""
      val params = prettyPrintParams(signature.params, indent + 1, showSourceSpans, showTypes)
      val result =
        prettyPrintTypeSpec(Some(signature.returnType), showSourceSpans, showTypes, indent + 1)
      val variables   = prettyPrintTypeParams(signature.typeParams, indent + 1)
      val constraints = prettyPrintConstraints(signature.constraints, indent + 1)
      s"${indentStr}Signature ${signature.meta.originalName}$source ($params): $result" +
        variables + constraints

    case instance: ProtocolInstance =>
      val source = if showSourceSpans then printSourceOrigin(instance.source) else ""
      val concreteType =
        prettyPrintTypeSpec(Some(instance.concreteType), showSourceSpans, showTypes, indent + 1)
      s"${indentStr}Instance ${instance.protocol.nameNode.value} $concreteType$source\n" +
        instance.members
          .map(member => prettyPrintMember(member.binding, indent + 1, showSourceSpans, showTypes))
          .mkString("\n")

    case ParsingMemberError(span, message, failedCode) =>
      val spanStr = if showSourceSpans then printSourceOrigin(span) else ""
      s"${indentStr}MemberError $spanStr\n" +
        s"""${indentStr}  "${mml.mmlclib.util.error.print.syntaxMessage(message)}"""".stripMargin +
        failedCode.map(code => s"\n${indentStr}  $code").getOrElse("")

    case ParsingIdError(span, message, failedCode, invalidId) =>
      val spanStr = if showSourceSpans then printSourceOrigin(span) else ""
      s"${indentStr}IdError $spanStr\n" +
        s"""${indentStr}  "${mml.mmlclib.util.error.print.syntaxMessage(message)}"""".stripMargin +
        failedCode.map(code => s"\n${indentStr}  $code").getOrElse("")

    case bnd: Bnd =>
      val spanStr = if showSourceSpans then printSourceOrigin(bnd.source) else ""
      val typeStr =
        if showTypes then
          s"\n${indentStr}  typeSpec: ${prettyPrintTypeSpec(bnd.typeSpec, showSourceSpans, showTypes, indent + 1)}\n" +
            s"${indentStr}  typeAsc: ${prettyPrintTypeSpec(bnd.typeAsc, showSourceSpans, showTypes, indent + 1)}"
        else ""
      val visStr = visibilityToString(bnd.visibility)

      // For bindings with meta (functions/operators), show additional info
      val metaStr = bnd.meta match
        case Some(meta) =>
          val originStr = meta.origin match
            case BindingOrigin.Function => "fn"
            case BindingOrigin.Operator => "op"
            case BindingOrigin.Constructor => "constructor"
            case BindingOrigin.Destructor => "destructor"
          val nameStr =
            if meta.originalName != bnd.name then s" (${meta.originalName})" else ""
          val arityStr = meta.arity match
            case CallableArity.Nullary => "nullary"
            case CallableArity.Unary => "unary"
            case CallableArity.Binary => "binary"
            case CallableArity.Nary(nParams) => s"nary($nParams)"
          val assocStr = meta.associativity
            .map {
              case Associativity.Left => "left"
              case Associativity.Right => "right"
            }
            .getOrElse("none")
          s" [$originStr $arityStr prec=${meta.precedence} assoc=$assocStr]$nameStr"
        case None => ""

      s"${indentStr}$visStr Bnd ${bnd.name}$metaStr$spanStr$typeStr\n" +
        // bnd.docComment.map(doc => s"${prettyPrintDocComment(doc, indent + 2)}\n").getOrElse("") +
        prettyPrintExpr(bnd.value, indent + 2, showSourceSpans, showTypes)

    case ta @ TypeAlias(_, _, _, _, _, _, _, _) =>
      val spanStr = if showSourceSpans then printSourceOrigin(ta.source) else ""
      val typeStr =
        if showTypes then
          s"\n${indentStr}  typeSpec: ${prettyPrintTypeSpec(ta.typeSpec)}\n" +
            s"${indentStr}  typeAsc: ${prettyPrintTypeSpec(ta.typeAsc)}\n" +
            s"${indentStr}  typeRef: ${prettyPrintTypeSpec(Some(ta.typeRef))}"
        else ""
      val visStr     = visibilityToString(ta.visibility)
      val targetName = typeSpecToSimpleName(ta.typeRef)

      s"${indentStr}$visStr TypeAlias ${ta.name} -> $targetName$spanStr$typeStr"

    case td @ TypeDef(_, _, _, _, _, _, _) =>
      val spanStr = if showSourceSpans then printSourceOrigin(td.source) else ""
      val typeStr =
        if showTypes then
          s"\n${indentStr}  typeSpec: ${prettyPrintTypeSpec(td.typeSpec, showSourceSpans, showTypes, indent + 1)}\n" +
            s"${indentStr}  typeAsc: ${prettyPrintTypeSpec(td.typeAsc, showSourceSpans, showTypes, indent + 1)}"
        else ""
      val visStr = visibilityToString(td.visibility)
      val nativeStr = td.typeSpec match
        case Some(_: NativeType) => " @metal:repr"
        case _ => ""

      s"${indentStr}$visStr TypeDef ${td.name}$nativeStr$spanStr$typeStr"
    // td.docComment.map(doc => s"\n${prettyPrintDocComment(doc, indent + 2)}").getOrElse("")

    case tr @ TypeStruct(_, _, _, _, _, _) =>
      val spanStr = if showSourceSpans then printSourceOrigin(tr.source) else ""
      val visStr  = visibilityToString(tr.visibility)
      val fieldsStr =
        if tr.fields.isEmpty then "{}"
        else
          val fieldLines = tr.fields
            .map { field =>
              s"${indentStr}  ${field.name}: " +
                s"${prettyPrintTypeSpec(Some(field.typeSpec), showSourceSpans, showTypes, indent + 1)}"
            }
            .mkString(",\n")
          s"{\n$fieldLines\n$indentStr}"
      s"${indentStr}$visStr TypeRecord ${tr.name} $fieldsStr$spanStr"

    case dup: DuplicateMember =>
      val spanStr =
        if showSourceSpans then printSourceOrigin(dup.source)
        else ""
      s"${indentStr}DuplicateMember $spanStr\n" +
        s"${indentStr}  firstOccurrence: ${dup.firstOccurrence.getClass.getSimpleName} ${dup.firstOccurrence match {
            case d: Resolvable => d.name
            case _ => "<unnamed>"
          }}\n" +
        s"${indentStr}  original:\n" +
        prettyPrintMember(dup.originalMember, indent + 2, showSourceSpans, showTypes)

    case inv: InvalidMember =>
      val spanStr = if showSourceSpans then printSourceOrigin(inv.source) else ""
      s"${indentStr}InvalidMember $spanStr\n" +
        s"""${indentStr}  reason: "${mml.mmlclib.util.error.print
            .memberInvalidityMessage(inv.reason)}"\n""" +
        s"${indentStr}  original:\n" +
        prettyPrintMember(inv.originalMember, indent + 2, showSourceSpans, showTypes)
  }

private[ast] def formatParamName(param: FnParam): String =
  val ownership = if param.consuming then "~" else ""
  s"${param.evaluation.prefix}$ownership${param.name}"

def prettyPrintParams(
  params:          Seq[FnParam],
  indent:          Int,
  showSourceSpans: Boolean = false,
  showTypes:       Boolean = false
): String =
  val indentStr = "  " * indent
  params
    .map: p =>
      val spanStr = if showSourceSpans then printSourceOrigin(p.source) else ""
      val typeStr =
        if showTypes then
          s"\n${indentStr}  typeSpec: ${prettyPrintTypeSpec(p.typeSpec)}\n" +
            s"${indentStr}  typeAsc: ${prettyPrintTypeSpec(p.typeAsc)}"
        else ""
      s"${formatParamName(p)}$spanStr$typeStr"
    .mkString(", ")
