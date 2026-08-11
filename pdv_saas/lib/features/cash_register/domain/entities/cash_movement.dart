import '../../../../core/utils/money.dart';

enum CashMovementType {
  withdrawal,
  supply,
  sale,
  saleReversal,
  adjustment;

  static CashMovementType fromDb(String value) => switch (value) {
    'withdrawal' => CashMovementType.withdrawal,
    'supply' => CashMovementType.supply,
    'sale' => CashMovementType.sale,
    'sale_reversal' => CashMovementType.saleReversal,
    'adjustment' => CashMovementType.adjustment,
    _ => throw ArgumentError('CashMovementType desconhecido: $value'),
  };

  String toDb() => switch (this) {
    CashMovementType.withdrawal => 'withdrawal',
    CashMovementType.supply => 'supply',
    CashMovementType.sale => 'sale',
    CashMovementType.saleReversal => 'sale_reversal',
    CashMovementType.adjustment => 'adjustment',
  };
}

/// Movimentação de um caixa. `amount` é assinado (negativo em sangria e
/// estorno de venda, positivo em suprimento/venda) para que o saldo esperado
/// seja uma soma só (CLAUDE.md seção 9). Gravados apenas pelas RPCs
/// `complete_sale`/`cancel_sale` (Fase 7) e `withdraw`/`supply` (Fase 5).
final class CashMovement {
  const CashMovement({
    required this.id,
    required this.organizationId,
    required this.locationId,
    required this.cashRegisterId,
    required this.type,
    required this.amount,
    this.reason,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String locationId;
  final String cashRegisterId;
  final CashMovementType type;
  final Money amount;
  final String? reason;
  final String createdBy;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashMovement &&
          other.id == id &&
          other.organizationId == organizationId &&
          other.locationId == locationId &&
          other.cashRegisterId == cashRegisterId &&
          other.type == type &&
          other.amount == amount &&
          other.reason == reason &&
          other.createdBy == createdBy &&
          other.createdAt == createdAt);

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    locationId,
    cashRegisterId,
    type,
    amount,
    reason,
    createdBy,
    createdAt,
  );
}
