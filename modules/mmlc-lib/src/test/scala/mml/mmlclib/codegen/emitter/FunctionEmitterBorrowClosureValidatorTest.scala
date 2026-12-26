package mml.mmlclib.codegen.emitter

import mml.mmlclib.ast.*
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.util.error.print.diagnosticMessage

class FunctionEmitterBorrowClosureValidatorTest extends BaseEffFunSuite:

  private val synth = SourceOrigin.Synth

  private def synthRef(name: String): Ref =
    Ref(synth, name)

  private def synthExpr(terms: Term*): Expr =
    Expr(synth, terms.toList)

  test("a shadowing binding cannot hide an escaping loop-local closure"):
    val captured = Ref(synth, "n", resolvedId = Some("parameter"))
    val closure  = Lambda(synth, Nil, synthExpr(captured), List(Capture.CapturedRef(captured)))
    val outer    = FnParam(synth, Name.synth("f"), id = Some("outer"))
    val inner    = FnParam(synth, Name.synth("f"), id = Some("inner"))
    val statements = List(
      BoundStatement(Some(outer), synthExpr(closure)),
      BoundStatement(Some(inner), synthExpr(captured))
    )

    def returning(param: FnParam) =
      val result = Ref(synth, param.name, resolvedId = param.id)
      validateLoopifiedBorrowClosures(TailRecExit(statements, synthExpr(result)))

    assert(returning(inner).isRight)
    assertEquals(
      returning(outer).swap.toOption.map(_.reason),
      Some(CodeGenReason.EscapingLoopBorrowClosure)
    )

  test("validator allows immediately-invoked borrow lambdas on loopified paths") {
    val param = FnParam(synth, Name.synth("y"))
    val lambda = Lambda(
      source   = synth,
      params   = List(param),
      body     = synthExpr(synthRef("n")),
      captures = List(Capture.CapturedRef(synthRef("n")))
    )
    val body = TailRecCall(
      preStatements = List(
        BoundStatement(
          binding = Some(FnParam(synth, Name.synth("next"))),
          expr    = synthExpr(App(synth, lambda, synthExpr(synthRef("acc"))))
        )
      ),
      args = List(synthExpr(synthRef("next")))
    )

    validateLoopifiedBorrowClosures(body) match
      case Left(err) =>
        fail(s"Expected direct lambda invocation to validate, got: ${diagnosticMessage(err)}")
      case Right(_) =>
        ()
  }
