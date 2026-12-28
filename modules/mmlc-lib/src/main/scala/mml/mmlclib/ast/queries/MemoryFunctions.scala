package mml.mmlclib.ast.queries

import mml.mmlclib.ast.*

/** Resolves destructors for nominal types and intrinsic arrays. */
object MemoryFunctions:

  /** A destructor's lookup name and binding identity, which may be reserved during generation. */
  final case class Target(name: String, id: String)

  /** Finds the destructor for a type. Arrays require the indexed standard library binding for the
    * concrete array type. A struct's own module can use its pending destructor during generation.
    * Missing type identity or an unavailable destructor yields no target.
    */
  def free(
    tpe:              Type,
    index:            ResolvablesIndex,
    generatingModule: Option[String] = None
  ): Option[Target] =
    TypeMemoryQueries
      .freeFnFor(tpe, index)
      .flatMap(resolve(tpe, _, index, generatingModule))

  /** Looks up array helpers directly in the standard library. For nominal types, prefer the
    * declaring module's indexed binding, then its pending struct helper, then an explicitly named
    * native destructor in the standard library.
    */
  private def resolve(
    tpe:              Type,
    name:             String,
    index:            ResolvablesIndex,
    generatingModule: Option[String]
  ): Option[Target] =
    if TypeQueries.asArray(tpe, index).isDefined then
      val id = DeclarationIds.standardBinding(name)
      index.lookup(id).collect { case _: Bnd => Target(name, id) }
    else
      TypeQueries.declaration(tpe, index).flatMap { declaration =>

        val kind = declaration match
          case _: TypeDef => "typedef"
          case _: TypeStruct => "typestruct"
          case _: TypeAlias => "typealias"

        val suffix = s"::$kind::${declaration.name}"

        declaration.id.filter(_.endsWith(suffix)).flatMap { typeId =>
          val owner = typeId.stripSuffix(suffix)
          val id    = DeclarationIds.declaration(owner, name)
          val pending = declaration match
            case _: TypeStruct => generatingModule.contains(owner)
            case _ => false

          def registered(targetId: String): Option[String] =
            index.lookup(targetId).collect { case _: Bnd => targetId }

          val importedDestructor = NativeTypeQueries
            .resolveNativeType(tpe, index)
            .filter(native => native.freeFn.contains(name))
            .flatMap(_ => registered(DeclarationIds.standardBinding(name)))

          registered(id)
            .orElse(Option.when(pending)(id))
            .orElse(importedDestructor)
            .map(Target(name, _))
        }
      }
