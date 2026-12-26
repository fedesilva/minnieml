package mml.mmlclib.codegen

import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.codegen.emitter.CodeGenReason
import mml.mmlclib.test.BaseEffFunSuite
import mml.mmlclib.test.ast.TXBndLambda

class ByNameEmissionTests extends BaseEffFunSuite:

  private def rejectedNode(module: Module): AstNode =
    val result = LlvmIrEmitter.module(
      module.copy(members = module.members.collect { case b: Bnd if b.source.isFromSource => b }),
      none,
      "",
      TargetAbi.AArch64,
      TargetAttributes(none, none),
      false
    )
    val error = result.swap.toOption.getOrElse(fail("Emitted an unlowered by-name input"))
    assertEquals(error.reason, CodeGenReason.UnloweredByName)
    error.node.getOrElse(fail("Missing source of the by-name input"))

  test("a deferred parameter cannot reach an eager entry point"):
    semStateNotFailed("fn ignore(=> value: Int): Int = 0;;").map: state =>
      val module = state.sourceModule
      val params = module.members.collect:
        case TXBndLambda(lambda) if lambda.source.isFromSource => lambda.params
      assertEquals(params.flatten.size, 1)
      assertEquals(rejectedNode(module), params.flatten.head)

  test("an indirect call cannot emit a deferred argument eagerly"):
    semStateNotFailed("fn run(f: => Int -> Int): Int = f 42;;").map: state =>
      val module = state.sourceModule
      rejectedNode(module) match
        case app: App => assert(app.source.isFromSource)
        case other => fail(s"Expected an application, got $other")

  test("the outer application supplies the deferred input of a residual signature"):
    semStateNotFailed("fn run(f: Int -> => Int -> Int): Int = f 1 42;;").map: state =>
      val module = state.sourceModule
      rejectedNode(module) match
        case outer: App =>
          assert(outer.fn.isInstanceOf[App])
          val residual = outer.fn.typeSpec.collect { case fn: TypeFn => fn }
          assertEquals(residual.map(_.parameters.head.evaluation), Evaluation.ByName.some)
        case other => fail(s"Expected the outer call, got $other")

  test("a deferred conditional argument reaches ownership analysis inside a thunk"):
    val code = """
      fn run(b: Bool) =
        { => x: String -> 0 } (if b then readline (); else "a";);
      ;
    """
    semNotFailed(code).map: module =>
      val id    = resolvedBindingId(module, "run", "x")
      val input = module.resolvables.lookup(id).collect { case p: FnParam => p }
      assertEquals(input.map(_.evaluation), Evaluation.Eager.some)
      assert(input.flatMap(_.typeSpec).exists(_.isInstanceOf[TypeFn]))
      val body = module.members
        .collectFirst { case b: Bnd if b.name == "run" => b.value }
        .getOrElse(fail("Missing run"))
      val wrappers = TermTraversal.collect(body) { case l: Lambda if l.params.isEmpty => l }
      assertEquals(wrappers.size, 1)
      val conditions = TermTraversal.collect(wrappers.head.body) { case c: Cond => c }
      assertEquals(conditions.size, 1)
      val condition = conditions.head
      val predicate = resolvedBindingId(module, "run", "b")
      val read = module.members
        .collectFirst { case b: Bnd if b.name == "readline" => b.id }
        .flatten
        .getOrElse(fail("Missing readline"))
      def refs(value: Term) =
        TermTraversal.collect(value) { case ref: Ref => ref.resolvedId }.flatten
      assertEquals(refs(condition.cond), List(predicate))
      assertEquals(refs(condition.ifTrue).count(_ == read), 1)
      assertEquals(refs(body).count(_ == read), 1)

  test("an unlowered ownership binding cannot bypass the by-name guard"):
    semNotFailed("fn run(c: Bool) = if c then 1; else 2;;;").map: module =>
      val binding = module.members
        .collectFirst { case b: Bnd if b.name == "run" => b }
        .getOrElse(fail("Missing run"))
      val source  = binding.source
      val param   = FnParam(source, Name.synth("text"), evaluation = Evaluation.ByName)
      val witness = FnParam(source, Name.synth("owns"))
      val value   = Expr(source, List(LiteralUnit(source, none)))
      val invalid = BindOwnership(source, param, witness, value, value)
      val member  = binding.copy(value = Expr(source, List(invalid)))
      assertEquals(rejectedNode(module.copy(members = List(member))), param)
