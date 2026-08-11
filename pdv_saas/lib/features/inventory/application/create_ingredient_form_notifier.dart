import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../organization/application/organization_membership_notifier.dart';
import '../domain/entities/stock_unit.dart';
import 'ingredient_list_notifier.dart';
import 'inventory_providers.dart';

final createIngredientFormNotifierProvider =
    NotifierProvider.autoDispose<
      CreateIngredientFormNotifier,
      AsyncValue<void>
    >(CreateIngredientFormNotifier.new);

class CreateIngredientFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({required String name, required StockUnit unit}) async {
    if (!ref
        .read(permissionCheckerProvider)
        .can(Permission.ingredientsCreate)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }
    final membership = ref.read(organizationMembershipNotifierProvider).value;
    if (membership == null) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(ingredientRepositoryProvider)
          .createIngredient(
            organizationId: membership.organizationId,
            locationId: membership.locationId,
            name: name,
            unit: unit,
          ),
    );
    if (!state.hasError) {
      ref.invalidate(ingredientListNotifierProvider);
    }
  }
}
