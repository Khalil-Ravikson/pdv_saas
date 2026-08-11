import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import 'ingredient_list_notifier.dart';
import 'inventory_providers.dart';

final ingredientActivationNotifierProvider =
    NotifierProvider.autoDispose<
      IngredientActivationNotifier,
      AsyncValue<void>
    >(IngredientActivationNotifier.new);

class IngredientActivationNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> toggle({required String id, required bool active}) async {
    if (!ref
        .read(permissionCheckerProvider)
        .can(Permission.ingredientsDelete)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(ingredientRepositoryProvider)
          .setIngredientActive(id: id, active: active),
    );
    if (!state.hasError) {
      ref.invalidate(ingredientListNotifierProvider);
    }
  }
}
