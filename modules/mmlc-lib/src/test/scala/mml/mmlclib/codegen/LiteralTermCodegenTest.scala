package mml.mmlclib.codegen

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.codegen.emitter.{CodeGenReason, CodeGenState, CompileResult, compileTerm}
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.util.error.print.diagnosticMessage

class LiteralTermCodegenTest extends BaseEffFunSuite:

  test("compileTerm handles synthetic bool literals"):
    val boolType = Some(TypeRef(SourceOrigin.Synth, "Bool"))
    val trueLit  = LiteralBool(SourceOrigin.Synth, value = true, typeSpec = boolType)
    val falseLit = LiteralBool(SourceOrigin.Synth, value = false, typeSpec = boolType)

    compileTerm(trueLit, CodeGenState()) match
      case Left(err) =>
        fail(s"Expected synthetic bool literal to compile, got error: ${diagnosticMessage(err)}")
      case Right(result) =>
        assertEquals(result.isLiteral, true)
        assertEquals(result.typeName, "Bool")
        assertEquals(result.register, 1)

    compileTerm(falseLit, CodeGenState()) match
      case Left(err) =>
        fail(s"Expected synthetic bool literal to compile, got error: ${diagnosticMessage(err)}")
      case Right(result) =>
        assertEquals(result.isLiteral, true)
        assertEquals(result.typeName, "Bool")
        assertEquals(result.register, 0)

  test("Float and Double literals emit the 64-bit hex of their own rounded values"):
    val floatLit  = LiteralFloat(SourceOrigin.Synth, 0.1f, typeSpec = synthType("Float"))
    val doubleLit = LiteralDouble(SourceOrigin.Synth, 0.1, typeSpec = synthType("Double"))

    List(
      (floatLit, "Float", "0x3FB99999A0000000"),
      (doubleLit, "Double", "0x3FB999999999999A")
    ).foreach { (lit, typeName, hex) =>
      compileTerm(lit, CodeGenState()) match
        case Left(err) =>
          fail(s"Expected $typeName literal to compile, got error: ${diagnosticMessage(err)}")
        case Right(result) =>
          assertEquals(result.typeName, typeName)
          assertEquals(result.literalValue, hex.some)
    }

  test("a numeric literal without a nominal type fails at the literal"):
    val typeVariable = TypeVariable(SourceOrigin.Synth, "T")
    List(
      LiteralInt(SourceOrigin.Synth, 1L, typeSpec = none) -> CodeGenReason.MissingLiteralType,
      LiteralFloat(SourceOrigin.Synth, 1.5f, typeSpec = none) -> CodeGenReason.MissingLiteralType,
      LiteralDouble(SourceOrigin.Synth, 1.5, typeSpec = none) -> CodeGenReason.MissingLiteralType,
      LiteralDouble(SourceOrigin.Synth, 1.5, typeSpec = typeVariable.some) ->
        CodeGenReason.MissingNominalName(typeVariable)
    ).foreach { (lit, reason) =>
      assertEquals(
        compileTerm(lit, CodeGenState()).leftMap(err => (err.reason, err.node)),
        (reason, lit.some).asLeft[CompileResult]
      )
    }

  private def synthType(name: String): Option[Type] =
    TypeRef(SourceOrigin.Synth, name).some
