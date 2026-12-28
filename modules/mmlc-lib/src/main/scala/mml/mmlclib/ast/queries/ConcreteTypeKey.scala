package mml.mmlclib.ast.queries

import cats.syntax.all.*
import mml.mmlclib.ast.*

/** Canonical identity of a concrete type, independent of source locations and aliases.
  *
  * A nominal type uses its resolved declaration ID. Metres and Seconds have distinct keys even when
  * both have the LLVM representation i64. If Count aliases Int, the two names share a key.
  *
  * An array key contains its element's key, so Array Count and Array Int also share a key. Function
  * and tuple keys include their component keys. Function inputs distinguish by-name from eager
  * evaluation.
  */
enum ConcreteTypeKey derives CanEqual:
  case Nominal(id: String)
  case Unit
  case ArrayOf(element: ConcreteTypeKey)
  case ByName(value: ConcreteTypeKey)
  case Function(params: List[ConcreteTypeKey], result: ConcreteTypeKey)
  case Tuple(elements: List[ConcreteTypeKey])

  /** Text for this key that is valid inside an identifier. Different keys have different symbols.
    */
  def symbol: String = this match
    case Nominal(id) =>
      val encoded = id.iterator.map(c => f"${c.toInt}%04x").mkString
      s"N${id.length}_$encoded"
    case Unit => "U"
    case ArrayOf(element) => s"A${element.symbol}"
    case ByName(value) => s"B${value.symbol}"
    case Function(params, result) =>
      s"F${params.size}_${params.map(_.symbol).mkString}${result.symbol}"
    case Tuple(elements) => s"T${elements.size}_${elements.map(_.symbol).mkString}"

object ConcreteTypeKey:

  /** The key shared by a concrete type and its aliases, or the part of the type that has no key.
    *
    * Resolve aliases through declaration IDs; never use source spelling or native layout as
    * identity. Grouping such as (Int) does not change the key, and the built-in Unit declaration
    * shares its key with TypeUnit. A user-defined nominal type named Unit remains distinct.
    *
    * Function keys include the evaluation mode of each input. Alias expansion tracks visited
    * aliases so a cycle fails instead of looping. Unresolved references, type variables, quantified
    * type schemes, and unsupported type forms return the offending type.
    */
  def from(tpe: Type, index: ResolvablesIndex): Either[Type, ConcreteTypeKey] =

    def loop(current: Type, aliases: Set[String]): Either[Type, ConcreteTypeKey] =
      current match
        case ref: TypeRef =>
          ref.resolvedId.flatMap(index.lookupType) match
            case Some(alias: TypeAlias)
                if alias.id == ref.resolvedId && !alias.id.exists(aliases.contains) =>
              loop(alias.typeSpec.getOrElse(alias.typeRef), aliases ++ alias.id)
            case Some(declaration: TypeDef) if declaration.id == ref.resolvedId =>
              declaration.id
                .map(id =>
                  if id == DeclarationIds.standardTypeDefinition("Unit") then ConcreteTypeKey.Unit
                  else ConcreteTypeKey.Nominal(id)
                )
                .toRight(current)
            case Some(struct: TypeStruct) if struct.id == ref.resolvedId =>
              struct.id
                .map(ConcreteTypeKey.Nominal(_))
                .toRight(current)
            case _ => current.asLeft
        case struct: TypeStruct =>
          struct.id
            .filter(id =>
              index.lookupType(id).exists {
                case node: TypeStruct => node.id.contains(id)
                case _ => false
              }
            )
            .map(ConcreteTypeKey.Nominal(_))
            .toRight(current)
        case TypeGroup(_, List(inner)) => loop(inner, aliases)
        case TypeScheme(_, Nil, body) => loop(body, aliases)
        case array:    TypeArray => loop(array.element, aliases).map(ConcreteTypeKey.ArrayOf(_))
        case _:        TypeUnit => ConcreteTypeKey.Unit.asRight
        case function: TypeFn =>
          for
            params <- function.parameters.toList.traverse: input =>
              loop(input.tpe, aliases).map: key =>
                if input.evaluation == Evaluation.ByName then ConcreteTypeKey.ByName(key) else key
            result <- loop(function.returnType, aliases)
          yield ConcreteTypeKey.Function(params, result)
        case tuple: TypeTuple =>
          tuple.elements.traverse(loop(_, aliases)).map(ConcreteTypeKey.Tuple(_))
        case _ => current.asLeft

    loop(tpe, Set.empty)
