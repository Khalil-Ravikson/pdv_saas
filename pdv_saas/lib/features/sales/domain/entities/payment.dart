import '../../../../core/utils/money.dart';

enum PaymentMethod {
  cash,
  card,
  pix;

  static PaymentMethod fromDb(String value) => switch (value) {
    'cash' => PaymentMethod.cash,
    'card' => PaymentMethod.card,
    'pix' => PaymentMethod.pix,
    _ => throw ArgumentError('PaymentMethod desconhecido: $value'),
  };

  String toDb() => switch (this) {
    PaymentMethod.cash => 'cash',
    PaymentMethod.card => 'card',
    PaymentMethod.pix => 'pix',
  };
}

/// Uma forma de pagamento aplicada a uma venda. Uma venda pode ter múltiplos
/// pagamentos; a soma deve bater com o total (validado no servidor —
/// CLAUDE.md seção 9).
final class Payment {
  const Payment({
    required this.id,
    required this.saleId,
    required this.method,
    required this.amount,
    required this.createdAt,
  });

  final String id;
  final String saleId;
  final PaymentMethod method;
  final Money amount;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Payment &&
          other.id == id &&
          other.saleId == saleId &&
          other.method == method &&
          other.amount == amount &&
          other.createdAt == createdAt);

  @override
  int get hashCode => Object.hash(id, saleId, method, amount, createdAt);
}
