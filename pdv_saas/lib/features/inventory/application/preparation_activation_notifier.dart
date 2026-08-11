import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import 'inventory_providers.dart';
import 'preparation_list_notifier.dart';

final preparationActivationNotifierProvider =
    NotifierProvider.autoDispose<
      PreparationActivationNotifier,
      AsyncValue<void>
    >(PreparationActivationNotifier.new);

class PreparationActivationNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> toggle({required String id, required bool active}) async {
    if (!ref
        .read(permissionCheckerProvider)
        .can(Permission.preparationsDelete)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(preparationRepositoryProvider)
          .setPreparationActive(id: id, active: active),
    );
    if (!state.hasError) {
      ref.invalidate(preparationListNotifierProvider);
    }
  }
}
