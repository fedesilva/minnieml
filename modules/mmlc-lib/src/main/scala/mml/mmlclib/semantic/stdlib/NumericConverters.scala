package mml.mmlclib.semantic.stdlib

import cats.syntax.all.*
import mml.mmlclib.ast.*

/** Explicit conversions between numeric types. The two fptosi templates truncate toward zero and
  * yield LLVM poison for nonfinite inputs or a truncated result outside Int.
  */
private[stdlib] def numericConverters: List[Bnd] =

  def conversion(name: String, param: String, from: String, to: String, template: String): Bnd =
    mkFn(
      name,
      List(typedParam(param, standardType(from))),
      standardType(to),
      NativeImpl(SourceOrigin.Synth, nativeTpl = template.some)
    )

  List(
    conversion("int_to_int64", "i", "Int", "Int64", "sext i32 %operand to i64"),
    conversion("int_to_float", "i", "Int", "Float", "sitofp i32 %operand to float"),
    conversion("float_to_int", "f", "Float", "Int", "fptosi float %operand to i32"),
    conversion("int_to_double", "i", "Int", "Double", "sitofp i32 %operand to double"),
    conversion("double_to_int", "d", "Double", "Int", "fptosi double %operand to i32"),
    conversion("float_to_double", "f", "Float", "Double", "fpext float %operand to double"),
    conversion("double_to_float", "d", "Double", "Float", "fptrunc double %operand to float")
  )
