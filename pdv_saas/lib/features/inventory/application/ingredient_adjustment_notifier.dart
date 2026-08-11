import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/utils/quantity.dart';
import '../../auth/application/auth_notifier.dart';
import '../../organization/application/organization_membership_notifier.dart';
import 'ingredient_list_notifier.dart';
import 'inventory_providers.dart';

/// Cobre `adjustment` (correção em qualquer sentido) e `loss` (perda,
/// magnitude positiva) — mesmo formulário, mesmo motivo obrigatório,
/// diferenciados por [isLoss].
final ingredientAdjustmentNotifierProvider =
    NotifierProvider.autoDispose<
      IngredientAdjustmentNotifier,
      AsyncValue<void>
    >(IngredientAdjustmentNotifier.new);

class IngredientAdjustmentNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({
    required String ingredientId,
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
    final repository = ref.read(ingredientRepositoryProvider);
    state = await AsyncValue.guard(
      () => isLoss
          ? repository.registerLoss(
              ingredientId: ingredientId,
              organizationId: membership.organizationId,
              locationId: membership.locationId,
              createdBy: userId,
              quantity: quantity,
              reason: reason,
            )
          : repository.registerAdjustment(
              ingredientId: ingredientId,
              organizationId: membership.organizationId,
              locationId: membership.locationId,
              createdBy: userId,
              quantity: quantity,
              reason: reason,
            ),
    );
    if (!state.hasError) {
      ref.invalidate(ingredientListNotifierProvider);
    }
  }
}
