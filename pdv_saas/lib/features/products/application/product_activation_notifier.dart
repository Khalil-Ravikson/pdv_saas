import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import 'product_list_notifier.dart';
import 'products_providers.dart';

final productActivationNotifierProvider =
    NotifierProvider.autoDispose<ProductActivationNotifier, AsyncValue<void>>(
      ProductActivationNotifier.new,
    );

class ProductActivationNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> toggle({required String id, required bool active}) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.productsDelete)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(productRepositoryProvider)
          .setProductActive(id: id, active: active),
    );
    if (!state.hasError) {
      ref.invalidate(productListNotifierProvider);
    }
  }
}
