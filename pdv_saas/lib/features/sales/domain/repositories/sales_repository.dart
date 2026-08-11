import '../../../../core/utils/money.dart';
import '../entities/payment.dart';
import '../entities/sale.dart';
import '../entities/sale_item.dart';

/// Uma linha de carrinho enviada para `complete_sale`. Preço/nome não são
/// enviados — o servidor recalcula a partir de `products` (CLAUDE.md seção
/// 7: o client nunca é a fonte de verdade do total).
final class CartLineInput {
  const CartLineInput({required this.productId, required this.quantity});

  final String productId;
  final num quantity;
}

final class PaymentInput {
  const PaymentInput({required this.method, required this.amount});

  final PaymentMethod method;
  final Money amount;
}

/// Contrato de vendas. `completeSale`/`cancelSale` sempre passam por
/// RPCs `SECURITY DEFINER` — total, validação de desconto, baixa de estoque
/// e movimentação de caixa são autoritativos no servidor (CLAUDE.md seção 7).
abstract interface class SalesRepository {
  Future<Sale> completeSale({
    required String clientOperationId,
    required String locationId,
    String? cashRegisterId,
    required List<CartLineInput> items,
    required Money discountAmount,
    required List<PaymentInput> payments,
  });

  Future<void> cancelSale({required String saleId, required String reason});

  /// Histórico de vendas da organização, mais recentes primeiro.
  Future<List<Sale>> fetchSaleHistory({required String organizationId});

  Future<Sale> fetchSaleById(String saleId);

  Future<List<SaleItem>> fetchSaleItems(String saleId);

  Future<List<Payment>> fetchPayments(String saleId);
}
