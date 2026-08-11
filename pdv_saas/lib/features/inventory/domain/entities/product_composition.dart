import '../../../../core/utils/quantity.dart';

/// Um item da composição de um produto vendável: quanto de um ingrediente
/// OU de uma preparação (nunca os dois) é usado para montar 1 unidade do
/// produto. Exatamente um de [ingredientId]/[preparationId] é não nulo.
final class ProductComposition {
  const ProductComposition({
    required this.id,
    required this.productId,
    this.ingredientId,
    this.preparationId,
    required this.quantityPerUnit,
  }) : assert(
         (ingredientId == null) != (preparationId == null),
         'exatamente um de ingredientId/preparationId deve ser informado',
       );

  final String id;
  final String productId;
  final String? ingredientId;
  final String? preparationId;
  final Quantity quantityPerUnit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductComposition &&
          other.id == id &&
          other.productId == productId &&
          other.ingredientId == ingredientId &&
          other.preparationId == preparationId &&
          other.quantityPerUnit == quantityPerUnit);

  @override
  int get hashCode =>
      Object.hash(id, productId, ingredientId, preparationId, quantityPerUnit);
}
