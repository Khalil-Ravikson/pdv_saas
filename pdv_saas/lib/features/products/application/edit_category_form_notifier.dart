import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import 'category_list_notifier.dart';
import 'products_providers.dart';

final editCategoryFormNotifierProvider =
    NotifierProvider.autoDispose<EditCategoryFormNotifier, AsyncValue<void>>(
      EditCategoryFormNotifier.new,
    );

class EditCategoryFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({required String id, required String name}) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.categoriesUpdate)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(categoryRepositoryProvider)
          .updateCategory(id: id, name: name),
    );
    if (!state.hasError) {
      ref.invalidate(categoryListNotifierProvider);
    }
  }
}
