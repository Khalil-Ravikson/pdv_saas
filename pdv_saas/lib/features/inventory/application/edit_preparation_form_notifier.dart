import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../domain/entities/stock_unit.dart';
import 'inventory_providers.dart';
import 'preparation_list_notifier.dart';

final editPreparationFormNotifierProvider =
    NotifierProvider.autoDispose<EditPreparationFormNotifier, AsyncValue<void>>(
      EditPreparationFormNotifier.new,
    );

class EditPreparationFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({
    required String id,
    required String name,
    required StockUnit unit,
  }) async {
    if (!ref
        .read(permissionCheckerProvider)
        .can(Permission.preparationsUpdate)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(preparationRepositoryProvider)
          .updatePreparation(id: id, name: name, unit: unit),
    );
    if (!state.hasError) {
      ref.invalidate(preparationListNotifierProvider);
    }
  }
}
