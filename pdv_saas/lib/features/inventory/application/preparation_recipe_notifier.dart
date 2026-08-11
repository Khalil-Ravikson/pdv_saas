import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../domain/entities/preparation_ingredient.dart';
import '../domain/repositories/preparation_repository.dart';
import 'inventory_providers.dart';

/// Carrega/salva a receita de uma preparação. Não usa `.family` — a tela
/// chama [load]/[save] explicitamente com o id da preparação em questão
/// (evita o overhead de uma família de providers para um caso de uso só).
final preparationRecipeNotifierProvider =
    NotifierProvider.autoDispose<
      PreparationRecipeNotifier,
      AsyncValue<List<PreparationIngredient>>
    >(PreparationRecipeNotifier.new);

class PreparationRecipeNotifier
    extends Notifier<AsyncValue<List<PreparationIngredient>>> {
  @override
  AsyncValue<List<PreparationIngredient>> build() => const AsyncData([]);

  Future<void> load(String preparationId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(preparationRepositoryProvider)
          .getRecipe(preparationId: preparationId),
    );
  }

  Future<bool> save({
    required String preparationId,
    required String organizationId,
    required List<PreparationIngredientInput> items,
  }) async {
    if (!ref
        .read(permissionCheckerProvider)
        .can(Permission.preparationsUpdate)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return false;
    }

    state = const AsyncLoading();
    final repository = ref.read(preparationRepositoryProvider);
    state = await AsyncValue.guard(() async {
      await repository.setRecipe(
        preparationId: preparationId,
        organizationId: organizationId,
        items: items,
      );
      return repository.getRecipe(preparationId: preparationId);
    });
    return !state.hasError;
  }
}
