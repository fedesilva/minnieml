package mml.mmlclib.codegen

import mml.mmlclib.ast.*
import mml.mmlclib.ast.queries.{DeclarationQueries, TypeQueries}

/** Identifies the source `main` function and its optional borrowed `Array String` parameter. */
object EntryPoint:

  /** Finds an ordinary source `main` function. Generic templates, their specializations, and
    * protocol instance implementations cannot supply the program entry point.
    */
  def find(module: Module): Option[(Bnd, Lambda)] =
    val instanceMemberIds = DeclarationQueries.loweredMemberIds(module)
    module.members.collectFirst {
      case binding: Bnd
          if !DeclarationQueries.isGenericFunction(binding) &&
            !binding.id.exists(instanceMemberIds.contains) &&
            binding.meta.exists(meta =>
              meta.origin == BindingOrigin.Function && meta.originalName == "main"
            ) =>
        binding.value.terms.headOption.collect {
          case lambda: Lambda if !lambda.meta.exists(_.templateId.nonEmpty) => (binding, lambda)
        }
    }.flatten

  /** The array type of the lambda's only parameter when it is a borrowed Array String, which can
    * receive the command-line arguments. None for any other parameter list, including an empty one.
    */
  def arguments(lambda: Lambda, module: Module): Option[TypeArray] =
    lambda.params match
      case param :: Nil if !param.consuming =>
        val index = module.resolvables
        for
          tpe <- param.typeSpec.orElse(param.typeAsc)
          array <- TypeQueries.asArray(tpe, index)
          element <- TypeQueries.canonical(array.element, index)
          if element match
            case ref: TypeRef =>
              ref.resolvedId.contains(DeclarationIds.standardTypeDefinition("String"))
            case _ => false
        yield array
      case _ => None
