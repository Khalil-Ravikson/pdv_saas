import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../domain/entities/stock_unit.dart';
import 'ingredient_list_notifier.dart';
import 'inventory_providers.dart';

final editIngredientFormNotifierProvider =
    NotifierProvider.autoDispose<EditIngredientFormNotifier, AsyncValue<void>>(
      EditIngredientFormNotifier.new,
    );

class EditIngredientFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({
    required String id,
    required String name,
    required StockUnit unit,
  }) async {
    if (!ref
        .read(permissionCheckerProvider)
        .can(Permission.ingredientsUpdate)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(ingredientRepositoryProvider)
          .updateIngredient(id: id, name: name, unit: unit),
    );
    if (!state.hasError) {
      ref.invalidate(ingredientListNotifierProvider);
    }
  }
}
