import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/sales/domain/entities/payment.dart';
import 'package:pdv_saas/features/sales/domain/entities/sale.dart';
import 'package:pdv_saas/features/sales/domain/entities/sale_item.dart';
import 'package:pdv_saas/features/sales/domain/repositories/sales_repository.dart';

/// Fake de [SalesRepository] para testes — sem rede.
class FakeSalesRepository implements SalesRepository {
  Sale? saleToReturn;
  List<Sale> historyToReturn = const [];
  List<SaleItem> itemsToReturn = const [];
  List<Payment> paymentsToReturn = const [];
  AppException? completeException;
  AppException? cancelException;
  bool completeCalled = false;
  bool cancelCalled = false;
  String? lastCancelledSaleId;
  String? lastCancelReason;
  String? lastClientOperationId;

  @override
  Future<Sale> completeSale({
    required String clientOperationId,
    required String locationId,
    String? cashRegisterId,
    required List<CartLineInput> items,
    required Money discountAmount,
    required List<PaymentInput> payments,
  }) async {
    completeCalled = true;
    lastClientOperationId = clientOperationId;
    final exception = completeException;
    if (exception != null) throw exception;
    final subtotal =
        payments.fold(Money.zero, (sum, p) => sum + p.amount) + discountAmount;
    final sale = Sale(
      id: 'sale-1',
      organizationId: 'org-1',
      locationId: locationId,
      status: SaleStatus.completed,
      subtotal: subtotal,
      discountAmount: discountAmount,
      total: subtotal - discountAmount,
      cashRegisterId: cashRegisterId,
      clientOperationId: clientOperationId,
      createdBy: 'u1',
      createdAt: DateTime(2026),
    );
    saleToReturn = sale;
    return sale;
  }

  @override
  Future<void> cancelSale({
    required String saleId,
    required String reason,
  }) async {
    cancelCalled = true;
    lastCancelledSaleId = saleId;
    lastCancelReason = reason;
    final exception = cancelException;
    if (exception != null) throw exception;
  }

  @override
  Future<List<Sale>> fetchSaleHistory({required String organizationId}) async =>
      historyToReturn;

  @override
  Future<Sale> fetchSaleById(String saleId) async =>
      saleToReturn ?? historyToReturn.firstWhere((s) => s.id == saleId);

  @override
  Future<List<SaleItem>> fetchSaleItems(String saleId) async => itemsToReturn;

  @override
  Future<List<Payment>> fetchPayments(String saleId) async => paymentsToReturn;
}
