import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/utils/money.dart';
import '../../auth/application/auth_notifier.dart';
import '../../organization/application/organization_membership_notifier.dart';
import 'cash_register_providers.dart';
import 'current_cash_register_notifier.dart';

final openCashRegisterFormNotifierProvider =
    NotifierProvider.autoDispose<
      OpenCashRegisterFormNotifier,
      AsyncValue<void>
    >(OpenCashRegisterFormNotifier.new);

class OpenCashRegisterFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({required Money openingBalance}) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.cashOpen)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }
    final membership = ref.read(organizationMembershipNotifierProvider).value;
    final userId = ref.read(authNotifierProvider).value?.userId;
    if (membership == null || userId == null) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(cashRegisterRepositoryProvider)
          .openRegister(
            organizationId: membership.organizationId,
            locationId: membership.locationId,
            openedBy: userId,
            openingBalance: openingBalance,
          ),
    );
    if (!state.hasError) {
      ref.invalidate(currentCashRegisterNotifierProvider);
    }
  }
}
