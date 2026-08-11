import '../../../../core/utils/money.dart';

enum CashRegisterStatus {
  open,
  closed;

  static CashRegisterStatus fromDb(String value) => switch (value) {
    'open' => CashRegisterStatus.open,
    'closed' => CashRegisterStatus.closed,
    _ => throw ArgumentError('CashRegisterStatus desconhecido: $value'),
  };

  String toDb() => switch (this) {
    CashRegisterStatus.open => 'open',
    CashRegisterStatus.closed => 'closed',
  };
}

/// Caixa de uma unidade (CLAUDE.md seção 9: no máximo um `open` por
/// `locationId` por vez). Campos de fechamento são `null` enquanto `open`.
final class CashRegister {
  const CashRegister({
    required this.id,
    required this.organizationId,
    required this.locationId,
    required this.openedBy,
    required this.openingBalance,
    required this.status,
    required this.openedAt,
    this.closedBy,
    this.closedAt,
    this.expectedBalance,
    this.actualBalance,
    this.difference,
  });

  final String id;
  final String organizationId;
  final String locationId;
  final String openedBy;
  final Money openingBalance;
  final CashRegisterStatus status;
  final DateTime openedAt;
  final String? closedBy;
  final DateTime? closedAt;
  final Money? expectedBalance;
  final Money? actualBalance;
  final Money? difference;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashRegister &&
          other.id == id &&
          other.organizationId == organizationId &&
          other.locationId == locationId &&
          other.openedBy == openedBy &&
          other.openingBalance == openingBalance &&
          other.status == status &&
          other.openedAt == openedAt &&
          other.closedBy == closedBy &&
          other.closedAt == closedAt &&
          other.expectedBalance == expectedBalance &&
          other.actualBalance == actualBalance &&
          other.difference == difference);

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    locationId,
    openedBy,
    openingBalance,
    status,
    openedAt,
    closedBy,
    closedAt,
    expectedBalance,
    actualBalance,
    difference,
  );
}
