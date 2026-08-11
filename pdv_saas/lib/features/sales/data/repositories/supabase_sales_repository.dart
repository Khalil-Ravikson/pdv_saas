import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/payment.dart';
import '../../domain/entities/sale.dart';
import '../../domain/entities/sale_item.dart';
import '../../domain/repositories/sales_repository.dart';

/// Implementação de [SalesRepository] sobre o Supabase. `completeSale`/
/// `cancelSale` chamam as RPCs `SECURITY DEFINER` `complete_sale`/
/// `cancel_sale` — nenhum total/baixa de estoque/movimento de caixa é
/// calculado aqui, apenas os dados são enviados e o resultado do servidor é
/// lido de volta (CLAUDE.md seção 7).
final class SupabaseSalesRepository implements SalesRepository {
  const SupabaseSalesRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Sale> completeSale({
    required String clientOperationId,
    required String locationId,
    String? cashRegisterId,
    required List<CartLineInput> items,
    required Money discountAmount,
    required List<PaymentInput> payments,
  }) => _run(() async {
    final response = await _client.rpc<List<Map<String, dynamic>>>(
      'complete_sale',
      params: {
        'p_client_operation_id': clientOperationId,
        'p_location_id': locationId,
        'p_cash_register_id': cashRegisterId,
        'p_items': items
            .map(
              (item) => {
                'product_id': item.productId,
                'quantity': item.quantity,
              },
            )
            .toList(),
        'p_discount_amount': discountAmount.toPostgresNumeric(),
        'p_payments': payments
            .map(
              (payment) => {
                'method': payment.method.toDb(),
                'amount': payment.amount.toPostgresNumeric(),
              },
            )
            .toList(),
      },
    );
    return _toSale(response.first);
  });

  @override
  Future<void> cancelSale({required String saleId, required String reason}) =>
      _run(() async {
        await _client.rpc<dynamic>(
          'cancel_sale',
          params: {'p_sale_id': saleId, 'p_reason': reason},
        );
      });

  @override
  Future<List<Sale>> fetchSaleHistory({required String organizationId}) =>
      _run(() async {
        final rows = await _client
            .from('sales')
            .select()
            .eq('organization_id', organizationId)
            .order('created_at', ascending: false);
        return rows.map(_toSale).toList();
      });

  @override
  Future<Sale> fetchSaleById(String saleId) => _run(() async {
    final row = await _client.from('sales').select().eq('id', saleId).single();
    return _toSale(row);
  });

  @override
  Future<List<SaleItem>> fetchSaleItems(String saleId) => _run(() async {
    final rows = await _client
        .from('sale_items')
        .select()
        .eq('sale_id', saleId)
        .order('id');
    return rows.map(_toSaleItem).toList();
  });

  @override
  Future<List<Payment>> fetchPayments(String saleId) => _run(() async {
    final rows = await _client
        .from('payments')
        .select()
        .eq('sale_id', saleId)
        .order('created_at');
    return rows.map(_toPayment).toList();
  });

  Sale _toSale(Map<String, dynamic> row) {
    return Sale(
      id: row['id'] as String,
      organizationId: row['organization_id'] as String,
      locationId: row['location_id'] as String,
      status: SaleStatus.fromDb(row['status'] as String),
      subtotal: Money.fromDecimal(row['subtotal'] as num),
      discountAmount: Money.fromDecimal(row['discount_amount'] as num),
      total: Money.fromDecimal(row['total'] as num),
      cashRegisterId: row['cash_register_id'] as String?,
      clientOperationId: row['client_operation_id'] as String,
      createdBy: row['created_by'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
      cancelledBy: row['cancelled_by'] as String?,
      cancelledAt: row['cancelled_at'] == null
          ? null
          : DateTime.parse(row['cancelled_at'] as String),
      cancelReason: row['cancel_reason'] as String?,
    );
  }

  SaleItem _toSaleItem(Map<String, dynamic> row) {
    return SaleItem(
      id: row['id'] as String,
      saleId: row['sale_id'] as String,
      productId: row['product_id'] as String,
      productNameSnapshot: row['product_name_snapshot'] as String,
      unitPrice: Money.fromDecimal(row['unit_price'] as num),
      quantity: row['quantity'] as num,
      lineTotal: Money.fromDecimal(row['line_total'] as num),
    );
  }

  Payment _toPayment(Map<String, dynamic> row) {
    return Payment(
      id: row['id'] as String,
      saleId: row['sale_id'] as String,
      method: PaymentMethod.fromDb(row['method'] as String),
      amount: Money.fromDecimal(row['amount'] as num),
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } on SocketException catch (e) {
      throw NetworkException(
        'Falha de conexão. Verifique sua internet e tente novamente.',
        e,
      );
    } catch (e) {
      throw UnknownException('Ocorreu um erro inesperado.', e);
    }
  }

  /// Os códigos `PDV##` definitivos das RPCs `complete_sale`/`cancel_sale`
  /// são definidos pela migration correspondente (fora do escopo desta
  /// tarefa). Como esse contrato ainda não existe, o mapeamento por
  /// mensagem abaixo cobre os cenários de negócio já especificados
  /// (CLAUDE.md seção 7/9) e o `default` cai para um erro genérico com a
  /// mensagem crua do servidor — ajustar os `case`s de código quando as
  /// migrations definirem os códigos finais.
  // TODO(ambiguity): mapear por `e.code` (PDV##) assim que as migrations da
  // tarefa concorrente definirem os códigos definitivos das RPCs
  // `complete_sale`/`cancel_sale`; por ora o matching é feito pelo texto da
  // mensagem retornada pelo servidor, que é mais frágil.
  AppException _mapPostgrestException(PostgrestException e) {
    final message = e.message;
    if (message.contains('desconto') &&
        (message.contains('permit') ||
            message.contains('autoriz') ||
            message.contains('limite'))) {
      return InsufficientDiscountAuthorizationException(message, e);
    }
    if (message.contains('pagamento') &&
        (message.contains('não bate') ||
            message.contains('soma') ||
            message.contains('diverge'))) {
      return PaymentMismatchException(message, e);
    }
    if (message.contains('caixa') &&
        (message.contains('aberto') || message.contains('obrigatório'))) {
      return CashRegisterRequiredException(message, e);
    }
    if (message.contains('cancel') && message.contains('permit')) {
      return SaleCancellationUnauthorizedException(message, e);
    }
    if (message.contains('já está cancel') ||
        (message.contains('cancel') && message.contains('não pode'))) {
      return SaleNotCancellableException(message, e);
    }

    switch (e.code) {
      case 'PGRST116':
      case '42501':
        return const PermissionException();
      case '23505':
        return ValidationException('Esta venda já foi registrada.', cause: e);
      case '23514':
        return ValidationException('Dados da venda inválidos.', cause: e);
      default:
        if ((e.code ?? '').startsWith('PDV')) {
          return SalesValidationException(e.message, cause: e);
        }
        return ServerException(e.message, e);
    }
  }
}
