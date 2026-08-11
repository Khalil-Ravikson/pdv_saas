import '../../../../core/utils/money.dart';

/// Um item de uma venda. Nome e preço são snapshot no momento da venda
/// (`productNameSnapshot`, `unitPrice`) — alterações posteriores do cadastro
/// de produto não afetam vendas passadas (CLAUDE.md seção 9).
final class SaleItem {
  const SaleItem({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.productNameSnapshot,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
  });

  final String id;
  final String saleId;
  final String productId;
  final String productNameSnapshot;
  final Money unitPrice;
  final num quantity;
  final Money lineTotal;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleItem &&
          other.id == id &&
          other.saleId == saleId &&
          other.productId == productId &&
          other.productNameSnapshot == productNameSnapshot &&
          other.unitPrice == unitPrice &&
          other.quantity == quantity &&
          other.lineTotal == lineTotal);

  @override
  int get hashCode => Object.hash(
    id,
    saleId,
    productId,
    productNameSnapshot,
    unitPrice,
    quantity,
    lineTotal,
  );
}
