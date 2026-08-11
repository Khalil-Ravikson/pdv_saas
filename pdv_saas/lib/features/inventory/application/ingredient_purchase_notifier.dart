import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/utils/quantity.dart';
import '../../auth/application/auth_notifier.dart';
import '../../organization/application/organization_membership_notifier.dart';
import 'ingredient_list_notifier.dart';
import 'inventory_providers.dart';

final ingredientPurchaseNotifierProvider =
    NotifierProvider.autoDispose<IngredientPurchaseNotifier, AsyncValue<void>>(
      IngredientPurchaseNotifier.new,
    );

class IngredientPurchaseNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({
    required String ingredientId,
    required Quantity quantity,
  }) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.stockPurchase)) {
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
          .read(ingredientRepositoryProvider)
          .registerPurchase(
            ingredientId: ingredientId,
            organizationId: membership.organizationId,
            locationId: membership.locationId,
            createdBy: userId,
            quantity: quantity,
          ),
    );
    if (!state.hasError) {
      ref.invalidate(ingredientListNotifierProvider);
    }
  }
}
