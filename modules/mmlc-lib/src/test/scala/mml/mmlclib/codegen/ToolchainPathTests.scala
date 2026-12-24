package mml.mmlclib.codegen

import cats.effect.IO
import cats.syntax.all.*
import mml.mmlclib.test.BaseEffFunSuite

import java.nio.file.Files

class ToolchainPathTests extends BaseEffFunSuite:

  for mode <- List(CompilationMode.Exe, CompilationMode.Library) do
    test(s"$mode preserves spaced paths and exposes public bindings to the entry point"):
      val source = """
        pub let stride = 7;
        let count = 5;
        pub let size = count * stride;
        pub fn main(): Int = size + 2;;
      """

      withSourceFixture(source, "PathFixture.mml"): (path, initialConfig) =>
        val directory = path.getParent
        val binary    = directory.resolve("output space/program file")
        val output =
          if mode == CompilationMode.Library then directory.resolve("output space/module file.o")
          else binary
        val config = initialConfig.copy(
          mode       = mode,
          outputDir  = directory.resolve("build space"),
          outputName = output.toString.some
        )

        for
          (state, triple, optimizedIr) <- compileWithOptimizedIr(path, config)

          _ <- commandNotFailed(
            List("llvm-as", optimizedIr.toString, "-o", directory.resolve("checked.bc").toString),
            directory
          )
          _ <-
            if mode == CompilationMode.Library then
              val target = state.clangTarget.getOrElse(fail("Missing native target"))
              val driver = directory.resolve("driver.c")
              val runtime = config.outputDir
                .resolve("target")
                .resolve(s"mml_runtime-$triple.o")

              IO.blocking {
                Files.writeString(
                  driver,
                  """extern int pathfixture_main(void);
                    |extern const int pathfixture_stride;
                    |extern int pathfixture_size;
                    |int main(void) {
                    |  if (pathfixture_stride != 7 || pathfixture_size != 35) return 1;
                    |  return pathfixture_main();
                    |}
                    |""".stripMargin
                )
              } *> commandNotFailed(
                List(target.executable.toString, "-fuse-ld=lld") ++ target.flags ++ List(
                  driver.toString,
                  output.toString,
                  runtime.toString,
                  "-lm",
                  "-o",
                  binary.toString
                ),
                directory
              )
            else IO.unit
          _ <- programExits(List(binary.toString), directory, expectedCode = 37)
        yield ()
