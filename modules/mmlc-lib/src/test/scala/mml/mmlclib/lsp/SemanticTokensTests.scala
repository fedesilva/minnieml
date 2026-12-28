package mml.mmlclib.lsp

import mml.mmlclib.api.FrontEndApi
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.IntrinsicBody
import mml.mmlclib.test.BaseEffFunSuite

import scala.collection.mutable.ListBuffer

class SemanticTokensTests extends BaseEffFunSuite:

  test("inferred array clones resolve in both indexes and retain the written operator"):
    val source = "fn probe(): Int = let xs = [1]; let ys = ^xs; length ys;;"
    val offset = source.indexOf('^')
    semStateNotFailed(source).map: state =>
      val checked = state.sourceModule
      val refs = TermTraversal.collect(bindingBody(checked, "probe")) {
        case ref: Ref if ref.spanOpt.exists(_.start.index == offset) => ref
      }
      assertEquals(refs.map(_.name), List("^"))
      val id = refs.head.resolvedId.getOrElse(fail("Unresolved clone operator"))
      List(checked, state.module).foreach: module =>
        val op = module.resolvables
          .lookup(id)
          .collect { case binding: Bnd =>
            IntrinsicBody.operation(binding)
          }
          .flatten
        assertEquals(op, Some(ArrayOp.Clone))

      val hover = AstLookup.findAt(checked, 1, offset + 1)
      assertEquals(hover.flatMap(_.name), Some("^"))
      val tokens = decodeTokens(SemanticTokens.compute(checked))
      assertEquals(
        tokens.filter(_.col == offset + 1),
        List(DecodedToken(1, offset + 1, 1, TokenType.Operator))
      )

  test("array syntax preserves the tokens and definitions of written operands"):
    val source = """fn update(xs: Array Int, i: Int, value: Int): Array Int =
  xs.![i] = value;
  [xs.[i], length xs];
;"""
    semStateNotFailed(source).map: compiled =>
      val state    = compiled.withModule(compiled.sourceModule)
      val module   = state.module
      val params   = bindingLambda(module, "update").params
      val tokens   = decodeTokens(SemanticTokens.compute(module))
      val operands = List(2 -> List("xs", "i", "value"), 3 -> List("xs", "i", "length", "xs"))

      operands.foreach: (line, names) =>
        val text = source.linesIterator.drop(line - 1).next()
        val uses = tokens.filter(_.line == line)
        assertEquals(uses.map(t => text.slice(t.col - 1, t.col - 1 + t.length)), names)

        uses
          .zip(names)
          .foreach: (token, name) =>
            if name == "length" then assertEquals(token.tokenType, TokenType.Function)
            else
              val param = params.find(_.name == name).getOrElse(fail(s"Missing parameter $name"))
              assertEquals(token.tokenType, TokenType.Parameter)
              assertEquals(
                AstLookup.findDefinitionAt(state, line, token.col),
                List(spanOrFail(param, name))
              )

  for declaration <- List(
      "struct Array { n: Int };",
      "type Array = Int;",
      "type Array = @metal:repr[t=i32];"
    )
  do
    test(s"definition lookup after a rejected $declaration on the same line"):
      val source = s"$declaration fn go(x: Int): Array Int = [x];;"
      FrontEndApi
        .compile(source, "Recovery")
        .value
        .map: compiled =>
          val state = compiled.fold(error => fail(error.toString), identity)
          assert(state.errors.nonEmpty)
          val module = state.sourceModule
          val param  = bindingLambda(module, "go").params.head
          val col    = source.lastIndexOf('x') + 1
          assertEquals(
            AstLookup.findDefinitionAt(state.withModule(module), 1, col),
            List(spanOrFail(param, "x"))
          )
          val tokens = decodeTokens(SemanticTokens.compute(module))
          assertEquals(tokens.filter(_.col == col).map(_.tokenType), List(TokenType.Parameter))

  test("the empty literal hides its generated unit but keeps the written unit visible"):
    val source = "fn empty(): Array Int = [];; fn written(): Array Int = array_empty ();;"
    semStateNotFailed(source).map: state =>
      def hover(at: Int): LookupResult =
        AstLookup.findAt(state.sourceModule, 1, at + 1).getOrElse(fail(s"No hover at $at"))
      val start = source.indexOf("[]")
      List(start, start + 1).foreach: at =>
        val info = hover(at)
        assert(info.typeSpec.exists(_.isInstanceOf[TypeArray]))
        assertEquals(info.span.map(s => (s.start.index, s.end.index)), Some(start -> (start + 2)))
      assertEquals(AstLookup.formatType(hover(source.lastIndexOf("()")).typeSpec), "Unit")

  test("array result annotations retain definitions, references and type tokens"):
    val source = "type Number = Int; fn go(x: Array Number): Array Number = " +
      "let a = x.[0]: Number; let b = x.![0]: Number; let n = (length x): Number; " +
      "[1]: Array Number;; fn empty(): Array Number = []: Array Number;;"
    semStateNotFailed(source).map: compiled =>
      val state = compiled.withModule(compiled.sourceModule)
      val declaration = state.module.members
        .collectFirst {
          case t: TypeAlias if t.name == "Number" => spanOrFail(t, t.name)
        }
        .getOrElse(fail("Missing type declaration"))
      val offsets = "Number".r.findAllMatchIn(source).map(_.start).toList
      val uses    = offsets.tail.map(start => start -> (start + "Number".length))
      val count   = source.indexOf("Number", source.indexOf("(length x)"))
      val hover   = AstLookup.findAt(state.module, 1, count + 2)
      assertEquals(hover.flatMap(_.span).map(_.start.index), Some(count))
      val tokens = decodeTokens(SemanticTokens.compute(state.module))
      offsets.foreach: start =>
        val col = start + 2
        assertEquals(AstLookup.findDefinitionAt(state, 1, col), List(declaration))
        for include <- List(false, true) do
          val refs = AstLookup.findReferencesAt(state, 1, col, include)
          val decl = List(declaration.start.index -> declaration.end.index).filter(_ => include)
          assertEquals(refs.map(s => s.start.index -> s.end.index), decl ++ uses)
        assertEquals(
          tokens.filter(_.col == start + 1),
          List(DecodedToken(1, start + 1, 6, TokenType.Type))
        )

  test("each written array constructor and element supplies one token"):
    val source = """type A = Array Int;
type B = Array (Array Int);
struct C { xs: Array Bool };
let top: Array Int = [1];
fn use(xs: Array (Array Int)): Array Int = [length xs];;"""
    semStateNotFailed(source).map: state =>
      val tokens = decodeTokens(SemanticTokens.compute(state.sourceModule))
      source.linesIterator.zipWithIndex.foreach: (line, index) =>
        "Array|Int|Bool".r
          .findAllMatchIn(line)
          .foreach: written =>
            val token =
              DecodedToken(index + 1, written.start + 1, written.matched.length, TokenType.Type)
            assertEquals(
              tokens.filter(t => t.line == token.line && t.col == token.col),
              List(token)
            )

  test("the Array constructor in a field does not select the enclosing struct"):
    val source = "struct Box { xs: Array Int }; fn n(b: Box): Int = length b.xs;;"
    semStateNotFailed(source).map: compiled =>
      val state = compiled.withModule(compiled.sourceModule)
      def references(name: String): List[String] =
        AstLookup
          .findReferencesAt(state, 1, source.indexOf(name) + 1, false)
          .map(span => source.slice(span.start.index, span.end.index))
      assertEquals(references("Array"), Nil)
      assertEquals(references("xs"), List("b.xs"))
      assertEquals(references("Int"), List("Int", "Int"))

  for (kind, name, source) <- List(
      ("struct", "Point", "struct Point { x: Int }; fn n(p: Point): Int = p.x;;"),
      ("type alias", "Count", "type Count = Int; fn n(c: Count): Int = c;;"),
      ("value", "origin", "let origin = 7; fn n(): Int = origin;;"),
      ("function", "shift", "fn shift(): Int = 7;; fn n(): Int = shift ();;")
    )
  do
    test(s"navigation accepts the caret at the end of a $kind name"):
      semStateNotFailed(source).map: compiled =>
        val state = compiled.withModule(compiled.sourceModule)
        val start = source.indexOf(name) + 1
        val end   = start + name.length
        val found = AstLookup.findDefinitionAt(state, 1, start)
        assertEquals(found.size, 1)
        assert(found.forall(_.end.index <= source.indexOf("fn n(")), found.toString)
        assertEquals(AstLookup.findDefinitionAt(state, 1, end), found)
        val references = AstLookup.findReferencesAt(state, 1, start, false)
        assert(references.nonEmpty)
        assertEquals(AstLookup.findReferencesAt(state, 1, end, false), references)

  for operand <- List("xs.[0]", "xs.![0]", "(length xs)") do
    test(s"navigation finds the annotation of the operand $operand"):
      val alias = "type Num = Int; "
      val source =
        alias + s"fn g(n: Int): Int = n;; fn f(xs: Array Int, n: Int): Int = g $operand: Num;;"
      semStateNotFailed(source).map: compiled =>
        val state = compiled.withModule(compiled.sourceModule)
        val col   = source.lastIndexOf("Num") + 1
        val hover = AstLookup.findAt(state.module, 1, col).getOrElse(fail("Missing hover"))
        assertEquals(AstLookup.formatType(hover.typeSpec), "Num")
        val definition = AstLookup.findDefinitionAt(state, 1, col)
        assertEquals(definition.map(_.start.index), List(0))
        val uses = AstLookup.findReferencesAt(state, 1, col, includeDeclaration = false)
        assertEquals(uses.map(_.start.col), List(col))

  test("by-name parameter declaration and use expose the source type and mode"):
    val source = "fn run(=> pred: Bool) = pred;;"
    semStateNotFailed(source).map: state =>
      val module = state.sourceModule
      val tokens = decodeTokens(SemanticTokens.compute(module))
      List(source.indexOf("pred"), source.lastIndexOf("pred")).foreach: start =>
        val info = AstLookup.findAt(module, 1, start + 1).getOrElse(fail("Missing hover"))
        assertEquals(info.evaluation, Evaluation.ByName)
        assertEquals(AstLookup.formatType(info.typeSpec), "Bool")
        assert(tokens.contains(DecodedToken(1, start + 1, 4, TokenType.Parameter)))

  test("protocol and function constraints retain exact tokens across specializations"):
    val source = """protocol Read 'T = fn read(value: 'T): Int;;
protocol Render 'T where 'T: Read & ToString = fn render(value: 'T): Int;;
instance Read Int = fn read(value) = value;;;
instance Render Int = fn render(value) = read value;;;
fn render_it(value: 'T): Int where 'T: Render =
  fn local(inner: 'U): Int where 'U: Read = read inner;;
  local value;
;
let first = render_it 1;
let second = render_it true;
instance Read Bool = fn read(value) = 0;;;
instance Render Bool = fn render(value) = read value;;;
protocol Apply 'T =
  fn apply(value: 'T, f: 'T -> 'U): 'U where 'U: Read;
  op ==>(value: 'T, f: 'T -> 'U): 'U 40 left where 'U: Read;
;
instance Apply Int =
  fn apply(value, f) = f value;;
  op ==>(value, f) = f value;;
;
let applied = 1 ==> render_it;"""
    semNotFailed(source).map { module =>
      val tokens     = decodeTokens(SemanticTokens.compute(module))
      val duplicates = tokens.groupBy(t => (t.line, t.col)).filter(_._2.size > 1)
      assertEquals(duplicates, Map.empty[(Int, Int), List[DecodedToken]])
      List(
        (2, "where 'T: Read & ToString", List("'T", "Read", "ToString")),
        (5, "where 'T: Render", List("'T", "Render")),
        (6, "where 'U: Read", List("'U", "Read")),
        (14, "where 'U: Read", List("'U", "Read")),
        (15, "where 'U: Read", List("'U", "Read"))
      ).foreach { (line, clause, names) =>
        val text  = source.linesIterator.drop(line - 1).next()
        val start = text.indexOf(clause)
        val expected = names.map { name =>
          DecodedToken(line, start + clause.indexOf(name) + 1, name.length, TokenType.Type)
        }
        assertEquals(
          tokens.filter(t => t.line == line && t.col > start && t.col <= start + clause.length),
          expected
        )
      }
    }

  test("local function and binding annotations appear once and retain type navigation"):
    val source = """type Number = Int;
fn main(): Int =
  fn local(value: Number): Number = value;;
  let alias: Number -> Number = local;
  let count: Number = alias 1;
  count;
;"""
    semStateNotFailed(source).map { state =>
      val tokens = decodeTokens(SemanticTokens.compute(state.module))
      List(3, 4).foreach { line =>
        val text    = source.linesIterator.drop(line - 1).next()
        val columns = List(text.indexOf("Number") + 1, text.lastIndexOf("Number") + 1)
        assertEquals(
          tokens.filter(t => t.line == line && t.tokenType == TokenType.Type),
          columns.map(col => DecodedToken(line, col, 6, TokenType.Type))
        )
        columns.foreach { col =>
          val definitions = AstLookup.findDefinitionAt(state, line, col)
          assertEquals(definitions.size, 1, s"Missing definition at $line:$col")
          assertEquals(definitions.head.start.line, 1)
        }
      }
      assertEquals(AstLookup.findDefinitionAt(state, 5, 14).map(_.start.line), List(1))
      assertEquals(AstLookup.findDefinitionAt(state, 5, 23).map(_.start.line), List(4))
      assertEquals(AstLookup.findDefinitionAt(state, 6, 3).map(_.start.line), List(5))
      val typeReferences      = AstLookup.findReferencesAt(state, 1, 6, false)
      val annotationPositions = List((3, 19), (3, 28), (4, 14), (4, 24), (5, 14))
      assertEquals(
        typeReferences.map(span => (span.start.line, span.start.col)),
        annotationPositions
      )
      annotationPositions.foreach { (line, col) =>
        assertEquals(AstLookup.findReferencesAt(state, line, col, false), typeReferences)
      }
    }

  test("explicit generic type arguments retain source tokens") {
    val source = """type Number = Int;
fn identity(~value: 'T): 'T = value;;
let result = identity Number 7;"""
    semNotFailed(source).map { module =>
      val tokens = decodeTokens(SemanticTokens.compute(module))
      assertEquals(
        tokens.filter(t => t.line == 3 && t.tokenType == TokenType.Type),
        List(DecodedToken(3, 23, 6, TokenType.Type))
      )
    }
  }

  test("Float and Double literals are number tokens; a Double token spans its D suffix") {
    val source = """let ratio = 1.5;
let mass = 1.5D;"""
    semNotFailed(source).map { module =>
      val tokens = decodeTokens(SemanticTokens.compute(module))
      assertEquals(
        tokens.filter(_.tokenType == TokenType.Number),
        List(DecodedToken(1, 13, 3, TokenType.Number), DecodedToken(2, 12, 4, TokenType.Number))
      )
    }
  }

  test("local generic templates supply source tokens once across multiple instances") {
    val source = """fn main(): Int =
  fn identity(~value: 'T): 'T = value;;
  let flag = identity true;
  identity 7;
;"""
    semNotFailed(source).map { module =>
      val tokens = decodeTokens(SemanticTokens.compute(module))
      assertEquals(tokens.map(t => (t.line, t.col)).distinct.size, tokens.size)
      assert(tokens.exists(t => t.line == 2 && t.col == 6 && t.tokenType == TokenType.Function))
      assert(tokens.exists(t => t.line == 2 && t.col == 33 && t.tokenType == TokenType.Parameter))
      assert(tokens.exists(t => t.line == 3 && t.col == 14 && t.tokenType == TokenType.Function))
      assert(tokens.exists(t => t.line == 4 && t.col == 3 && t.tokenType == TokenType.Function))
    }
  }

  test("grouped callee annotation tokens retain their source positions") {
    val code = """type Number = Int;
fn identity(value: Int): Int = value;;
let result = ((identity): Number -> Number) 1;"""
    semNotFailed(code).map { module =>
      val tokens = decodeTokens(SemanticTokens.compute(module))
      assertEquals(
        tokens.filter(token => token.line == 3 && token.tokenType == TokenType.Type),
        List(
          DecodedToken(3, 27, 6, TokenType.Type),
          DecodedToken(3, 37, 6, TokenType.Type)
        )
      )
    }
  }

  test("protocol keyword and nested signature types retain their source positions") {
    val source = "/* documentation */ pub protocol Apply 'T =\n" +
      "  fn apply(f: ('T -> Int)): Int;\n;"
    parseNotFailed(source).map { module =>
      val tokens = decodeTokens(SemanticTokens.compute(module))
      assertEquals(
        tokens.filter(t => t.line == 1 && t.tokenType == TokenType.Keyword),
        List(DecodedToken(1, 25, 8, TokenType.Keyword))
      )
      assertEquals(
        tokens.filter(t => t.line == 2 && t.tokenType == TokenType.Type),
        List(
          DecodedToken(2, 16, 2, TokenType.Type),
          DecodedToken(2, 22, 3, TokenType.Type),
          DecodedToken(2, 29, 3, TokenType.Type)
        )
      )
    }
  }

  test("instance member keywords and names retain their source kinds before signature checking") {
    val source = """instance Num Int =
  op +(left, right) = left;;
  fn identity(value) = value;;
;"""
    parseNotFailed(source).map { module =>
      val tokens = decodeTokens(SemanticTokens.compute(module))
      assertEquals(
        tokens.filter(t => t.line == 2 && t.tokenType == TokenType.Keyword),
        List(DecodedToken(2, 3, 2, TokenType.Keyword))
      )
      assertEquals(
        tokens.filter(t => t.line == 2 && t.tokenType == TokenType.Operator),
        List(DecodedToken(2, 6, 1, TokenType.Operator))
      )
      assertEquals(
        tokens.filter(t => t.line == 3 && t.tokenType == TokenType.Keyword),
        List(DecodedToken(3, 3, 2, TokenType.Keyword))
      )
      assertEquals(
        tokens.filter(t => t.line == 3 && t.tokenType == TokenType.Function),
        List(DecodedToken(3, 6, 8, TokenType.Function))
      )
    }
  }

  test("tokens and editor lookup exclude trailing comments and reference annotations") {
    val code = List(
      "fn echo(value: Int): Int =",
      "  value: Int // annotation comment",
      ";;",
      "fn label(): String =",
      """  "ok" // literal comment""",
      ";;"
    ).mkString("\n")

    semStateNotFailed(code).map { state =>
      val module = state.module
      val tokens = decodeTokens(SemanticTokens.compute(module))
      assertEquals(tokens.filter(_.line == 2), List(DecodedToken(2, 3, 5, TokenType.Parameter)))
      assertEquals(tokens.filter(_.line == 5), List(DecodedToken(5, 3, 4, TokenType.String)))

      val reference = AstLookup.findAt(module, 2, 3).getOrElse(fail("Expected parameter reference"))
      assertEquals(reference.span, Some(SrcSpan(SrcPoint(2, 3, 29), SrcPoint(2, 8, 34))))
      assertEquals(AstLookup.formatType(reference.typeSpec), "Int")
      assertEquals(
        AstLookup.findDefinitionAt(state, 2, 3),
        List(SrcSpan(SrcPoint(1, 9, 8), SrcPoint(1, 19, 18)))
      )
      val literal = AstLookup.findAt(module, 5, 3).getOrElse(fail("Expected string literal"))
      assertEquals(literal.span, Some(SrcSpan(SrcPoint(5, 3, 88), SrcPoint(5, 7, 92))))
      assertEquals(AstLookup.formatType(literal.typeSpec), "String")

      val punctuationAndTrivia = List((2, 8), (2, 13), (2, 14), (5, 7), (5, 8))
      punctuationAndTrivia.foreach { (line, col) =>
        assertEquals(AstLookup.findAt(module, line, col), None, s"Lookup at $line:$col")
      }
      assertEquals(
        AstLookup.findDefinitionAt(state, 2, 8),
        List(SrcSpan(SrcPoint(1, 9, 8), SrcPoint(1, 19, 18)))
      )
      punctuationAndTrivia.filterNot(_ == (2, 8)).foreach { (line, col) =>
        assertEquals(
          AstLookup.findDefinitionAt(state, line, col),
          Nil,
          s"Definition at $line:$col"
        )
      }
    }
  }

  test("generated argument references preserve diagnostics without becoming editor symbols") {
    val code = """
      fn text(): String = int_to_str 123;;
      fn take(~value: String, n: Int): Int = value.length + n;;
      fn example(): Int =
        let partial = take (text ());
        partial 1;
      ;
    """
    semStateNotFailed(code).map { state =>
      val module = state.module
      val definition = module.members
        .collectFirst {
          case binding: Bnd if binding.name == "text" => binding
        }
        .getOrElse(fail("Expected text definition"))
      val refs = collectRefs(module.members).filter(_.resolvedId == definition.id)
      assertEquals(refs.size, 1)
      val ref  = refs.head
      val span = spanOrFail(ref, "text call")
      val tokens = decodeTokens(SemanticTokens.compute(module)).filter { token =>
        token.line == span.start.line && token.col == span.start.col
      }
      assertEquals(tokens.map(_.length), List("text".length))
      assertEquals(tokens.map(_.tokenType), List(TokenType.Function))
      assertEquals(
        AstLookup.findAt(module, span.start.line, span.start.col).flatMap(_.name),
        Some("text")
      )
      assertEquals(
        AstLookup.findDefinitionAt(state, span.start.line, span.start.col),
        definition.nameNode.spanOpt.toList
      )
    }
  }

  test("semantic tokens color println calls consistently") {
    val code =
      """
      fn hola(a: String) = concat "Hola, " a;;

      let name = "fede";

      fn main() =
        let pepe = "pepe";
        println (hola name);
        println name;
        println pepe;
      ;
      """

    semNotFailed(code).map { module =>
      val mainBnd = module.members.collectFirst { case bnd: Bnd if bnd.name == "main" => bnd }
      assert(mainBnd.isDefined, "Expected to find main binding")

      val refs =
        collectRefs(module.members)
          .filter(ref => ref.name == "println" && ref.qualifier.isEmpty)
      assert(
        refs.length == 3,
        s"Expected 3 println refs, got ${refs.length}.\n${debugForRefs(refs, Nil, module)}"
      )

      val decodedTokens = decodeTokens(SemanticTokens.compute(module))

      val missingTokens = refs.filter(ref => tokenAt(decodedTokens, ref).isEmpty)
      assert(
        missingTokens.isEmpty,
        s"Missing semantic tokens for println refs.\n${debugForRefs(refs, decodedTokens, module)}"
      )

      val wrongTokens = refs.filter { ref =>
        tokenAt(decodedTokens, ref).exists(_.tokenType != TokenType.Function)
      }
      assert(
        wrongTokens.isEmpty,
        s"Unexpected semantic token types for println refs.\n${debugForRefs(refs, decodedTokens, module)}"
      )
    }
  }

  test("statement chain params do not produce semantic tokens") {
    val code =
      """
      fn main() =
        println "a";
        println "b";
        println "c";
      ;
      """

    semNotFailed(code).map { module =>
      val decodedTokens = decodeTokens(SemanticTokens.compute(module))
      val paramTokens   = decodedTokens.filter(_.tokenType == TokenType.Parameter)
      assert(
        paramTokens.isEmpty,
        s"Synthesized __stmt params should not produce tokens, got: " +
          paramTokens.map(t => s"${t.line}:${t.col}:${t.length}").mkString(", ")
      )
    }
  }

  test("inner function declarations and refs use function tokens") {
    val code =
      """
      fn main() =
        fn helper(x: Int): Int = x + 1;
        ;
        helper 41;
      ;
      """

    semNotFailed(code).map { module =>
      val decodedTokens = decodeTokens(SemanticTokens.compute(module))
      val mainBody      = bindingBody(module, "main")
      val helperParam   = findParamByName(mainBody, "helper")
      val helperRefs    = refsForParam(mainBody, helperParam)

      assertTokenType(decodedTokens, helperParam, TokenType.Function, "inner fn declaration")
      assert(helperRefs.nonEmpty, "Expected refs resolved to inner fn helper")
      helperRefs.foreach(assertTokenType(decodedTokens, _, TokenType.Function, "inner fn ref"))
    }
  }

  test("let-bound callable values use function tokens") {
    val code =
      """
      fn add(a: Int, b: Int): Int = a + b;;

      fn main() =
        let add1 = add 1;
        add1 2;
      ;
      """

    semNotFailed(code).map { module =>
      val decodedTokens = decodeTokens(SemanticTokens.compute(module))
      val mainBody      = bindingBody(module, "main")
      val add1Param     = findParamByName(mainBody, "add1")
      val add1Refs      = refsForParam(mainBody, add1Param)

      assertTokenType(decodedTokens, add1Param, TokenType.Function, "callable let declaration")
      assert(add1Refs.nonEmpty, "Expected refs resolved to callable let binding")
      add1Refs.foreach(assertTokenType(decodedTokens, _, TokenType.Function, "callable let ref"))
    }
  }

  test("callable params use function tokens while ordinary params stay parameter tokens") {
    val code =
      """
      fn apply(f: Int -> Int, x: Int): Int =
        f x
      ;;
      """

    semNotFailed(code).map { module =>
      val decodedTokens = decodeTokens(SemanticTokens.compute(module))
      val applyLambda   = bindingLambda(module, "apply")
      val fParam        = applyLambda.params.find(_.name == "f").getOrElse(fail("Missing f param"))
      val xParam        = applyLambda.params.find(_.name == "x").getOrElse(fail("Missing x param"))
      val fRefs         = refsForParam(applyLambda.body, fParam)
      val xRefs         = refsForParam(applyLambda.body, xParam)

      assertTokenType(decodedTokens, fParam, TokenType.Function, "callable param declaration")
      assertTokenType(decodedTokens, xParam, TokenType.Parameter, "ordinary param declaration")
      assert(fRefs.nonEmpty, "Expected refs resolved to callable param f")
      assert(xRefs.nonEmpty, "Expected refs resolved to ordinary param x")
      fRefs.foreach(assertTokenType(decodedTokens, _, TokenType.Function, "callable param ref"))
      xRefs.foreach(assertTokenType(decodedTokens, _, TokenType.Parameter, "ordinary param ref"))
    }
  }

  test("elif does not color the first two chars of the following term as keyword") {
    val code =
      """
      fn main(cell: Int): String =
        if cell == 1 then
          "#";
        elif cell == 2 then
          "*";
        else
          ".";
      ;;
      """

    semNotFailed(code).map { module =>
      val decodedTokens = decodeTokens(SemanticTokens.compute(module))
      val mainLambda    = bindingLambda(module, "main")
      val cellParam =
        mainLambda.params.find(_.name == "cell").getOrElse(fail("Missing cell param"))
      val cellRefs = refsForParam(mainLambda.body, cellParam)

      assertEquals(cellRefs.length, 2, s"Expected two refs to cell, got ${cellRefs.length}")
      cellRefs.foreach(assertTokenType(decodedTokens, _, TokenType.Parameter, "cell ref in cond"))
    }
  }

  test("string literal in function argument gets string token") {
    val code =
      """
      struct Pair { name: String, value: String };

      fn show(p: Pair): String = "Name: " ++ p.name;;

      fn main() =
        let p = Pair "x" "y";
        println ("Name: " ++ p.name);
        println (show p);
      ;
      """

    semNotFailed(code).map { module =>
      val decodedTokens = decodeTokens(SemanticTokens.compute(module))
      val allTokens = decodedTokens
        .map(t => s"${t.line}:${t.col}:${t.length}:${t.tokenType.name}")
        .mkString("\n")
      // Find all string tokens
      val stringTokens = decodedTokens.filter(_.tokenType == TokenType.String)
      assert(
        stringTokens.nonEmpty,
        s"Expected at least one string token.\nAll tokens:\n$allTokens"
      )
      // Line with println ("Name: " ++ p.name) should have a string token for "Name: "
      val printlnLine =
        decodedTokens.find(t => t.tokenType == TokenType.Function && t.length == 7)
      printlnLine match
        case Some(pl) =>
          val lineTokens      = decodedTokens.filter(_.line == pl.line)
          val hasStringOnLine = lineTokens.exists(_.tokenType == TokenType.String)
          assert(
            hasStringOnLine,
            s"Line ${pl.line} should have a string token.\nLine tokens: " +
              lineTokens.map(t => s"${t.col}:${t.length}:${t.tokenType.name}").mkString(", ") +
              s"\nAll tokens:\n$allTokens"
          )
        case None =>
          fail(s"Could not find println function token.\nAll tokens:\n$allTokens")
    }
  }

  test("no phantom tokens from ownership free wrappers") {
    val code =
      """
      struct Person { name: String, age: Int };

      fn main() =
        let p = Person "fede" 25;
        println ("Name: " ++ p.name);
        println "---";
      ;
      """

    semNotFailed(code).map { module =>
      val decodedTokens = decodeTokens(SemanticTokens.compute(module))

      // No two tokens on the same line should have overlapping ranges
      val byLine = decodedTokens.groupBy(_.line)
      byLine.foreach { (line, tokens) =>
        val sorted = tokens.sortBy(_.col)
        sorted.sliding(2).foreach {
          case List(a, b) =>
            assert(
              a.col + a.length <= b.col,
              s"Overlapping tokens on line $line: " +
                s"${a.col}:${a.length}:${a.tokenType.name} overlaps ${b.col}:${b.length}:${b.tokenType.name}"
            )
          case _ => ()
        }
      }

      // String literal "Name: " should have TokenType.String, not Function/Parameter
      val nameStringTokens =
        decodedTokens.filter(t => t.tokenType == TokenType.String && t.length == 8)
      assert(
        nameStringTokens.nonEmpty,
        s"Expected string token for \"Name: \".\nAll tokens:\n" +
          decodedTokens
            .map(t => s"${t.line}:${t.col}:${t.length}:${t.tokenType.name}")
            .mkString("\n")
      )
    }
  }

  test("synthesized constructor and destructor bindings excluded from workspace symbols") {
    val code =
      """
      struct User { name: String };

      fn main(): Int = 0;;
      """

    semNotFailed(code).map { module =>
      val symbols = AstLookup.collectSymbols(module, "file:///test.mml")
      val names   = symbols.map(_.name)
      assert(names.contains("main"), s"Expected 'main' in symbols: $names")
      assert(names.contains("User"), s"Expected 'User' in symbols: $names")
      assert(
        !names.exists(_.startsWith("__mk_")),
        s"Synthesized constructors should be excluded: $names"
      )
      assert(
        !names.exists(_.startsWith("__free_")),
        s"Synthesized destructors should be excluded: $names"
      )
      assert(
        !names.exists(_.startsWith("__clone_")),
        s"Synthesized clone fns should be excluded: $names"
      )
    }
  }

  private case class DecodedToken(
    line:      Int,
    col:       Int,
    length:    Int,
    tokenType: TokenType
  )

  private def spanOrFail(node: FromSource, label: String): SrcSpan =
    node.source.spanOpt.getOrElse(fail(s"Missing source span for $label"))

  private def bindingValue(module: Module, name: String): Expr =
    module.members
      .collectFirst { case bnd: Bnd if bnd.name == name => bnd.value }
      .getOrElse(fail(s"Expected binding '$name'"))

  private def bindingLambda(module: Module, name: String): Lambda =
    bindingValue(module, name).terms
      .collectFirst { case lambda: Lambda => lambda }
      .getOrElse(fail(s"Expected lambda for binding '$name'"))

  private def bindingBody(module: Module, name: String): Expr =
    bindingLambda(module, name).body

  private def decodeTokens(result: SemanticTokensResult): List[DecodedToken] =
    val tokens   = ListBuffer.empty[DecodedToken]
    val data     = result.data
    var prevLine = 1
    var prevCol  = 1
    var i        = 0
    while i + 4 < data.length do
      val deltaLine = data(i)
      val deltaCol  = data(i + 1)
      val length    = data(i + 2)
      val tokenType = TokenType.values(data(i + 3))
      val line      = prevLine + deltaLine
      val col       = if deltaLine == 0 then prevCol + deltaCol else 1 + deltaCol
      tokens += DecodedToken(line, col, length, tokenType)
      prevLine = line
      prevCol  = col
      i += 5
    tokens.toList

  private def tokenAt(tokens: List[DecodedToken], span: SrcSpan): Option[DecodedToken] =
    tokens.find(token => token.line == span.start.line && token.col == span.start.col)

  private def tokenAt(tokens: List[DecodedToken], node: FromSource): Option[DecodedToken] =
    node.spanOpt.flatMap(span => tokenAt(tokens, span))

  private def assertTokenType(
    tokens:   List[DecodedToken],
    node:     FromSource,
    expected: TokenType,
    label:    String
  ): Unit =
    val token = tokenAt(tokens, node).getOrElse(fail(s"Missing token for $label"))
    assertEquals(token.tokenType, expected, s"Unexpected token type for $label")

  private def debugForRefs(
    refs:   List[Ref],
    tokens: List[DecodedToken],
    module: Module
  ): String =
    refs
      .map { ref =>
        val tokenOpt = tokenAt(tokens, ref)
        val refSpan  = spanOrFail(ref, s"ref '${ref.name}'")
        val tokenDesc = tokenOpt match
          case Some(tok) => s"${tok.tokenType.name}@${tok.line}:${tok.col}"
          case None => "none"
        val lineTokens =
          tokens
            .filter(_.line == refSpan.start.line)
            .map(t => s"${t.col}:${t.length}:${t.tokenType.name}")
            .mkString(", ")
        val resolved =
          ref.resolvedId
            .flatMap(module.resolvables.lookup)
            .map(_.getClass.getSimpleName)
            .getOrElse("none")
        s"${ref.name}@${refSpan.start.line}:${refSpan.start.col} " +
          s"token=$tokenDesc resolvedId=${ref.resolvedId} resolved=$resolved " +
          s"candidates=${ref.candidateIds} lineTokens=[$lineTokens]"
      }
      .mkString("\n")

  private def collectRefs(members: List[Member]): List[Ref] =
    members.flatMap(collectRefsFromMember)

  private def collectRefsFromMember(member: Member): List[Ref] =
    member match
      case bnd: Bnd =>
        collectRefsFromExpr(bnd.value)
      case dm: DuplicateMember =>
        collectRefsFromMember(dm.originalMember)
      case im: InvalidMember =>
        collectRefsFromMember(im.originalMember)
      case _ => Nil

  private def collectRefsFromExpr(expr: Expr): List[Ref] =
    expr.terms.flatMap(collectRefsFromTerm)

  private def collectParamsFromExpr(expr: Expr): List[FnParam] =
    expr.terms.flatMap(collectParamsFromTerm)

  private def collectParamsFromTerm(term: Term): List[FnParam] =
    term match
      case lambda: Lambda =>
        lambda.params ++ collectParamsFromExpr(lambda.body)
      case app: App =>
        collectParamsFromAppFn(app.fn) ++ collectParamsFromExpr(app.arg)
      case cond: Cond =>
        collectParamsFromExpr(cond.cond) ++
          collectParamsFromExpr(cond.ifTrue) ++
          collectParamsFromExpr(cond.ifFalse)
      case group: TermGroup =>
        collectParamsFromExpr(group.inner)
      case tuple: Tuple =>
        tuple.elements.toList.flatMap(collectParamsFromExpr)
      case expr: Expr =>
        collectParamsFromExpr(expr)
      case inv: InvalidExpression =>
        collectParamsFromExpr(inv.originalExpr)
      case _ =>
        Nil

  private def collectParamsFromAppFn(fn: Callee): List[FnParam] =
    fn match
      case _: Ref =>
        Nil
      case app: App =>
        collectParamsFromAppFn(app.fn) ++ collectParamsFromExpr(app.arg)
      case lambda: Lambda =>
        lambda.params ++ collectParamsFromExpr(lambda.body)

  private def findParamByName(expr: Expr, name: String): FnParam =
    collectParamsFromExpr(expr)
      .find(_.name == name)
      .getOrElse(fail(s"Expected param '$name'"))

  private def refsForParam(expr: Expr, param: FnParam): List[Ref] =
    val paramId = param.id.getOrElse(fail(s"Expected id for param '${param.name}'"))
    collectRefsFromExpr(expr).filter(_.resolvedId.contains(paramId))

  private def collectRefsFromTerm(term: Term): List[Ref] =
    term match
      case ref: Ref =>
        ref :: ref.qualifier.toList.flatMap(collectRefsFromTerm)
      case app: App =>
        collectRefsFromAppFn(app.fn) ++ collectRefsFromExpr(app.arg)
      case lambda: Lambda =>
        collectRefsFromExpr(lambda.body)
      case cond: Cond =>
        collectRefsFromExpr(cond.cond) ++
          collectRefsFromExpr(cond.ifTrue) ++
          collectRefsFromExpr(cond.ifFalse)
      case group: TermGroup =>
        collectRefsFromExpr(group.inner)
      case tuple: Tuple =>
        tuple.elements.toList.flatMap(collectRefsFromExpr)
      case expr: Expr =>
        collectRefsFromExpr(expr)
      case inv: InvalidExpression =>
        collectRefsFromExpr(inv.originalExpr)
      case _ => Nil

  private def collectRefsFromAppFn(fn: Callee): List[Ref] =
    fn match
      case ref: Ref =>
        ref :: ref.qualifier.toList.flatMap(collectRefsFromTerm)
      case app: App =>
        collectRefsFromAppFn(app.fn) ++ collectRefsFromExpr(app.arg)
      case lambda: Lambda =>
        collectRefsFromExpr(lambda.body)
