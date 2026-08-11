import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import 'category_list_notifier.dart';
import 'products_providers.dart';

final categoryActivationNotifierProvider =
    NotifierProvider.autoDispose<CategoryActivationNotifier, AsyncValue<void>>(
      CategoryActivationNotifier.new,
    );

class CategoryActivationNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> toggle({required String id, required bool active}) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.categoriesDelete)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(categoryRepositoryProvider)
          .setCategoryActive(id: id, active: active),
    );
    if (!state.hasError) {
      ref.invalidate(categoryListNotifierProvider);
    }
  }
}
