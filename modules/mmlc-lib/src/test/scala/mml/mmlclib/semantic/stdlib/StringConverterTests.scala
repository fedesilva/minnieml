package mml.mmlclib.semantic.stdlib

import cats.effect.{IO, Resource}
import cats.syntax.all.*
import mml.mmlclib.ast.*
import mml.mmlclib.semantic.{ProtocolError, SemanticError, TypeChecker}
import mml.mmlclib.test.BaseEffFunSuite

import scala.io.Source

class StringConverterTests extends BaseEffFunSuite:

  List(
    ("Int", "-42", "int_to_str"),
    ("Float", "1.25", "float_to_str"),
    ("Int64", "large ()", "int64_to_str"),
    ("Int8", "small8 ()", "int8_to_str"),
    ("Int16", "small16 ()", "int16_to_str"),
    ("Double", "precise ()", "double_to_str"),
    ("Bool", "true", "bool_to_str"),
    ("Char", "letter ()", "char_to_str"),
    ("SizeT", "large_size ()", "sizet_to_str"),
    ("Unit", "()", "unit_to_str"),
    ("String", "\"text\"", "__clone_String"),
    ("CString", "to_cstr \"text\"", "cstring_to_str")
  ).foreach { (typeName, argument, symbol) =>
    test(s"ToString $typeName resolves to its concrete allocating runtime member"):
      assertStringConverter(
        scalarInputs + s"let result = to_str ($argument);",
        Converter("ToString", "to_str", typeName, List(typeName), symbol)
      )
  }

  List(
    ("Float", "1.5", "float_to_str_fixed"),
    ("Double", "1.5D", "double_to_str_fixed")
  ).foreach { (typeName, argument, symbol) =>
    test(s"ToFixedString $typeName resolves to its allocating runtime member with a digit count"):
      assertStringConverter(
        s"let result = to_str_fixed $argument 2;",
        Converter("ToFixedString", "to_str_fixed", typeName, List(typeName, "Int"), symbol)
      )
  }

  test("the reference prelude and injected converters expose the same contract"):
    Resource.fromAutoCloseable(IO.blocking(Source.fromResource("prelude.mml"))).use { resource =>
      val section = resource.mkString
        .split("// String converter protocols", 2)
        .last
        .split("// I/O and strings", 2)
        .head
      parseNotFailed(section).map { parsed =>
        assertConverterContract(parsed)
        assertConverterContract(injectStringConverters(parsed.copy(members = Nil)))
      }
    }

  List(
    ("Int32", "Int", "add i32 7, 0"),
    ("Byte", "Int8", "add i8 7, 0"),
    ("Word", "Int8", "add i8 7, 0")
  ).foreach { (alias, instanceType, template) =>
    test(s"ToString $alias reuses the $instanceType instance"):
      val source = s"""
        fn input(): $alias = @metal:tpl["$template"];;
        let result = to_str (input ());
      """
      parseNotFailed(source).map { parsed =>
        val initial = prepareForTypeChecking(source, parsed)
        assertEquals(initial.errors, Vector.empty)
        val checked = TypeChecker.rewriteModule(initial)
        assertEquals(checked.errors, Vector.empty)
        val canonical = protocolImplementation(checked, "ToString", instanceType, "to_str")
        val aliased   = protocolImplementation(checked, "ToString", alias, "to_str")
        assertEquals(aliased.id, canonical.id)
      }
  }

  test("ToString does not invent an instance for arrays"):
    val source = "let text = to_str (ar_int_new 1);"
    parseNotFailed(source).map { parsed =>
      val initial = prepareForTypeChecking(source, parsed)
      assertEquals(initial.errors, Vector.empty)
      val checked = TypeChecker.rewriteModule(initial)
      assert(checked.visibleErrors.exists {
        case SemanticError.ProtocolErrorFound(_: ProtocolError.MissingInstance, _) => true
        case _ => false
      })
    }

  test("converting a null CString reports the runtime precondition"):
    assertPanics(
      """
        fn null_cstring(): CString = @metal:tpl["inttoptr i64 0 to ptr"];;
        pub fn main(): Unit = println (to_str (null_cstring ()));;
      """,
      "NullCStringToString",
      "panic: cstring_to_str: null CString"
    )

  test("a negative digit count for ToFixedString reports the runtime precondition"):
    assertPanics(
      "pub fn main(): Unit = println (to_str_fixed 1.5D (-1));;",
      "NegativeFixedDigits",
      "panic: to_str_fixed: negative digit count"
    )

  // 2147483336 is INT32_MAX - 311, the smallest digit count the runtime bound rejects. snprintf can
  // format 1.5 with that many digits, so this case fails if the bound is loosened. snprintf cannot
  // format INT32_MAX digits, so that case fails if the bound check moves after the snprintf
  // failure check. Each program prints the result's length, not the result, so a loosened bound
  // fails the 2147483336 case on its exit code instead of sending a ~2 GB line into
  // `programExits`' in-memory capture.
  List("BoundaryFixedDigits" -> 2147483336, "MaxFixedDigits" -> 2147483647).foreach {
    (fixture, digits) =>
      test(s"$digits digits for ToFixedString reports the String length bound"):
        assertPanics(
          s"""
            pub fn main(): Unit =
              let text = to_str_fixed 1.5D $digits;
              println (to_str text.length);
            ;
          """,
          fixture,
          "panic: to_str_fixed: digit count exceeds the String length bound"
        )
  }

  // -1.7e308 has as many characters before the decimals as any Double: a sign and 309 integer
  // digits. MML has no exponent literals, so the literal spells out the digits. At 2147483335
  // digits, the largest count the bound accepts, its result is INT32_MAX - 1 bytes, so this case
  // fails if the bound is tightened. The program prints the length instead of the ~2 GB result,
  // which `programExits` would hold in memory. It runs once, at O3, because each run allocates
  // about 2 GB; ASan checks the write of the maximal result and that it is freed.
  test("the largest accepted digit count for ToFixedString formats a Double of maximal length"):
    val maximalLengthDouble = s"(-17${"0" * 307}.0D)"
    runSanitizedProgram(
      s"""
        pub fn main(): Unit =
          let text = to_str_fixed $maximalLengthDouble 2147483335;
          println (to_str text.length);
        ;
      """,
      "LargestFixedDigits",
      optLevel = 3,
      List("2147483646")
    )

  List(0, 3).foreach { optimization =>
    test(s"ToString direct calls and inferred function values execute at O$optimization"):
      runSanitizedProgram(
        scalarInputs + """
          pub fn main(): Unit =
            println (to_str (-42));
            println (to_str 1.25);
            println (to_str (large ()));
            println (to_str (small8 ()));
            println (to_str (small16 ()));
            println (to_str (precise ()));
            println (to_str true);
            println (to_str false);
            println (to_str (letter ()));
            println (to_str (large_size ()));
            println (to_str ());
            println (to_str "text");
            let ctext = to_cstr "ctext";
            println (to_str ctext);
            println (to_str ctext);
            let integer = to_str;
            let floating = to_str;
            let wide = to_str;
            println (integer 7);
            println (floating 2.5);
            println (wide (large ()));
          ;
        """,
        s"StringConvertersO$optimization",
        optLevel = optimization,
        expectedOutput = List(
          "-42",
          "1.25",
          "4294967303",
          "-128",
          "-32768",
          "1.0000000000000002",
          "true",
          "false",
          "A",
          "18446744073709551615",
          "()",
          "text",
          "ctext",
          "ctext",
          "7",
          "2.5",
          "4294967303"
        )
      )

    test(s"string converters preserve source ownership and embedded NUL at O$optimization"):
      runSanitizedProgram(
        scalarInputs + """
          fn consume(~value: String): Unit = println (to_str value.length);;
          pub fn main(): Unit =
            let nul = to_str (zero_char ());
            println (to_str nul.length);
            let source = "a" ++ nul ++ "b";
            let copy = to_str source;
            println (to_str (str_eq source copy));
            consume copy;
            println (to_str source.length);
            let empty = to_str "";
            println (to_str empty.length);
            let ctext = to_cstr source;
            let from_c = to_str ctext;
            consume from_c;
            println (to_str ctext);
          ;
        """,
        s"StringConverterOwnershipO$optimization",
        optLevel       = optimization,
        expectedOutput = List("1", "true", "3", "3", "0", "1", "a")
      )

    // `0.1` with 20 decimals shows the Double value and with 10 the Float value, which the runtime
    // widens exactly before formatting. `1.25` is exact, so one decimal rounds the tie to even.
    test(s"ToFixedString formats directly, partially applied, and as a value at O$optimization"):
      runSanitizedProgram(
        """
          pub fn main(): Unit =
            println (to_str_fixed (-0.16907516382852447D) 9);
            println (to_str_fixed 0.1D 20);
            println (to_str_fixed 0.1 10);
            println (to_str_fixed 2.75D 0);
            println (to_str_fixed 1.5 3);
            let half = to_str_fixed 2.5;
            println (half 2);
            let fixed = to_str_fixed;
            println (fixed 1.25D 1);
          ;
        """,
        s"StringFixedConverterO$optimization",
        optLevel = optimization,
        expectedOutput = List(
          "-0.169075164",
          "0.10000000000000000555",
          "0.1000000015",
          "3",
          "1.500",
          "2.50",
          "1.2"
        )
      )
  }

  /** One string converter: the member of `protocol` for `typeName`, its parameter types (the
    * converted type first), and the native symbol that implements it.
    */
  private case class Converter(
    protocol:   String,
    member:     String,
    typeName:   String,
    paramTypes: List[String],
    symbol:     String
  )

  /** Checks that the `converter.member` reference in the `result` binding of `source` selects the
    * instance member `stdlib::instance::<protocol>::<type>::<member>`. Also checks that this member
    * is a native allocating function that takes `converter.paramTypes`, returns String, and has
    * native symbol `converter.symbol`.
    */
  private def assertStringConverter(source: String, converter: Converter): IO[Unit] =
    assertProtocolSelection(
      source,
      converter.protocol,
      converter.typeName,
      converter.member,
      paramTypes = converter.paramTypes,
      returnType = "String"
    ).map { implementation =>
      val memberId =
        s"stdlib::instance::${converter.protocol}::${converter.typeName}::${converter.member}"
      assertEquals(implementation.id, memberId.some)
      assertEquals(nativeBody(implementation).nativeSymbol, converter.symbol.some)
      assertEquals(nativeBody(implementation).memEffect, MemEffect.Alloc.some)
    }

  /** Checks that `source` aborts with `message` on stderr. */
  private def assertPanics(source: String, name: String, message: String): IO[Unit] =
    runFailingProgram(source, name, expectedCode = 134, expectedError = message)

  /** One converter protocol's expected contract: its member, parameter types (`'T` for the type
    * parameter), arity, and the runtime symbol of each instance by concrete type.
    */
  private case class ConverterContract(
    protocol:   String,
    member:     String,
    paramTypes: List[String],
    arity:      CallableArity,
    symbols:    Map[String, String]
  )

  /** Checks that `module` declares exactly the ToString and ToFixedString protocols with their
    * borrowing signatures, arities, and String result, and one allocating native instance per
    * expected type with its runtime symbol.
    */
  private def assertConverterContract(module: Module): Unit =
    val protocols = module.members.collect { case protocol: Protocol => protocol }
    assertEquals(protocols.map(_.name), List("ToString", "ToFixedString"))
    val contracts = List(
      ConverterContract("ToString", "to_str", List("'T"), CallableArity.Unary, toStringSymbols),
      ConverterContract(
        "ToFixedString",
        "to_str_fixed",
        List("'T", "Int"),
        CallableArity.Binary,
        Map("Float" -> "float_to_str_fixed", "Double" -> "double_to_str_fixed")
      )
    )
    val instances = module.members.collect { case instance: ProtocolInstance => instance }

    contracts.foreach { contract =>
      val protocol  = protocols.find(_.name == contract.protocol).getOrElse(fail(contract.protocol))
      val signature = protocolSignature(module, contract.protocol, contract.member)
      assertEquals(signature.params.map(_.consuming), contract.paramTypes.map(_ => false))
      assertEquals(
        signature.params.map(param => typeName(param.typeAsc, protocol)),
        contract.paramTypes
      )
      assertEquals(typeName(signature.returnType.some, protocol), "String")
      assertEquals(signature.meta.origin, BindingOrigin.Function)
      assertEquals(signature.meta.arity, contract.arity)

      val implementations = instances
        .filter(_.protocol.nameNode.value == contract.protocol)
        .map { instance =>
          assertEquals(instance.members.size, 1)
          val member = instance.members.head
          assertEquals(member.origin, BindingOrigin.Function)
          assertEquals(member.binding.name, contract.member)
          val native = nativeBody(member.binding)
          assertEquals(native.memEffect, MemEffect.Alloc.some)
          typeName(instance.concreteType.some, protocol) -> native.nativeSymbol
        }
      assertEquals(implementations.toMap, contract.symbols.view.mapValues(_.some).toMap)
      assertEquals(implementations.size, contract.symbols.size)
    }

    assertEquals(instances.size, contracts.map(_.symbols.size).sum)

  /** Names a declared type, or `'T` for the protocol's type parameter. */
  private def typeName(tpe: Option[Type], protocol: Protocol): String = tpe match
    case Some(variable: TypeVariable) if variable.name == protocol.typeParameter.name => "'T"
    case Some(reference: TypeRef) => reference.name
    case other => fail(s"Expected a type reference or the protocol's type parameter, got $other")

  private val toStringSymbols = Map(
    "Int" -> "int_to_str",
    "Float" -> "float_to_str",
    "Int64" -> "int64_to_str",
    "Int8" -> "int8_to_str",
    "Int16" -> "int16_to_str",
    "Double" -> "double_to_str",
    "Bool" -> "bool_to_str",
    "Char" -> "char_to_str",
    "SizeT" -> "sizet_to_str",
    "Unit" -> "unit_to_str",
    "String" -> "__clone_String",
    "CString" -> "cstring_to_str"
  )

  private val scalarInputs = """
    fn large(): Int64 = @metal:tpl["add i64 4294967296, 7"];;
    fn small8(): Int8 = @metal:tpl["add i8 -128, 0"];;
    fn small16(): Int16 = @metal:tpl["add i16 -32768, 0"];;
    fn precise(): Double = @metal:tpl["fadd double 0x3FF0000000000001, 0.0"];;
    fn letter(): Char = @metal:tpl["add i8 65, 0"];;
    fn zero_char(): Char = @metal:tpl["add i8 0, 0"];;
    fn large_size(): SizeT = @metal:tpl["add i64 -1, 0"];;
  """

  private def nativeBody(binding: Bnd): NativeImpl =
    TermTraversal.collect(binding.value) { case native: NativeImpl => native } match
      case List(native) => native
      case other => fail(s"Expected one native implementation, got $other")
