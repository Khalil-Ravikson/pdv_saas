import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/utils/money.dart';
import 'product_list_notifier.dart';
import 'products_providers.dart';

final editProductFormNotifierProvider =
    NotifierProvider.autoDispose<EditProductFormNotifier, AsyncValue<void>>(
      EditProductFormNotifier.new,
    );

class EditProductFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({
    required String id,
    String? categoryId,
    required String name,
    required Money price,
    required bool stockControlled,
  }) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.productsUpdate)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(productRepositoryProvider)
          .updateProduct(
            id: id,
            categoryId: categoryId,
            name: name,
            price: price,
            stockControlled: stockControlled,
          ),
    );
    if (!state.hasError) {
      ref.invalidate(productListNotifierProvider);
    }
  }
}
