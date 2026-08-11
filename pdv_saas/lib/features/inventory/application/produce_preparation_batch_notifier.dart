import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/utils/quantity.dart';
import '../domain/entities/preparation.dart';
import 'ingredient_list_notifier.dart';
import 'inventory_providers.dart';
import 'preparation_list_notifier.dart';

/// Único notifier de mutação da feature com estado diferente de
/// `AsyncValue<void>` — a tela de produção mostra a preparação com o
/// estoque já atualizado, calculado pelo servidor (`produce_preparation_batch`).
final producePreparationBatchNotifierProvider =
    NotifierProvider.autoDispose<
      ProducePreparationBatchNotifier,
      AsyncValue<Preparation?>
    >(ProducePreparationBatchNotifier.new);

class ProducePreparationBatchNotifier
    extends Notifier<AsyncValue<Preparation?>> {
  @override
  AsyncValue<Preparation?> build() => const AsyncData(null);

  Future<void> submit({
    required String preparationId,
    required Quantity quantityProduced,
  }) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.stockProduce)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(preparationRepositoryProvider)
          .produceBatch(
            preparationId: preparationId,
            quantityProduced: quantityProduced,
          ),
    );
    if (!state.hasError) {
      ref.invalidate(preparationListNotifierProvider);
      ref.invalidate(ingredientListNotifierProvider);
    }
  }
}
