import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../organization/application/organization_membership_notifier.dart';
import '../domain/entities/ingredient.dart';
import 'inventory_providers.dart';

final ingredientListNotifierProvider =
    AsyncNotifierProvider<IngredientListNotifier, List<Ingredient>>(
      IngredientListNotifier.new,
    );

class IngredientListNotifier extends AsyncNotifier<List<Ingredient>> {
  @override
  Future<List<Ingredient>> build() async {
    final membership = await ref.watch(
      organizationMembershipNotifierProvider.future,
    );
    if (membership == null) return const [];
    return ref
        .read(ingredientRepositoryProvider)
        .listIngredients(
          organizationId: membership.organizationId,
          locationId: membership.locationId,
        );
  }
}
