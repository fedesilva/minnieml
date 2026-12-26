package mml.mmlclib.semantic

import mml.mmlclib.ast.*
import mml.mmlclib.compiler.{CompilerConfig, CompilerState}
import mml.mmlclib.parser.SourceInfo
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.test.ast.termLambda

class ClosureMemoryFnGeneratorTests extends BaseEffFunSuite:

  private val synth   = SourceOrigin.Synth
  private val intType = TypeRef(synth, "Int", Some("stdlib::typealias::Int"))

  private def qualifierLambda(term: Term): Option[Lambda] =
    term match
      case ref: Ref =>
        ref.qualifier.flatMap(termLambda)
      case _ =>
        None

  test("a closure under a qualifier has distinct slots for same-named captures") {
    val capturedRef = Ref(
      source     = synth,
      name       = "a",
      typeSpec   = Some(intType),
      resolvedId = Some("Test::bnd::main::a")
    )
    val innerRef = capturedRef.copy(resolvedId = Some("Test::bnd::main::inner::a"))
    val boolType = TypeRef(synth, "Bool", Some("stdlib::typedef::Bool"))
    val choice = Cond(
      synth,
      Expr(synth, List(LiteralBool(synth, true, Some(boolType)))),
      Expr(synth, List(capturedRef)),
      Expr(synth, List(innerRef))
    )
    val lambda = Lambda(
      source   = synth,
      params   = List(FnParam(synth, Name.synth("x"), typeAsc = Some(intType))),
      body     = Expr(synth, List(choice)),
      captures = List(capturedRef, innerRef).map(Capture.CapturedRef(_))
    )
    val selectedRef = Ref(
      source    = synth,
      name      = "field",
      qualifier = Some(TermGroup(synth, Expr(synth, List(lambda))))
    )
    val binding = Bnd(
      source   = synth,
      nameNode = Name.synth("main"),
      value    = Expr(synth, List(selectedRef)),
      id       = Some("Test::bnd::main")
    )
    val module = Module(
      source     = synth,
      name       = "Test",
      visibility = Visibility.Public,
      members    = List(binding)
    )

    val rewritten = ClosureMemoryFnGenerator
      .rewriteModule(CompilerState.empty(module, SourceInfo(""), CompilerConfig.default))
      .module

    val rewrittenLambda = rewritten.members
      .collectFirst { case bnd: Bnd =>
        bnd.value.terms.collectFirst(Function.unlift(qualifierLambda))
      }
      .flatten
      .getOrElse(fail("Expected lambda nested under selection qualifier"))

    val layoutId = rewrittenLambda.meta
      .flatMap(_.envLayoutId)
      .getOrElse(fail("Expected environment layout identity on qualifier lambda"))

    val layout = ClosureEnvironments
      .layout(rewrittenLambda, rewritten.resolvables)
      .getOrElse(fail(s"Expected registered environment layout '$layoutId'"))
    assertEquals(layout.fields.flatMap(_.id).distinct.size, 2)
  }
