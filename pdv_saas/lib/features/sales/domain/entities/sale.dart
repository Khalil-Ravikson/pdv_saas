import '../../../../core/utils/money.dart';

enum SaleStatus {
  draft,
  completed,
  cancelled,
  pendingSync;

  static SaleStatus fromDb(String value) => switch (value) {
    'draft' => SaleStatus.draft,
    'completed' => SaleStatus.completed,
    'cancelled' => SaleStatus.cancelled,
    'pending_sync' => SaleStatus.pendingSync,
    _ => throw ArgumentError('SaleStatus desconhecido: $value'),
  };

  String toDb() => switch (this) {
    SaleStatus.draft => 'draft',
    SaleStatus.completed => 'completed',
    SaleStatus.cancelled => 'cancelled',
    SaleStatus.pendingSync => 'pending_sync',
  };
}

/// Uma venda. `subtotal`/`discountAmount`/`total` são sempre os valores
/// calculados e retornados pelo servidor (RPC `complete_sale`) — o client
/// nunca é a fonte de verdade do total final (CLAUDE.md seção 7/9).
final class Sale {
  const Sale({
    required this.id,
    required this.organizationId,
    required this.locationId,
    required this.status,
    required this.subtotal,
    required this.discountAmount,
    required this.total,
    this.cashRegisterId,
    required this.clientOperationId,
    required this.createdBy,
    required this.createdAt,
    this.cancelledBy,
    this.cancelledAt,
    this.cancelReason,
  });

  final String id;
  final String organizationId;
  final String locationId;
  final SaleStatus status;
  final Money subtotal;
  final Money discountAmount;
  final Money total;
  final String? cashRegisterId;
  final String clientOperationId;
  final String createdBy;
  final DateTime createdAt;
  final String? cancelledBy;
  final DateTime? cancelledAt;
  final String? cancelReason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sale &&
          other.id == id &&
          other.organizationId == organizationId &&
          other.locationId == locationId &&
          other.status == status &&
          other.subtotal == subtotal &&
          other.discountAmount == discountAmount &&
          other.total == total &&
          other.cashRegisterId == cashRegisterId &&
          other.clientOperationId == clientOperationId &&
          other.createdBy == createdBy &&
          other.createdAt == createdAt &&
          other.cancelledBy == cancelledBy &&
          other.cancelledAt == cancelledAt &&
          other.cancelReason == cancelReason);

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    locationId,
    status,
    subtotal,
    discountAmount,
    total,
    cashRegisterId,
    clientOperationId,
    createdBy,
    createdAt,
    Object.hash(cancelledBy, cancelledAt, cancelReason),
  );
}
