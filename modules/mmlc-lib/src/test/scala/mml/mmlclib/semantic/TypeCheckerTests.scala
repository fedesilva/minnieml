package mml.mmlclib.semantic

import cats.data.NonEmptyList
import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.TypeQueries
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.test.ast.*

class TypeCheckerTests extends BaseEffFunSuite:

  private def isIntParamType(params: NonEmptyList[ParameterType]): Boolean =
    params.toList.map(_.tpe) match
      case List(TypeRef(_, "Int", _, _)) => true
      case _ => false

  private def isUnitParamType(params: NonEmptyList[ParameterType]): Boolean =
    params.toList.map(_.tpe) match
      case List(TypeRef(_, "Unit", _, _)) => true
      case List(TypeUnit(_)) => true
      case _ => false

  private def isStringIntMismatch(error: TypeError): Boolean = error match
    case TypeError.TypeMismatch(_, TypeRef(_, "String", _, _), TypeRef(_, "Int", _, _), _, _) =>
      true
    case _ => false

  test("should correctly type a multi-argument function application") {
    val code =
      """
        fn mult(a: Int, b: Int): Int = ???;;
        let x = mult 2 2;
      """
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "x" => b }.get
      bnd.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => // pass
        case other => fail(s"Expected Some(TypeRef(\"Int\")), got $other")
    }
  }

  test("should fail when a later argument has the wrong type") {
    val code =
      """
        fn mult(a: Int, b: Int): Int = ???;;
        let bad = mult 1 "oops";
      """
    semFailed(code)
  }

  test("should type nested application with grouped arguments") {
    val code =
      """
        fn double(a: Int): Int = a * 2;;
        fn sum(f: Int, x: Int): Int = f + x;;
        let a = sum (double 1) 2;
      """
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "a" => b }.get
      bnd.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => // pass
        case other => fail(s"Expected Some(TypeRef(\"Int\")), got $other")
    }
  }

  test("should type partial application with the remaining function type") {
    val code =
      """
        fn mult(a: Int, b: Int): Int = ???;;
        let partial = mult 1;
      """
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "partial" => b }.get
      bnd.typeSpec match
        case Some(TypeFn(_, params, TypeRef(_, "Int", _, _))) if isIntParamType(params) =>
        case other =>
          fail(s"Expected TypeFn(Int -> Int), got $other")
    }
  }

  test("nullary function reference has semantic type Unit -> Int") {
    val code =
      """
        fn func(): Int = ???;;
        let f = func;
      """
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "f" => b }.get
      bnd.typeSpec match
        case Some(TypeFn(_, params, TypeRef(_, "Int", _, _))) if isUnitParamType(params) => ()
        case other => fail(s"Expected Unit -> Int, got $other")
    }
  }

  test("nullary lambda has semantic type Unit -> Int") {
    val code =
      """
        let thunk = { 42; };
      """
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "thunk" => b }.get
      bnd.typeSpec match
        case Some(TypeFn(_, params, TypeRef(_, "Int", _, _))) if isUnitParamType(params) => ()
        case other => fail(s"Expected Unit -> Int, got $other")
    }
  }

  test("explicit Unit -> Int ascription accepts a nullary function reference") {
    val code =
      """
        fn func(): Int = ???;;
        let f: Unit -> Int = func;
      """
    semNotFailed(code)
  }

  test("should fail when a nullary function is used where a value is expected") {
    val code =
      """
        fn func(): Int = ???;;
        let a: Int = func;
      """
    semFailed(code)
  }

  test("should infer the return type of a function") {
    val code =
      """
        fn identity(x: Int) = x;;
        let y = identity 1;
      """
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "y" => b }.get
      bnd.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => // pass
        case other => fail(s"Expected Some(TypeRef(\"Int\")), got $other")
    }
  }

  test("should correctly type a simple let binding") {
    val code = "let x = 1;"
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "x" => b }.get
      bnd.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => // pass
        case other => fail(s"Expected Some(TypeRef(\"Int\")), got $other")
    }
  }

  test("buffer_write_byte is available from injected stdlib") {
    val code =
      """
        pub fn main(): Unit =
          let buf = mkBufferWithSize 16;
          buffer_write_byte buf 255;
          flush buf;
        ;
      """
    semNotFailed(code)
  }

  test("should fail on missing function parameter type") {
    val code =
      """
        fn add(a, b): Int = a + b;;
      """
    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists {
          case TypeError.MissingParameterType(param, _, _) => param.name == "a" || param.name == "b"
          case _ => false
        },
        s"Expected MissingParameterType for 'a' or 'b', got: $typeErrors"
      )
    }
  }

  test("should fail on type mismatch in let binding") {
    val code =
      """
        let x: String = 42;
      """
    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists(isStringIntMismatch),
        s"Expected TypeMismatch (String vs Int), got: $typeErrors"
      )
    }
  }

  test("should fail on type mismatch in function application") {
    // FIXME see BaseFunSuite for instructions on how to improve
    //       test tooling.
    semFailed("""
      fn main() = println (5 + 3);;
    """)

  }

  test("should correctly type a conditional expression") {
    val code = "let x = if true then 1; else 2; ;"
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "x" => b }.get
      bnd.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => // pass
        case other => fail(s"Expected Some(TypeRef(\"Int\")), got $other")
    }
  }

  test("should type holes using conditional branch type") {
    val code = "let x = if true then 1; else ???; ;"
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "x" => b }.get
      bnd.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => // pass
        case other => fail(s"Expected Some(TypeRef(\"Int\")), got $other")
    }
  }

  test("should type holes using binding ascription") {
    val code = "let x: Int = ???;"
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "x" => b }.get
      bnd.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => // pass
        case other => fail(s"Expected Some(TypeRef(\"Int\")), got $other")
    }
  }

  test("hole ascription infers a function return type"):
    semNotFailed("fn annotated() = ???: Int;; let checked: Int = annotated ();")

  test("hole ascription supplies a value binding type"):
    semNotFailed("let value = ???: Int; let checked: Int = value;")

  test("hole ascription must agree with the declared return type"):
    semState("fn annotated(): String = ???: Int;;").map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assertEquals(typeErrors.size, 1)
      assert(isStringIntMismatch(typeErrors.head), s"Expected String/Int mismatch, got $typeErrors")
    }

  test("untyped hole error references binding name") {
    val code = "let x = ???;"
    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists {
          case TypeError.UntypedHoleInBinding("x", _, _) => true
          case _ => false
        },
        "Expected UntypedHoleInBinding to reference binding name 'x'"
      )
    }
  }

  test("lambda literal infers param type from operator usage") {
    val code = "let f = { x -> x + 1; };"
    semNotFailed(code).map { module =>
      val lambda = onlyUserLambda(module).getOrElse(fail("Expected one lambda literal"))
      lambda.params.head.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => ()
        case other => fail(s"Expected x: Int, got $other")
    }
  }

  test("lambda literal infers param type from named function usage") {
    val code =
      """
        fn inc(x: Int): Int = x + 1;;
        let f = { y -> inc y; };
      """
    semNotFailed(code).map { module =>
      val lambda = onlyUserLambda(module).getOrElse(fail("Expected one lambda literal"))
      lambda.params.head.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => ()
        case other => fail(s"Expected y: Int, got $other")
    }
  }

  for body <- List("length Int xs", "let ys = xs; length Int ys", "array_get Int xs 0") do
    test(s"a complete generic prefix determines the lambda argument in $body") {
      semNotFailed(s"let f = { xs -> $body };").map { module =>
        val lambda = onlyUserLambda(module).getOrElse(fail("Expected one lambda literal"))
        val index  = module.resolvables
        val input = lambda.params.head.typeSpec
          .flatMap(TypeQueries.asArray(_, index))
          .getOrElse(fail("Expected an inferred array parameter"))
        assert(TypeCompatibility.same(input.element, typeReference("Int", index), index))
      }
    }

  test("a generic input with no element evidence cannot determine the lambda parameter") {
    semVisibleState("let f = { xs -> length xs };").map { state =>
      val unknown = state.errors.collect {
        case SemanticError.TypeCheckingError(TypeError.UninferrableLambdaParam(param, _)) =>
          param.name
      }
      assertEquals(unknown, List("xs"))
    }
  }

  test("lambda literal infers param type through let alias") {
    val code = "let f = { x -> let y = x; y + 1; };"
    semNotFailed(code).map { module =>
      val lambda = onlyUserLambda(module).getOrElse(fail("Expected one lambda literal"))
      lambda.params.head.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => ()
        case other => fail(s"Expected x: Int, got $other")
    }
  }

  test("lambda literal infers param type from capture-assisted operator usage") {
    val code =
      """
        fn foo(a: Int): Int =
          let f = { x -> x + a; };
          f 1;
        ;
      """
    semNotFailed(code).map { module =>
      val lambda = onlyUserLambda(module).getOrElse(fail("Expected one lambda literal"))
      lambda.params.head.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => ()
        case other => fail(s"Expected x: Int, got $other")
    }
  }

  test("lambda literal reports uninferrable param when no anchor exists") {
    val code = "let f = { x -> x; };"
    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists {
          case TypeError.UninferrableLambdaParam(param, _) => param.name == "x"
          case _ => false
        },
        s"Expected UninferrableLambdaParam for x, got: $typeErrors"
      )
    }
  }

  test("lambda literal reports conflicting inferred param types") {
    val code =
      """
        fn inc(x: Int): Int = x + 1;;
        fn echoFloat(x: Float): Float = x;;
        let f = { x ->
          let y = inc x;
          echoFloat x;
        };
      """
    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists {
          case TypeError.ConflictingLambdaParamInference(param, _, _, _) => param.name == "x"
          case _ => false
        },
        s"Expected ConflictingLambdaParamInference for x, got: $typeErrors"
      )
    }
  }

  test("lambda literal keeps top-down expected type over bottom-up anchors") {
    val code =
      """
        fn applyFloat(f: Float -> Float, x: Float): Float = f x;;
        let r = applyFloat { x -> x + 1; } 1.0;
      """
    semState(code).map { result =>
      val lambda = onlyUserLambda(result.module).getOrElse(fail("Expected one lambda literal"))
      lambda.params.head.typeSpec match
        case Some(TypeRef(_, "Float", _, _)) => ()
        case other => fail(s"Expected x: Float from call-site context, got $other")
    }
  }

  // test("should fail on mismatched types in conditional branches") {
  //   val code = "let x = if true then 1 else \"hello\""
  //   semFailed(code).map { errors =>
  //     assert(errors.exists(_.isInstanceOf[SemanticError.TypeCheckingError]))
  //   }
  // }

  // Expression-level let binding tests (#149)

  test("expression-level let: single binding") {
    val code =
      """
        fn main(): Int =
          let a = 1;
          a;
        ;
      """
    semNotFailed(code).map { module =>
      val fn = module.members.collectFirst { case b: Bnd if b.name == "main" => b }.get
      fn.typeSpec match
        case Some(TypeFn(_, params, TypeRef(_, "Int", _, _))) if isUnitParamType(params) => ()
        case other => fail(s"Expected fn returning Int, got $other")
    }
  }

  test("expression-level let: nested bindings") {
    val code =
      """
        fn main(): Int =
          let a = 1;
          let b = 2;
          b;
        ;
      """
    semNotFailed(code).map { module =>
      val fn = module.members.collectFirst { case b: Bnd if b.name == "main" => b }.get
      fn.typeSpec match
        case Some(TypeFn(_, params, TypeRef(_, "Int", _, _))) if isUnitParamType(params) => ()
        case other => fail(s"Expected fn returning Int, got $other")
    }
  }

  test("expression-level let: with type ascription") {
    val code =
      """
        fn main(): Int =
          let a: Int = 1;
          a;
        ;
      """
    semNotFailed(code).map { module =>
      val fn = module.members.collectFirst { case b: Bnd if b.name == "main" => b }.get
      fn.typeSpec match
        case Some(TypeFn(_, params, TypeRef(_, "Int", _, _))) if isUnitParamType(params) => ()
        case other => fail(s"Expected fn returning Int, got $other")
    }
  }

  test("expression-level let: in conditional branches") {
    val code =
      """
        fn main(): Int =
          if true then
            let x = 1;
            x;
          else
            let y = 2;
            y;
          ;
        ;
      """
    semNotFailed(code).map { module =>
      val fn = module.members.collectFirst { case b: Bnd if b.name == "main" => b }.get
      fn.typeSpec match
        case Some(TypeFn(_, params, TypeRef(_, "Int", _, _))) if isUnitParamType(params) => ()
        case other => fail(s"Expected fn returning Int, got $other")
    }
  }

  test("expression-level let: binding references outer scope") {
    val code =
      """
        fn foo(x: Int): Int =
          let y = x;
          y;
        ;
      """
    semNotFailed(code).map { module =>
      val fn = module.members.collectFirst { case b: Bnd if b.name == "foo" => b }.get
      fn.typeSpec match
        case Some(TypeFn(_, params, TypeRef(_, "Int", _, _))) if isIntParamType(params) =>
        case other => fail(s"Expected Int -> Int, got $other")
    }
  }

  test("inner fn with typed params and return type supports recursive self-call") {
    val code =
      """
        fn main(): Unit =
          fn loop(i: Int): Unit =
            if i < 3 then
              loop (i + 1);
            ;
          ;
          loop 0;
        ;
      """
    semNotFailed(code).map { module =>
      val fn = module.members.collectFirst { case b: Bnd if b.name == "main" => b }.get
      fn.typeSpec match
        case Some(TypeFn(_, params, TypeRef(_, "Unit", _, _))) if isUnitParamType(params) => ()
        case other => fail(s"Expected main to typecheck as Unit, got $other")
    }
  }

  test("nested let in member binding") {
    val code =
      """
        let x = let y = 1; y + 1;
      """
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "x" => b }.get
      bnd.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => // pass
        case other => fail(s"Expected Int, got $other")
    }
  }

  test("statement expressions require Unit") {
    val code =
      """
        fn main(): Unit =
          1;
          println "ok";
        ;
      """
    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists {
          case TypeError.TypeMismatch(_, TypeRef(_, "Unit", _, _), TypeRef(_, "Int", _, _), _, _) =>
            true
          case _ => false
        },
        "Expected a Unit vs Int type mismatch for statement expression"
      )
    }
  }

  test("statement expressions allow Unit") {
    val code =
      """
        fn main(): Unit =
          println "ok";
          println "done";
        ;
      """
    semNotFailed(code).map { _ => () }
  }

  test("recursive function without return type emits RecursiveFunctionMissingReturnType") {
    val code =
      """
        fn loop() = loop();;
      """
    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists {
          case TypeError.RecursiveFunctionMissingReturnType(bnd, _) => bnd.name == "loop"
          case _ => false
        },
        s"Expected RecursiveFunctionMissingReturnType for 'loop', got: $typeErrors"
      )
    }
  }

  test("@metal:ffi function without return type emits MissingReturnType") {
    val code =
      """
        fn nativeNoReturn() = @metal:ffi;;
      """
    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists {
          case TypeError.MissingReturnType(bnd: Bnd, _) => bnd.name == "nativeNoReturn"
          case _ => false
        },
        s"Expected MissingReturnType for 'nativeNoReturn', got: $typeErrors"
      )
    }
  }

  test("@metal:tpl operator without return type emits MissingOperatorReturnType") {
    val code =
      """
        op ***(a: Int, b: Int) 70 left = @metal:tpl["mul %type %operand1, %operand2"];;
      """
    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists {
          case TypeError.MissingOperatorReturnType(bnd: Bnd, _) =>
            bnd.meta.exists(_.originalName == "***")
          case _ => false
        },
        s"Expected MissingOperatorReturnType for '***', got: $typeErrors"
      )
    }
  }

  test("@metal:ffi function with return type passes") {
    val code =
      """
        fn nativeWithReturn(): Int = @metal:ffi;;
      """
    semNotFailed(code).map { _ => () }
  }

  test("@metal:tpl operator with return type passes") {
    val code =
      """
        op ***(a: Int, b: Int): Int 70 left = @metal:tpl["mul %type %operand1, %operand2"];;
      """
    semNotFailed(code).map { _ => () }
  }

  test("struct selection yields field type") {
    val code =
      """
        struct Person {
          name: String
        };
        let p: Person = ???;
        let n = p.name;
      """

    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "n" => b }.get
      bnd.typeSpec match
        case Some(TypeRef(_, "String", _, _)) => ()
        case other =>
          fail(s"Expected Some(TypeRef(\"String\")), got $other")
    }
  }

  test("struct selection on non-struct emits InvalidSelection") {
    val code =
      """
        let p: Int = 1;
        let n = p.name;
      """

    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists {
          case TypeError.InvalidSelection(ref, TypeRef(_, "Int", _, _), _) =>
            ref.name == "name"
          case _ => false
        },
        s"Expected InvalidSelection for p.name, got: $typeErrors"
      )
    }
  }

  test("struct selection with unknown field emits UnknownField") {
    val code =
      """
        struct Person {
          name: String
        };
        let p: Person = ???;
        let n = p.age;
      """

    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists {
          case TypeError.UnknownField(ref, struct, _) =>
            ref.name == "age" && struct.name == "Person"
          case _ => false
        },
        s"Expected UnknownField for p.age, got: $typeErrors"
      )
    }
  }

  test("term-level type ascription mismatch is rejected") {
    val code =
      """
        let c = 1: String;
      """
    semState(code).map { result =>
      val typeErrors = result.errors.collect { case SemanticError.TypeCheckingError(err) => err }
      assert(
        typeErrors.exists(isStringIntMismatch),
        s"Expected TypeMismatch (String vs Int), got: $typeErrors"
      )
    }
  }

  test("term-level type ascription matching type is accepted") {
    val code =
      """
        let a = 1: Int;
        let b = "hello": String;
      """
    semNotFailed(code).map { _ => () }
  }

  test("lambda return type ascription does not false-positive") {
    val code =
      """
        let f = { x: Int -> x; }: Int;
      """
    semNotFailed(code).map { _ => () }
  }

  // -- Forward reference tests --

  test("forward reference to function with inferred return type") {
    val code =
      """
        fn caller(x: Int): Int = callee x;;
        fn callee(x: Int) = x + 1;;
        let y = caller 1;
      """
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "y" => b }.get
      bnd.typeSpec match
        case Some(TypeRef(_, "Int", _, _)) => // pass
        case other => fail(s"Expected Some(TypeRef(\"Int\")), got $other")
    }
  }

  test("chain of forward references") {
    val code =
      """
        fn a(x: Int) = b x;;
        fn b(x: Int) = c x;;
        fn c(x: Int) = x + 1;;
      """
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "a" => b }.get
      bnd.typeSpec match
        case Some(TypeFn(_, _, TypeRef(_, "Int", _, _))) => // pass
        case other => fail(s"Expected TypeFn returning Int, got $other")
    }
  }

  test("mutual recursion without annotations errors") {
    val code =
      """
        fn ping(x: Int) = pong x;;
        fn pong(x: Int) = ping x;;
      """
    semFailed(code)
  }

  test("mutual recursion with one annotation works") {
    val code =
      """
        fn ping(x: Int): Int = pong x;;
        fn pong(x: Int) = ping x;;
      """
    semNotFailed(code).map { module =>
      val pong = module.members.collectFirst { case b: Bnd if b.name == "pong" => b }.get
      pong.typeSpec match
        case Some(TypeFn(_, _, TypeRef(_, "Int", _, _))) => // pass
        case other => fail(s"Expected TypeFn returning Int, got $other")
    }
  }

  test("backward reference still works") {
    val code =
      """
        fn callee(x: Int) = x + 1;;
        fn caller(x: Int): Int = callee x;;
      """
    semNotFailed(code).map { module =>
      val bnd = module.members.collectFirst { case b: Bnd if b.name == "caller" => b }.get
      bnd.typeSpec match
        case Some(TypeFn(_, _, TypeRef(_, "Int", _, _))) => // pass
        case other => fail(s"Expected TypeFn returning Int, got $other")
    }
  }

  test("forward reference preserves source order in output") {
    val code =
      """
        fn first(x: Int): Int = second x;;
        fn second(x: Int) = x + 1;;
      """
    semNotFailed(code).map { module =>
      val userNames = module.members.collect {
        case b: Bnd if b.name == "first" || b.name == "second" => b.name
      }
      assertEquals(userNames, List("first", "second"))
    }
  }

  test("forward reference reorder keeps unrelated bindings in source order") {
    val code =
      """
        fn alpha(x: Int) = x + 1;;
        fn caller(x: Int): Int = callee x;;
        fn beta(x: Int) = x * 2;;
        fn callee(x: Int) = x - 1;;
        fn gamma(x: Int) = x / 2;;
      """

    semNotFailed(code).map { module =>
      val userNames = module.members.collect {
        case b: Bnd if Set("alpha", "caller", "beta", "callee", "gamma").contains(b.name) =>
          b.name
      }
      assertEquals(userNames, List("alpha", "caller", "beta", "callee", "gamma"))
    }
  }

  test("a positive integer above Int32.MaxValue reports a diagnostic"):
    semFailed("let invalid = 2147483648; let after = 42;")

  test("a negative integer below Int32.MinValue reports a diagnostic"):
    semFailed("let invalid = -2147483649; let after = 42;")

  test("an integer magnitude beyond Long range reports a diagnostic"):
    semFailed("let invalid = 99999999999999999999999999999999; let after = 42;")
