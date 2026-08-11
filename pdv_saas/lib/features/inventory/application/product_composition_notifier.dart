import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../domain/entities/product_composition.dart';
import '../domain/repositories/product_composition_repository.dart';
import 'inventory_providers.dart';

/// Carrega/salva a composição de um produto vendável. Sem `.family`, mesmo
/// raciocínio de `PreparationRecipeNotifier`.
final productCompositionNotifierProvider =
    NotifierProvider.autoDispose<
      ProductCompositionNotifier,
      AsyncValue<List<ProductComposition>>
    >(ProductCompositionNotifier.new);

class ProductCompositionNotifier
    extends Notifier<AsyncValue<List<ProductComposition>>> {
  @override
  AsyncValue<List<ProductComposition>> build() => const AsyncData([]);

  Future<void> load(String productId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(productCompositionRepositoryProvider)
          .getComposition(productId: productId),
    );
  }

  Future<bool> save({
    required String productId,
    required String organizationId,
    required List<ProductCompositionInput> items,
  }) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.productsUpdate)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return false;
    }

    state = const AsyncLoading();
    final repository = ref.read(productCompositionRepositoryProvider);
    state = await AsyncValue.guard(() async {
      await repository.setComposition(
        productId: productId,
        organizationId: organizationId,
        items: items,
      );
      return repository.getComposition(productId: productId);
    });
    return !state.hasError;
  }
}
