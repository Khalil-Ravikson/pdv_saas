import '../../../../core/utils/quantity.dart';

enum IngredientMovementType {
  purchase,
  consumption,
  adjustment,
  loss,
  initialBalance;

  static IngredientMovementType fromDb(String value) => switch (value) {
    'purchase' => IngredientMovementType.purchase,
    'consumption' => IngredientMovementType.consumption,
    'adjustment' => IngredientMovementType.adjustment,
    'loss' => IngredientMovementType.loss,
    'initial_balance' => IngredientMovementType.initialBalance,
    _ => throw ArgumentError('IngredientMovementType desconhecido: $value'),
  };

  String toDb() => switch (this) {
    IngredientMovementType.purchase => 'purchase',
    IngredientMovementType.consumption => 'consumption',
    IngredientMovementType.adjustment => 'adjustment',
    IngredientMovementType.loss => 'loss',
    IngredientMovementType.initialBalance => 'initial_balance',
  };
}

/// Movimentação de estoque de um ingrediente. `quantity` é assinada
/// (positiva entra, negativa sai) — mesmo padrão de `cash_movements`
/// (Fase 5).
final class IngredientMovement {
  const IngredientMovement({
    required this.id,
    required this.organizationId,
    required this.locationId,
    required this.ingredientId,
    required this.type,
    required this.quantity,
    this.reason,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String locationId;
  final String ingredientId;
  final IngredientMovementType type;
  final Quantity quantity;
  final String? reason;
  final String createdBy;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IngredientMovement &&
          other.id == id &&
          other.organizationId == organizationId &&
          other.locationId == locationId &&
          other.ingredientId == ingredientId &&
          other.type == type &&
          other.quantity == quantity &&
          other.reason == reason &&
          other.createdBy == createdBy &&
          other.createdAt == createdAt);

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    locationId,
    ingredientId,
    type,
    quantity,
    reason,
    createdBy,
    createdAt,
  );
}
