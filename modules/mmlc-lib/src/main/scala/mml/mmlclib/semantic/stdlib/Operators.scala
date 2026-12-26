package mml.mmlclib.semantic.stdlib

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.semantic.{BindingIds, ResolvablesIndexer}

/** Inject Num and its concrete Int, Float, and Double instances alongside the free integer and
  * Boolean operators. ProtocolChecker validates and lowers these instances exactly as source
  * instances. For example, `1 + 2`, `1.0 + 2.0`, and `1.0D + 2.0D` resolve through Num's binary +
  * signature.
  */
def injectStandardOperators(module: Module): Module =
  val parameter = TypeVariable(SourceOrigin.Synth, "T")
  val numeric   = numericOperators(parameter, standardType("Bool"))

  val protocol = standardProtocol(
    "Num",
    parameter,
    numeric.map { definition =>
      val operator = definition.operator
      ProtocolSignature(
        source     = SourceOrigin.Synth,
        nameNode   = Name.synth(operator.name),
        params     = operator.parameters(parameter.some),
        returnType = definition.resultType,
        meta       = operator.metadata
      )
    }
  )

  // Int keeps the standard operator IDs used by compiler-recognized operations such as negation.
  // Float and Double share the floating-point templates, but each takes its implementation IDs from
  // its own instance ID, distinct from Int's and from each other's.
  val integer = numericInstance(
    "Int",
    numeric,
    _.integerTemplate,
    operator => standardOperatorId(operator.name, operator.parameterNames.size)
  )
  val floatingPoint = List("Float", "Double").map { typeName =>
    numericInstance(
      typeName,
      numeric,
      _.floatingPointTemplate,
      operator =>
        BindingIds.instanceMember(stdlibInstanceId("Num", typeName), operator.metadata.mangledName)
    )
  }

  val free = List(
    freeBinary("%", 80, "srem %type %operand1, %operand2", "Int"),
    freeBinary("<<", 55, "shl %type %operand1, %operand2", "Int"),
    freeBinary(">>", 55, "ashr %type %operand1, %operand2", "Int"),
    freeUnary("+", "add %type 0, %operand", "Int"),
    booleanOperator("and", 40, shortCircuitOn = false),
    booleanOperator("or", 30, shortCircuitOn  = true),
    freeUnary("not", "xor %type 1, %operand", "Bool")
  )

  ResolvablesIndexer.refresh(
    module.copy(members = (protocol :: integer :: floatingPoint) ++ free ++ module.members)
  )

/** The exact implementation identity permits MinInt folding only after Int negation is selected. */
private[semantic] val standardIntNegationId: String = standardOperatorId("-", 1)

private def standardOperatorId(name: String, arity: Int): String =
  BindingIds.declaration("stdlib", OpMangling.mangleOp(name, arity))

private case class StandardOperator(
  name:           String,
  precedence:     Int,
  associativity:  Associativity,
  parameterNames: List[String]
):
  def parameters(tpe: Option[Type]): List[FnParam] =
    parameterNames.map(name => FnParam(SourceOrigin.Synth, Name.synth(name), typeAsc = tpe))

  def metadata: BindingMeta =
    BindingMeta(
      kind         = BindingKind.Operator(precedence, associativity),
      arity        = CallableArity.fromParameterCount(parameterNames.size),
      originalName = name,
      mangledName  = OpMangling.mangleOp(name, parameterNames.size)
    )

/** One Num member: its operator syntax, its Num signature's return type (`'T` or `Bool`), and the
  * native templates for the Int instance and for the Float and Double instances.
  */
private case class NumericOperator(
  operator:              StandardOperator,
  resultType:            Type,
  integerTemplate:       String,
  floatingPointTemplate: String
)

private def binaryOperator(name: String, precedence: Int): StandardOperator =
  StandardOperator(name, precedence, Associativity.Left, List("a", "b"))

private def unaryOperator(name: String): StandardOperator =
  StandardOperator(name, 95, Associativity.Right, List("a"))

private def numericOperators(parameter: Type, boolean: Type): List[NumericOperator] =
  val arithmetic = List(
    ("+", 60, "add nsw %type %operand1, %operand2", "fadd %type %operand1, %operand2"),
    ("-", 60, "sub %type %operand1, %operand2", "fsub %type %operand1, %operand2"),
    ("*", 80, "mul nsw %type %operand1, %operand2", "fmul %type %operand1, %operand2"),
    ("/", 80, "sdiv %type %operand1, %operand2", "fdiv %type %operand1, %operand2")
  ).map { (name, precedence, integer, floating) =>
    NumericOperator(binaryOperator(name, precedence), parameter, integer, floating)
  }
  val comparisons = List(
    ("==", "icmp eq %type %operand1, %operand2", "fcmp oeq %type %operand1, %operand2"),
    ("!=", "icmp ne %type %operand1, %operand2", "fcmp une %type %operand1, %operand2"),
    ("<", "icmp slt %type %operand1, %operand2", "fcmp olt %type %operand1, %operand2"),
    (">", "icmp sgt %type %operand1, %operand2", "fcmp ogt %type %operand1, %operand2"),
    ("<=", "icmp sle %type %operand1, %operand2", "fcmp ole %type %operand1, %operand2"),
    (">=", "icmp sge %type %operand1, %operand2", "fcmp oge %type %operand1, %operand2")
  ).map { (name, integer, floating) =>
    NumericOperator(binaryOperator(name, 50), boolean, integer, floating)
  }
  // Floating-point negation computes `0.0 - x` instead of flipping the sign bit, so negating
  // +0.0 or -0.0 yields +0.0.
  val negation = NumericOperator(
    unaryOperator("-"),
    parameter,
    "sub %type 0, %operand",
    "fsub %type 0.0, %operand"
  )
  arithmetic ++ comparisons :+ negation

private def numericInstance(
  typeName:    String,
  definitions: List[NumericOperator],
  template:    NumericOperator => String,
  bindingId:   StandardOperator => String
): ProtocolInstance =
  val members = definitions.map { definition =>
    val operator = definition.operator
    ProtocolInstanceMember(
      binding =
        nativeOperator(operator, template(definition), None, None, bindingId(operator), None),
      origin = BindingOrigin.Operator
    )
  }
  standardInstance("Num", typeName, members)

/** Ordinary conditional bodies defer the right operand through the declared parameter mode. */
private def booleanOperator(name: String, precedence: Int, shortCircuitOn: Boolean): Bnd =
  val source   = SourceOrigin.Synth
  val operator = binaryOperator(name, precedence)
  val boolean  = standardType("Bool").some
  val left     = FnParam(source, Name.synth("a"), typeAsc = boolean)
  val right    = FnParam(source, Name.synth("b"), typeAsc = boolean, evaluation = Evaluation.ByName)

  def read(param: FnParam): Expr = Expr(source, List(Ref(source, param.name)))

  val decided = Expr(source, List(LiteralBool(source, shortCircuitOn, boolean)))
  val condition =
    if shortCircuitOn then Cond(source, read(left), decided, read(right))
    else Cond(source, read(left), read(right), decided)
  val lambda =
    Lambda(source, List(left, right), Expr(source, List(condition)), Nil, typeAsc = boolean)
  Bnd(
    source   = source,
    nameNode = Name.synth(operator.metadata.mangledName),
    value    = Expr(source, List(lambda)),
    typeAsc  = boolean,
    meta     = operator.metadata.some,
    id       = standardOperatorId(name, 2).some
  )

private def freeBinary(name: String, precedence: Int, template: String, typeName: String): Bnd =
  freeOperator(binaryOperator(name, precedence), template, standardType(typeName))

private def freeUnary(name: String, template: String, typeName: String): Bnd =
  freeOperator(unaryOperator(name), template, standardType(typeName))

private def freeOperator(operator: StandardOperator, template: String, tpe: Type): Bnd =
  nativeOperator(
    operator,
    template,
    tpe.some,
    tpe.some,
    standardOperatorId(operator.name, operator.parameterNames.size),
    operator.metadata.some
  )

/** Missing annotations and metadata are supplied by the protocol signature for instance members. */
private def nativeOperator(
  operator:      StandardOperator,
  template:      String,
  parameterType: Option[Type],
  returnType:    Option[Type],
  id:            String,
  metadata:      Option[BindingMeta]
): Bnd =
  val source = SourceOrigin.Synth
  val body   = Expr(source, List(NativeImpl(source, nativeTpl = template.some)))
  val lambda = Lambda(
    source   = source,
    params   = operator.parameters(parameterType),
    body     = body,
    captures = Nil,
    typeAsc  = returnType
  )
  Bnd(
    source   = source,
    nameNode = Name.synth(metadata.fold(operator.name)(_.mangledName)),
    value    = Expr(source, List(lambda)),
    typeAsc  = returnType,
    meta     = metadata,
    id       = id.some
  )
