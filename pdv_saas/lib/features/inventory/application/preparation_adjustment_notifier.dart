import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/utils/quantity.dart';
import '../../auth/application/auth_notifier.dart';
import '../../organization/application/organization_membership_notifier.dart';
import 'inventory_providers.dart';
import 'preparation_list_notifier.dart';

/// Cobre `adjustment` (correção em qualquer sentido) e `loss` (perda,
/// magnitude positiva) — diferenciados por [isLoss].
final preparationAdjustmentNotifierProvider =
    NotifierProvider.autoDispose<
      PreparationAdjustmentNotifier,
      AsyncValue<void>
    >(PreparationAdjustmentNotifier.new);

class PreparationAdjustmentNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({
    required String preparationId,
    required Quantity quantity,
    required String reason,
    required bool isLoss,
  }) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.stockAdjust)) {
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
    final repository = ref.read(preparationRepositoryProvider);
    state = await AsyncValue.guard(
      () => isLoss
          ? repository.registerLoss(
              preparationId: preparationId,
              organizationId: membership.organizationId,
              locationId: membership.locationId,
              createdBy: userId,
              quantity: quantity,
              reason: reason,
            )
          : repository.registerAdjustment(
              preparationId: preparationId,
              organizationId: membership.organizationId,
              locationId: membership.locationId,
              createdBy: userId,
              quantity: quantity,
              reason: reason,
            ),
    );
    if (!state.hasError) {
      ref.invalidate(preparationListNotifierProvider);
    }
  }
}
