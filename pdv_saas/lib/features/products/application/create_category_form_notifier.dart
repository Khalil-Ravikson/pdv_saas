import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../organization/application/organization_membership_notifier.dart';
import 'category_list_notifier.dart';
import 'products_providers.dart';

final createCategoryFormNotifierProvider =
    NotifierProvider.autoDispose<CreateCategoryFormNotifier, AsyncValue<void>>(
      CreateCategoryFormNotifier.new,
    );

class CreateCategoryFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({required String name}) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.categoriesCreate)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }
    final organizationId = ref
        .read(organizationMembershipNotifierProvider)
        .value
        ?.organizationId;
    if (organizationId == null) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(categoryRepositoryProvider)
          .createCategory(organizationId: organizationId, name: name),
    );
    if (!state.hasError) {
      ref.invalidate(categoryListNotifierProvider);
    }
  }
}
