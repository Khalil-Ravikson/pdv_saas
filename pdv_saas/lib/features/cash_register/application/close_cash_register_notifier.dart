import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/utils/money.dart';
import '../../auth/application/auth_notifier.dart';
import '../../organization/application/organization_membership_notifier.dart';
import '../domain/entities/cash_register.dart';
import 'cash_movement_list_notifier.dart';
import 'cash_register_authorization.dart';
import 'cash_register_providers.dart';
import 'current_cash_register_notifier.dart';

/// Único notifier de mutação da feature que não é `AsyncValue<void>` — a
/// tela de fechamento precisa exibir `expectedBalance`/`actualBalance`/
/// `difference` calculados pelo servidor após o sucesso.
final closeCashRegisterNotifierProvider =
    NotifierProvider.autoDispose<
      CloseCashRegisterNotifier,
      AsyncValue<CashRegister?>
    >(CloseCashRegisterNotifier.new);

class CloseCashRegisterNotifier extends Notifier<AsyncValue<CashRegister?>> {
  @override
  AsyncValue<CashRegister?> build() => const AsyncData(null);

  Future<void> submit({required Money actualBalance}) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.cashClose)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }
    final register = ref.read(currentCashRegisterNotifierProvider).value;
    final membership = ref.read(organizationMembershipNotifierProvider).value;
    final userId = ref.read(authNotifierProvider).value?.userId;
    if (register == null || membership == null || userId == null) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }
    if (!canCloseCashRegister(
      register: register,
      role: membership.role,
      userId: userId,
    )) {
      state = AsyncError(
        const PermissionException(
          'Você não tem permissão para fechar este caixa.',
        ),
        StackTrace.current,
      );
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(cashRegisterRepositoryProvider)
          .closeRegister(
            cashRegisterId: register.id,
            actualBalance: actualBalance,
          ),
    );
    if (!state.hasError) {
      ref.invalidate(currentCashRegisterNotifierProvider);
      ref.invalidate(cashMovementListNotifierProvider);
    }
  }
}
