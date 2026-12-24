package mml.mmlclib.codegen

import cats.effect.IO
import mml.mmlclib.test.BaseEffFunSuite

import java.nio.file.Files

class ToolchainOptimizationTests extends BaseEffFunSuite:

  test("module visibility controls linkage independently of how values are initialized"):
    val source = """
      let stride = 7;
      priv let enabled = true;
      prot let label = "hello";
      pub let count = 5;
      let size = count * stride;
      pub let total = size + 2;
      let fraction = 0.25;
      let dt = 0.01D;
    """

    compileAndGenerate(source).map: ir =>
      def assertInitializer(name: String, typ: String): Unit =
        val body  = functionBody(ir, s"_init_global_test_$name")
        val store = s"""store $typ [^,]+, ptr @test_$name(, .*)?"""
        assert(body.linesIterator.exists(_.trim.matches(store)), body)

      assert(ir.contains("@test_stride = internal constant i32 7"))
      assert(ir.contains("@test_enabled = internal constant i1 true"))
      assert(ir.contains("@test_label = internal constant %struct.String { i32 5, ptr @"))
      assert(ir.contains("@test_count = constant i32 5"))

      assert(ir.contains("@test_size = internal global i32 zeroinitializer"))
      assert(ir.contains("@test_total = global i32 zeroinitializer"))
      assert(ir.contains("@test_fraction = internal global float zeroinitializer"))
      assert(ir.contains("@test_dt = internal global double zeroinitializer"))

      assertInitializer("size", "i32")
      assertInitializer("total", "i32")
      assertInitializer("fraction", "float")
      assertInitializer("dt", "double")

  test("O3 propagates a public module value into main after executable internalization"):
    val source = """
      let stride = 7;
      pub let size = 5 * stride;
      pub fn main(): Int = size;;
    """

    withSourceFixture(source, "Dimensions.mml"): (path, initialConfig) =>
      val config = initialConfig.copy(mode = CompilationMode.Exe, optLevel = 3)

      for
        (state, triple, irPath) <- compileWithOptimizedIr(path, config)

        ir <- IO.blocking(Files.readString(irPath))
        body = functionBody(ir, "main")
        _    = assert(body.linesIterator.exists(_.trim == "ret i32 35"), body)

        binary = config.executablePath(state.module.name, triple)
        _ <- programExits(List(binary.toString), path.getParent, expectedCode = 35)
      yield ()
