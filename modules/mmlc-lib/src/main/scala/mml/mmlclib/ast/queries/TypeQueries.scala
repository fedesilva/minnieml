package mml.mmlclib.ast.queries

import cats.syntax.option.*
import mml.mmlclib.ast.*

/** Computed types, alias expansion, nominal declarations, and type display names. */
object TypeQueries:

  /** Follows resolved aliases, single-type groups, and schemes, preserving nominal types. Aliases
    * prefer their computed type. Alias cycles yield None; absent or unindexed identities retain the
    * reference.
    */
  def canonical(tpe: Type, index: ResolvablesIndex): Option[Type] =

    @scala.annotation.tailrec
    def loop(current: Type, seen: Set[String]): Option[Type] = current match

      case TypeGroup(_, List(inner)) => loop(inner, seen)

      case TypeScheme(_, _, body) => loop(body, seen)

      case ref: TypeRef =>
        ref.resolvedId.flatMap(index.lookupType) match

          case Some(alias: TypeAlias) if !ref.resolvedId.exists(seen.contains) =>
            loop(alias.typeSpec.getOrElse(alias.typeRef), seen ++ ref.resolvedId)

          case Some(_: TypeAlias) => None

          case _ => Some(ref)

      case other => Some(other)

    loop(tpe, Set.empty)

  /** The computed type of a term. Only an untyped reference can inherit the computed type of its
    * resolved declaration.
    */
  def valueType(term: Term, index: ResolvablesIndex): Option[Type] =
    term.typeSpec.orElse {
      term match
        case ref: Ref =>
          ref.resolvedId
            .flatMap(index.lookup)
            .collect { case value: Typeable => value }
            .flatMap(_.typeSpec)
        case _ => none
    }

  /** Resolve an array through the same aliases, groups and schemes as other type queries. */
  def asArray(tpe: Type, index: ResolvablesIndex): Option[TypeArray] =
    canonical(tpe, index).collect { case array: TypeArray => array }

  /** The given type and the types of its struct fields and array elements, at any depth. A
    * recursive struct or array contributes its parts once.
    */
  def parts(tpe: Type, index: ResolvablesIndex): List[Type] =

    def loop(current: Type, structs: Set[String], arrays: Set[TypeArray]): List[Type] =
      val inner = asArray(current, index) match

        case Some(array) if arrays.contains(array) => Nil
        case Some(array) => loop(array.element, structs, arrays + array)

        case None =>
          declaration(current, index).filterNot(_.id.exists(structs.contains)).toList.flatMap {
            declared =>
              val fields = declared match
                case struct: TypeStruct => struct.fields.toList.map(_.typeSpec)
                case TypeDef(typeSpec = Some(native: NativeStruct)) => native.fields.map(_._2)
                case _ => Nil
              fields.flatMap(loop(_, structs ++ declared.id, arrays))
          }

      current :: inner

    loop(tpe, Set.empty, Set.empty)

  /** The element types of every array in a value of this type, including nested arrays. */
  def arrayElements(tpe: Type, index: ResolvablesIndex): List[Type] =
    parts(tpe, index).flatMap(asArray(_, index)).map(_.element)

  /** Returns a direct struct or the nominal declaration of a canonical type's resolved identity. */
  def declaration(tpe: Type, index: ResolvablesIndex): Option[ResolvableType] =
    canonical(tpe, index).flatMap {
      case ref:    TypeRef => ref.resolvedId.flatMap(index.lookupType)
      case struct: TypeStruct => struct.some
      case _ => none
    }

  /** The display name carried by a type reference or struct, without expanding aliases. */
  def getTypeName(t: Type): Option[String] = t match
    case ref:    TypeRef => ref.name.some
    case struct: TypeStruct => struct.name.some
    case _ => none
