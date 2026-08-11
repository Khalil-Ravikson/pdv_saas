import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/payment.dart';
import '../domain/entities/sale_item.dart';
import 'sales_providers.dart';

/// Itens e pagamentos de uma venda específica, para a tela de detalhe.
/// `family` por `saleId` — cada venda tem sua própria busca independente.
final saleItemsProvider = FutureProvider.autoDispose
    .family<List<SaleItem>, String>(
      (ref, saleId) =>
          ref.watch(salesRepositoryProvider).fetchSaleItems(saleId),
    );

final salePaymentsProvider = FutureProvider.autoDispose
    .family<List<Payment>, String>(
      (ref, saleId) => ref.watch(salesRepositoryProvider).fetchPayments(saleId),
    );
