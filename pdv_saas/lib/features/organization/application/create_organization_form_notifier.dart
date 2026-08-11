import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'organization_membership_notifier.dart';
import 'organization_providers.dart';

/// Estado de submissão do formulário de criação de organização.
final createOrganizationFormNotifierProvider =
    NotifierProvider.autoDispose<
      CreateOrganizationFormNotifier,
      AsyncValue<void>
    >(CreateOrganizationFormNotifier.new);

class CreateOrganizationFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({required String name}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(organizationRepositoryProvider)
          .createOrganization(name: name),
    );
    if (!state.hasError) {
      ref.invalidate(organizationMembershipNotifierProvider);
    }
  }
}
