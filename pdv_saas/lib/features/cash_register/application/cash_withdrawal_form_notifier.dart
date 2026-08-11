import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/utils/money.dart';
import '../../auth/application/auth_notifier.dart';
import 'cash_movement_list_notifier.dart';
import 'cash_register_providers.dart';
import 'current_cash_register_notifier.dart';

final cashWithdrawalFormNotifierProvider =
    NotifierProvider.autoDispose<CashWithdrawalFormNotifier, AsyncValue<void>>(
      CashWithdrawalFormNotifier.new,
    );

class CashWithdrawalFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({required Money amount, required String reason}) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.cashWithdraw)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }
    final register = ref.read(currentCashRegisterNotifierProvider).value;
    final userId = ref.read(authNotifierProvider).value?.userId;
    if (register == null || userId == null) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(cashRegisterRepositoryProvider)
          .addWithdrawal(
            cashRegisterId: register.id,
            organizationId: register.organizationId,
            locationId: register.locationId,
            createdBy: userId,
            amount: amount,
            reason: reason,
          ),
    );
    if (!state.hasError) {
      ref.invalidate(cashMovementListNotifierProvider);
    }
  }
}
