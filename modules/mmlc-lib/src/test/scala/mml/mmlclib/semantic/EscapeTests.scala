package mml.mmlclib.semantic

import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.*
import mml.mmlclib.test.BaseEffFunSuite

/** Which parameters, new arrays and closures can outlive the function that receives or creates
  * them.
  */
class EscapeTests extends BaseEffFunSuite:

  /** Checks the parameters that outlive their function, written as `function.parameter`, and the
    * source lines of the array literals and closures that outlive the function around them.
    */
  private def check(name: String, source: String)(
    parameters:   Set[String] = Set.empty,
    literalLines: Set[Int]    = Set.empty,
    closureLines: Set[Int]    = Set.empty
  ): Unit =
    test(name) {
      semState(source).map { state =>
        assertEquals(state.errors.toList, Nil)
        val module  = state.module
        val escapes = OwnershipAnalyzer.escapes(module)

        val written = module.members.collect {
          case binding: Bnd if binding.source.isFromSource => binding
        }
        val found = for
          binding <- written
          lambda <- binding.value.terms.collect { case lambda: Lambda => lambda }
          param <- lambda.params
          if param.id.exists(escapes.parameters)
        yield s"${binding.name}.${param.name}"

        def isLiteral(app: App): Boolean =
          ApplicationQueries.applicationNodes(app)._1 match
            case Ref(resolvedId = Some(id)) =>
              module.resolvables
                .lookup(id)
                .collect { case binding: Bnd => binding }
                .flatMap(IntrinsicBody.operation)
                .contains(ArrayOp.Literal)
            case _ => false

        def lines(isExpected: PartialFunction[Term, Term]): Set[Int] =
          written
            .flatMap(binding => TermTraversal.collect(binding.value)(isExpected))
            .filter(escapes.isCreatedBy)
            .flatMap(_.spanOpt.map(_.start.line))
            .toSet

        assertEquals(found.toSet, parameters)
        assertEquals(lines { case app: App if isLiteral(app) => app }, literalLines)
        assertEquals(lines { case lambda: Lambda => lambda }, closureLines)
      }
    }

  check(
    "a value escapes in the result, in a slot of a parameter and in a module value",
    """let grid = [["old"]];
fn keep(~a: Array String): Array (Array String) = [a];;
fn put(rows: Array (Array String), ~a: Array String): Unit = rows.[0] = a;;
fn store(~a: Array String): Unit = grid.[0] = a;;
fn local(~a: Array String): Unit =
  let rows = [["old"]];
  rows.[0] = a;
  println rows.[0].[0];
;
pub fn main(): Unit = println "x";;
"""
  )(parameters = Set("keep.a", "put.a", "store.a"), literalLines = Set(1, 2))

  check(
    "a value escapes through local names, branches and other containers",
    """struct Box { items: Array Int, name: String };
fn direct(): Array Int = [1];;
fn named(): Array Int = let xs = [1]; xs;;
fn boxed(): Box =
  let xs = [1, 2];
  let ys = [2];
  println (int_to_str (length ys));
  Box xs "b";
;
fn either(~a: Array Int, ~b: Array Int, c: Bool): Array Int = if c then a; else b;;;
fn deep(~a: Array Int): Array (Array (Array Int)) =
  let inner = [a];
  let outer = [[[3]]];
  outer.[0] = inner;
  outer;
;
pub fn main(): Unit = println "x";;
"""
  )(
    parameters   = Set("either.a", "either.b", "deep.a"),
    literalLines = Set(2, 3, 5, 12, 13)
  )

  check(
    "a value escapes when the called function lets it escape",
    """fn first(~a: Array Int): Array Int = second a;;
fn second(~a: Array Int): Array Int = a;;
fn uses(~a: Array Int): Int = length a;;
fn calls(~a: Array Int): Int = uses a;;
pub fn main(): Unit =
  let xs = first [1];
  println (int_to_str (calls [2]));
  println (int_to_str (length xs));
;
"""
  )(parameters = Set("first.a", "second.a"))

  check(
    "a value escapes in a recursion that stores it",
    """fn fill(rows: Array (Array Int), i: Int): Unit =
  if i < length rows then
    rows.[i] = [i];
    fill rows (i + 1);
  ;
;
fn sum(xs: Array Int, i: Int): Int =
  if i < length xs then xs.[i] + (sum xs (i + 1)); else 0;;
;
pub fn main(): Unit =
  let rows = [[0]];
  fill rows 0;
  println (int_to_str (sum [1, 2] 0));
;
"""
  )(literalLines = Set(3))

  check(
    "the caller that supplies a function decides whether its argument escapes",
    """let grid = [[0]];
fn put(~a: Array Int): Unit = grid.[0] = a;;
fn show(~a: Array Int): Unit = println (int_to_str (length a));;
fn on_put(f: Array Int -> Unit, ~a: Array Int): Unit = f a;;
fn on_show(f: Array Int -> Unit, ~a: Array Int): Unit = f a;;
fn through(f: Array Int -> Unit): Unit = on_put f [1];;
pub fn main(): Unit =
  through put;
  on_put put [2];
  on_show show [3];
;
"""
  )(parameters = Set("put.a"), literalLines = Set(1, 6, 9))

  check(
    "a captured value escapes with the closure that owns it",
    """fn make(~a: Array Int): Unit -> Unit = ~{ println (int_to_str (length a)); };;
fn run(~a: Array Int): Unit =
  let f = ~{ println (int_to_str (length a)); };
  f ();
;
pub fn main(): Unit =
  let f = make [1];
  f ();
  run [2];
;
"""
  )(parameters = Set("make.a"), closureLines = Set(1))

  // The parameter of `local` counts although its closure stays in the function, because all
  // closures of one lambda share a name for the array that they own.
  check(
    "a value escapes into an array that a closure owns",
    """struct Holder { run: Array Int -> Unit };
fn store(h: Holder, ~a: Array Int): Unit = h.run a;;
fn make(): Array Int -> Unit =
  let rows = [[0]];
  ~{ ~x: Array Int -> rows.[0] = x; };
;
fn local(~a: Array Int): Unit =
  let rows = [[0]];
  let f = ~{ ~x: Array Int -> rows.[0] = x; };
  f a;
;
pub fn main(): Unit = store (Holder (make ())) [1];;
"""
  )(
    parameters   = Set("store.a", "local.a"),
    literalLines = Set(4, 12),
    closureLines = Set(5)
  )

  check(
    "a value in an initializer escapes into an array that a module closure owns",
    """fn make(): Array Int -> Unit =
  let rows = [[0]];
  ~{ ~x: Array Int -> rows.[0] = x; };
;
let add = make ();
let done = add [1];
pub fn main(): Unit = println "x";;
"""
  )(literalLines = Set(2, 6), closureLines = Set(3))

  check(
    "a value escapes when native code takes it",
    """fn take(~a: Array Int): Unit = @metal:ffi;;
fn look(a: Array Int): Unit = @metal:ffi;;
fn give(~a: Array Int): Unit = take a;;
fn lend(~a: Array Int): Unit = look a;;
pub fn main(): Unit =
  give [1];
  lend [2];
;
"""
  )(parameters = Set("give.a"), literalLines = Set(6))
