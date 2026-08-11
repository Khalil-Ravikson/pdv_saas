import '../../../../core/utils/quantity.dart';

enum PreparationMovementType {
  production,
  sale,
  adjustment,
  loss,
  initialBalance;

  static PreparationMovementType fromDb(String value) => switch (value) {
    'production' => PreparationMovementType.production,
    'sale' => PreparationMovementType.sale,
    'adjustment' => PreparationMovementType.adjustment,
    'loss' => PreparationMovementType.loss,
    'initial_balance' => PreparationMovementType.initialBalance,
    _ => throw ArgumentError('PreparationMovementType desconhecido: $value'),
  };

  String toDb() => switch (this) {
    PreparationMovementType.production => 'production',
    PreparationMovementType.sale => 'sale',
    PreparationMovementType.adjustment => 'adjustment',
    PreparationMovementType.loss => 'loss',
    PreparationMovementType.initialBalance => 'initial_balance',
  };
}

/// Movimentação de estoque de uma preparação. `quantity` é assinada
/// (positiva entra, negativa sai) — mesmo padrão de `cash_movements`
/// (Fase 5). `sale` ainda não tem caminho de escrita (feature de Vendas
/// não existe) — só leitura, quando existir.
final class PreparationMovement {
  const PreparationMovement({
    required this.id,
    required this.organizationId,
    required this.locationId,
    required this.preparationId,
    required this.type,
    required this.quantity,
    this.reason,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String locationId;
  final String preparationId;
  final PreparationMovementType type;
  final Quantity quantity;
  final String? reason;
  final String createdBy;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PreparationMovement &&
          other.id == id &&
          other.organizationId == organizationId &&
          other.locationId == locationId &&
          other.preparationId == preparationId &&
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
    preparationId,
    type,
    quantity,
    reason,
    createdBy,
    createdAt,
  );
}
