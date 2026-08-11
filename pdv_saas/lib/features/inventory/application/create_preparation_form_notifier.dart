import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../organization/application/organization_membership_notifier.dart';
import '../domain/entities/stock_unit.dart';
import 'inventory_providers.dart';
import 'preparation_list_notifier.dart';

final createPreparationFormNotifierProvider =
    NotifierProvider.autoDispose<
      CreatePreparationFormNotifier,
      AsyncValue<void>
    >(CreatePreparationFormNotifier.new);

class CreatePreparationFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({required String name, required StockUnit unit}) async {
    if (!ref
        .read(permissionCheckerProvider)
        .can(Permission.preparationsCreate)) {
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
          .read(preparationRepositoryProvider)
          .createPreparation(
            organizationId: membership.organizationId,
            locationId: membership.locationId,
            name: name,
            unit: unit,
          ),
    );
    if (!state.hasError) {
      ref.invalidate(preparationListNotifierProvider);
    }
  }
}
