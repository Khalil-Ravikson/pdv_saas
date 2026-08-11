import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/utils/id_generator.dart';
import '../../cash_register/application/current_cash_register_notifier.dart';
import '../../organization/application/organization_membership_notifier.dart';
import '../domain/entities/sale.dart';
import '../domain/repositories/sales_repository.dart';
import 'cart_notifier.dart';
import 'sales_providers.dart';

/// Finaliza a venda a partir do carrinho em edição, via RPC `complete_sale`.
/// O total exibido no carrinho é só para conferência do operador — o
/// servidor recalcula tudo e é a fonte de verdade (CLAUDE.md seção 7/9).
final completeSaleNotifierProvider =
    NotifierProvider.autoDispose<CompleteSaleNotifier, AsyncValue<Sale?>>(
      CompleteSaleNotifier.new,
    );

class CompleteSaleNotifier extends Notifier<AsyncValue<Sale?>> {
  @override
  AsyncValue<Sale?> build() => const AsyncData(null);

  Future<void> submit() async {
    if (!ref.read(permissionCheckerProvider).can(Permission.salesCreate)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }
    final membership = ref.read(organizationMembershipNotifierProvider).value;
    if (membership == null) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }
    final cart = ref.read(cartNotifierProvider);
    if (cart.isEmpty) {
      state = AsyncError(
        const ValidationException('Adicione ao menos um item ao carrinho.'),
        StackTrace.current,
      );
      return;
    }
    final register = ref.read(currentCashRegisterNotifierProvider).value;

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(salesRepositoryProvider)
          .completeSale(
            clientOperationId: generateUuidV4(),
            locationId: membership.locationId,
            cashRegisterId: register?.id,
            items: [
              for (final line in cart.lines)
                CartLineInput(
                  productId: line.product.id,
                  quantity: line.quantity,
                ),
            ],
            discountAmount: cart.discountAmount,
            payments: [
              for (final payment in cart.payments)
                PaymentInput(method: payment.method, amount: payment.amount),
            ],
          ),
    );
    if (!state.hasError) {
      ref.read(cartNotifierProvider.notifier).clear();
    }
  }
}
