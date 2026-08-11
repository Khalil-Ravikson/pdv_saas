import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../organization/application/organization_membership_notifier.dart';
import '../domain/entities/preparation.dart';
import 'inventory_providers.dart';

final preparationListNotifierProvider =
    AsyncNotifierProvider<PreparationListNotifier, List<Preparation>>(
      PreparationListNotifier.new,
    );

class PreparationListNotifier extends AsyncNotifier<List<Preparation>> {
  @override
  Future<List<Preparation>> build() async {
    final membership = await ref.watch(
      organizationMembershipNotifierProvider.future,
    );
    if (membership == null) return const [];
    return ref
        .read(preparationRepositoryProvider)
        .listPreparations(
          organizationId: membership.organizationId,
          locationId: membership.locationId,
        );
  }
}
