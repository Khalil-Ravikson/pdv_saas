import '../../../../core/utils/quantity.dart';

/// Um item da receita de uma preparação: quanto de um ingrediente é
/// consumido para produzir 1 unidade-base dessa preparação.
final class PreparationIngredient {
  const PreparationIngredient({
    required this.id,
    required this.preparationId,
    required this.ingredientId,
    required this.quantityPerUnit,
  });

  final String id;
  final String preparationId;
  final String ingredientId;
  final Quantity quantityPerUnit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PreparationIngredient &&
          other.id == id &&
          other.preparationId == preparationId &&
          other.ingredientId == ingredientId &&
          other.quantityPerUnit == quantityPerUnit);

  @override
  int get hashCode =>
      Object.hash(id, preparationId, ingredientId, quantityPerUnit);
}
