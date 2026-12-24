package mml.mmlclib.semantic.stdlib

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.semantic.ResolvablesIndexer

/** Inject FloatingPointMath: `sqrt` and `fabs` for Float and Double, each a call to the LLVM
  * intrinsic of the same name for `float` or `double`. For example, `sqrt 2.0D` calls
  * `llvm.sqrt.f64`.
  */
def injectStandardMath(module: Module): Module =
  val parameter = TypeVariable(SourceOrigin.Synth, "T")
  val functions = List("sqrt", "fabs")
  val protocol = standardProtocol(
    "FloatingPointMath",
    parameter,
    functions.map(name => standardFunctionSignature(name, List("x" -> parameter), parameter))
  )
  val instances = List(
    ("Float", "float", "f32"),
    ("Double", "double", "f64")
  ).map { (typeName, llvmType, intrinsicSuffix) =>
    val members = functions.map { name =>
      val template = s"call $llvmType @llvm.$name.$intrinsicSuffix($llvmType %operand)"
      NativeMember(name, List("x"), NativeImpl(SourceOrigin.Synth, nativeTpl = template.some))
    }
    standardFunctionInstance("FloatingPointMath", typeName, members)
  }

  ResolvablesIndexer.refresh(module.copy(members = protocol :: instances ::: module.members))
