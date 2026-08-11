import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/utils/money.dart';
import '../../organization/application/organization_membership_notifier.dart';
import 'product_list_notifier.dart';
import 'products_providers.dart';

final createProductFormNotifierProvider =
    NotifierProvider.autoDispose<CreateProductFormNotifier, AsyncValue<void>>(
      CreateProductFormNotifier.new,
    );

class CreateProductFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({
    String? categoryId,
    required String name,
    required Money price,
    required bool stockControlled,
  }) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.productsCreate)) {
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
          .read(productRepositoryProvider)
          .createProduct(
            organizationId: membership.organizationId,
            locationId: membership.locationId,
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
