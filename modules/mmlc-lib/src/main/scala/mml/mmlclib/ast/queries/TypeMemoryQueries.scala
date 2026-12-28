package mml.mmlclib.ast.queries

import cats.syntax.option.*
import mml.mmlclib.ast.*

/** Destruction requirements, function containment, and names of type destructors. */
object TypeMemoryQueries:

  /** True for functions, arrays, allocating native types and structs containing any of them. */
  def requiresDestruction(tpe: Type, index: ResolvablesIndex): Boolean =
    requiresDestruction(tpe, index, Set.empty)

  private def requiresDestruction(tpe: Type, index: ResolvablesIndex, seen: Set[String]): Boolean =
    TypeQueries.canonical(tpe, index).exists {
      case _: TypeFn => true
      case other => isHeapType(other, index, seen)
    }

  private def heapNativeType(definition: TypeDef): Option[NativeType] =
    definition.typeSpec.collect {
      case native: NativeType if native.memEffect.contains(MemEffect.Alloc) => native
    }

  /** True for arrays, allocating native types and structs with fields requiring destruction. */
  def isHeapType(tpe: Type, index: ResolvablesIndex): Boolean =
    isHeapType(tpe, index, Set.empty)

  private def isHeapType(tpe: Type, index: ResolvablesIndex, seen: Set[String]): Boolean =
    TypeQueries.asArray(tpe, index).isDefined ||
      TypeQueries.declaration(tpe, index).exists {
        case definition: TypeDef => heapNativeType(definition).isDefined

        case struct: TypeStruct if !struct.id.exists(seen.contains) =>
          struct.fields
            .exists(field => requiresDestruction(field.typeSpec, index, seen ++ struct.id))

        case _ => false
      }

  /** True when a struct has fields requiring destruction, including through nested structs. */
  def hasHeapFields(struct: TypeStruct, index: ResolvablesIndex): Boolean =
    isHeapType(struct, index)

  /** True when the resolved declaration is a struct with fields requiring destruction. */
  def isStructWithHeapFields(tpe: Type, index: ResolvablesIndex): Boolean =
    TypeQueries.declaration(tpe, index).exists {
      case struct: TypeStruct => hasHeapFields(struct, index)
      case _ => false
    }

  /** True for Unit, native primitives and native pointers that need no destruction. These copy
    * without calling Clone. Native structs are excluded. Copying a non-owning pointer preserves the
    * address and any borrow of the pointed-to value.
    */
  def copiesByValue(tpe: Type, index: ResolvablesIndex): Boolean =
    !requiresDestruction(tpe, index) && (
      TypeQueries.canonical(tpe, index).exists(_.isInstanceOf[TypeUnit]) ||
        NativeTypeQueries.resolveNativeType(tpe, index).exists {
          case _: NativePrimitive | _: NativePointer => true
          case _ => false
        }
    )

  /** Destructor name for an array, allocating native type or heap struct. Arrays use the canonical
    * type key so aliases share one destructor. Native types can specify a custom name.
    */
  def freeFnFor(tpe: Type, index: ResolvablesIndex): Option[String] =
    TypeQueries
      .asArray(tpe, index)
      .flatMap(ConcreteTypeKey.from(_, index).toOption)
      .map(key => s"__free_Array_${key.symbol}")
      .orElse(TypeQueries.declaration(tpe, index).flatMap {
        case definition: TypeDef =>
          heapNativeType(definition).map(_.freeFn.getOrElse(s"__free_${definition.name}"))

        case struct: TypeStruct if hasHeapFields(struct, index) => s"__free_${struct.name}".some

        case _ => none
      })

  /** True for a function or an array or struct containing one. A recursive alias in a partially
    * checked module can lead back to the same array through its element type.
    */
  def containsFunction(tpe: Type, index: ResolvablesIndex): Boolean =

    def loop(current: Type, structs: Set[String], arrays: Set[TypeArray]): Boolean =
      TypeQueries.canonical(current, index).exists {
        case _:     TypeFn => true
        case array: TypeArray =>
          !arrays.contains(array) && loop(array.element, structs, arrays + array)

        case other =>
          TypeQueries.declaration(other, index).exists {
            case struct: TypeStruct if !struct.id.exists(structs.contains) =>
              struct.fields.exists(field => loop(field.typeSpec, structs ++ struct.id, arrays))

            case _ => false
          }
      }

    loop(tpe, Set.empty, Set.empty)
