package mml.mmlclib.grammar

import mml.mmlclib.ast.*
import mml.mmlclib.lsp.AstLookup
import mml.mmlclib.semantic.{SemanticError, TypeError}
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.test.ast.{TXBndLambda, collectUserLambdas}
import mml.mmlclib.util.error.print.{syntaxMessage, typeErrorMessage}
import mml.mmlclib.util.prettyprint.ast.{prettyPrintAst, prettyPrintParams, prettyPrintTypeSpec}

class ByNameSyntaxTests extends BaseEffFunSuite:

  private def parameters(module: Module): List[FnParam] =
    module.members match
      case List(TXBndLambda(lambda)) => lambda.params
      case _ => fail("Expected a single function, operator or lambda binding")

  test("the parameter marker precedes ownership and appears in both declaration printers"):
    parseNotFailed("fn choose(flag: Bool, => ~text: String): String = text;;").map: module =>
      val params = parameters(module)
      assertEquals(params.map(_.evaluation), List(Evaluation.Eager, Evaluation.ByName))
      assertEquals(params.map(_.consuming), List(false, true))
      assertEquals(prettyPrintParams(params, 0), "flag, => ~text")
      assert(prettyPrintAst(module.members.head).contains("=> ~text"))

  test("an operator can have an eager left operand and a by-name right operand"):
    parseNotFailed("op both(x: Bool, => y: Bool): Bool 40 left = y;;").map: module =>
      assertEquals(parameters(module).map(_.evaluation), List(Evaluation.Eager, Evaluation.ByName))

  test("an untyped lambda parameter keeps its mode independently of its annotation"):
    parseNotFailed("let f = { => x -> x };").map: module =>
      val params = parameters(module)
      assertEquals(params.map(_.evaluation), List(Evaluation.ByName))
      assertEquals(params.flatMap(_.typeAsc), Nil)

  test("the lambda separator distinguishes a by-name input from a prefix operator"):
    val code = """
      op => (x: Int): Int 90 right = x;;
      let x = 42;
      let prefix = { => x };
      let deferred = { => x -> x };
    """
    parseNotFailed(code).map: module =>
      val lambdas = collectUserLambdas(module)
      assertEquals(lambdas.map(_.params.map(_.evaluation)), List(Nil, List(Evaluation.ByName)))
      val names = lambdas.head.body.terms.collect { case ref: Ref => ref.name }
      assertEquals(names, List("=>", "x"))

  test("an explicit deferred Unit differs from the implicit nullary input"):
    val code = "fn empty(): Unit = ();; fn delay(=> body: Unit): Unit = body;;"
    semStateNotFailed(code).map: state =>
      val module = state.sourceModule
      val signatures = module.members.collect:
        case binding: Bnd if binding.source.isFromSource =>
          binding.typeSpec.collect { case fn: TypeFn => fn }.getOrElse(fail("Missing signature"))
      assertEquals(
        signatures.map(fn => AstLookup.formatType(Some(fn))),
        List("Unit -> Unit", "=> Unit -> Unit")
      )

  test("protocol and instance declarations retain the marker when the type is inherited"):
    val code = """
      protocol Delay 'T = fn delay(=> value: 'T): 'T; ;
      instance Delay Int = fn delay(=> value) = value;; ;
    """
    semStateNotFailed(code).map: state =>
      val signature = protocolSignature(state.module, "Delay", "delay")
      assertEquals(signature.params.map(_.evaluation), List(Evaluation.ByName))
      val binding =
        protocolImplementation(state.withModule(state.sourceModule), "Delay", "Int", "delay")
      assertEquals(AstLookup.formatType(binding.typeSpec), "=> Int -> Int")

  test("grouped inputs retain their modes across lambda separators and editor formatting"):
    val signature = "Int -> => (Unit -> Bool) -> Bool"
    def source(tpe: String): String = s"let f = { pred: $tpe -> pred };"

    parseNotFailed(source(signature)).flatMap: module =>
      val annotation = parameters(module).head.typeAsc
      val formatted  = AstLookup.formatType(annotation)
      assertEquals(formatted, signature)
      assert(prettyPrintTypeSpec(annotation).contains("=> ("))
      parseNotFailed(source(formatted)).map: reparsed =>
        val function = parameters(reparsed).head.typeAsc.collect { case fn: TypeFn => fn }
        assertEquals(
          function.map(_.parameters.toList.map(_.evaluation)),
          Some(List(Evaluation.Eager, Evaluation.ByName))
        )

  test("a marker cannot replace the parameter name"):
    parseFailed("fn missing(=> : Bool): Bool = true;;")

  private def sourceParameters(state: SemanticResult): List[FnParam] =
    state.module.members
      .collect:
        case TXBndLambda(lambda) if lambda.source.isFromSource => lambda.params
      .flatten

  private def syntaxErrors(state: SemanticResult): List[ParseTypeError] =
    state.errors.collect { case SemanticError.ParseTypeErrorFound(e, _) => e }

  private def nativeErrors(state: SemanticResult): List[TypeError.ByNameNativeParameter] =
    state.errors.collect:
      case SemanticError.TypeCheckingError(error: TypeError.ByNameNativeParameter) => error

  test("a reversed marker reports the expected spelling on the offending tokens"):
    semVisibleState("fn wrong(~ => value: String): String = value;;").map: state =>
      assertEquals(state.errors.size, 1, state.errors.toString)
      assertEquals(
        sourceParameters(state).map(p => (p.consuming, p.evaluation)),
        List((true, Evaluation.ByName))
      )
      val errors = syntaxErrors(state)
      assertEquals(errors.map(_.reason), List(SyntaxError.InvalidParameterOrder("value")))
      assertEquals(errors.head.failedCode, Some("~ =>"))
      assert(syntaxMessage(errors.head.reason).contains("=> ~value"))

  test("a reversed marker keeps independent errors in the annotation"):
    semVisibleState("fn wrong(~ => value: Missing): Int = 1;;").map: state =>
      assertEquals(state.errors.size, 2, state.errors.toString)
      assertEquals(
        syntaxErrors(state).map(_.reason),
        List(SyntaxError.InvalidParameterOrder("value"))
      )
      val missing = state.errors.collect:
        case SemanticError.UndefinedTypeRef(ref, _, _) => ref.name
      assertEquals(missing, List("Missing"))

  List("=> Bool", "Int -> => Bool").foreach: annotation =>
    test(s"a by-name marker cannot decorate a result in $annotation"):
      semState(s"fn wrong(x: $annotation): Bool = true;;").map: state =>
        val errors = syntaxErrors(state)
        assertEquals(errors.map(_.reason), List(SyntaxError.InvalidTypeSyntax))
        assertEquals(errors.head.failedCode, Some(annotation))

  List(
    "fn choose(x: 'T): Int = 1;;" -> "choose (Int -> => Bool)",
    "fn choose(x: 'T, y: 'U): Int = 1;;" -> "choose (Int -> Int) (Int -> => Bool)"
  ).foreach: (definition, call) =>
    test(s"a marked result in $call produces one syntax diagnostic"):
      semVisibleState(s"$definition let bad = $call;").map: state =>
        assertEquals(state.errors.size, 1, state.errors.toString)
        val errors = syntaxErrors(state)
        assertEquals(errors.map(_.reason), List(SyntaxError.InvalidTypeSyntax))
        assertEquals(errors.head.failedCode, Some("Int -> => Bool"))

  test("by-name parameters on foreign functions and native operators identify the declaration"):
    val code = """
      fn foreign(=> input: Int): Int = @metal:ffi;;
      op ***(x: Int, => y: Int): Int 70 left = @metal:tpl["mul %type %operand1, %operand2"];;
    """
    semState(code).map: state =>
      val errors   = nativeErrors(state)
      val expected = sourceParameters(state).filter(p => errors.exists(_.param.id == p.id))
      assertEquals(expected.map(_.name), List("input", "y"))
      assertEquals(expected.flatMap(_.id).distinct.size, 2)
      assertEquals(errors.map(_.param.id), expected.map(_.id))
      assert(errors.forall(_.param.evaluation == Evaluation.ByName))
      assert(errors.forall(e => typeErrorMessage(e).contains("=>")))

  List("@metal:ffi", """@metal:tpl["add i32 %operand, 0"]""").foreach: native =>
    test(s"unused generic local declarations cannot hide by-name inputs on $native"):
      val code = s"fn outer(): Int = fn local(=> x: 'T): 'T = $native;; 1;;"
      semVisibleState(code).map: state =>
        val id = resolvedBindingId(state.module, "outer", "x")
        assertEquals(nativeErrors(state).map(_.param.id), List(Some(id)), state.errors.toString)

  test("a grouped callback alias displays its by-name input in the default summary"):
    parseNotFailed("type Callback = (=> Int -> Int);").map: module =>
      val summary = prettyPrintAst(module.members.head)
      assert(summary.contains("((=> Int) -> Int)"), summary)

  test("partial application keeps the source mode and lowers the generated input"):
    val code = "fn choose(x: Int, => y: Int): Int = x;; let partial = choose 1;"
    semStateNotFailed(code).map: state =>
      val signature = state.sourceModule.members.collectFirst:
        case b: Bnd if b.name == "partial" => AstLookup.formatType(b.typeSpec)
      assertEquals(signature, Some("=> Int -> Int"))
      val residuals = state.module.members.collect:
        case TXBndLambda(lambda) if lambda.meta.exists(_.isPartialApplication) => lambda
      assertEquals(residuals.map(_.params.map(_.evaluation)), List(List(Evaluation.Eager)))
      assertEquals(AstLookup.formatType(residuals.head.typeSpec), "(Unit -> Int) -> Int")

  List("=> Box", "(=> Box)").foreach: body =>
    test(s"a typed lambda can have the prefix expression $body as its body"):
      val code =
        s"op => (f: Int -> Box): Int = 0;; struct Box { n: Int }; let f = { x: Int -> $body };"
      parseNotFailed(code).map: module =>
        val lambdas = collectUserLambdas(module)
        assertEquals(lambdas.size, 1)
        assertEquals(lambdas.head.params.map(p => AstLookup.formatType(p.typeAsc)), List("Int"))
        val refs = TermTraversal.collect(lambdas.head.body) { case ref: Ref => ref.name }
        assertEquals(refs, List("=>", "Box"))
