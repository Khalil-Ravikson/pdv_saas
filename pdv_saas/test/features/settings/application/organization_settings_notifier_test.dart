import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/organization/application/organization_membership_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';
import 'package:pdv_saas/features/settings/application/organization_settings_notifier.dart';
import 'package:pdv_saas/features/settings/application/organization_settings_providers.dart';

import '../../../features/auth/fakes/fake_auth_repository.dart';
import '../../../features/organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_organization_settings_repository.dart';

void main() {
  Future<ProviderContainer> buildContainer({
    required OrgRole role,
    required FakeOrganizationSettingsRepository fakeSettings,
  }) async {
    final membership = OrganizationMembership(
      organizationId: 'org-1',
      locationId: 'loc-1',
      role: role,
    );
    final fakeAuth = FakeAuthRepository(
      initialSession: const AppSession(userId: 'u1', email: 'a@b.com'),
    );
    final fakeOrg = FakeOrganizationRepository(membership: membership);
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(fakeAuth),
        organizationRepositoryProvider.overrideWithValue(fakeOrg),
        organizationSettingsRepositoryProvider.overrideWithValue(fakeSettings),
      ],
    );
    addTearDown(fakeAuth.dispose);
    await container.read(organizationMembershipNotifierProvider.future);
    return container;
  }

  group('OrganizationSettingsNotifier', () {
    test('owner salva o desconto máximo', () async {
      final fakeSettings = FakeOrganizationSettingsRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        fakeSettings: fakeSettings,
      );
      addTearDown(container.dispose);
      await container.read(organizationSettingsNotifierProvider.future);
      container.listen(organizationSettingsNotifierProvider, (_, _) {});

      await container
          .read(organizationSettingsNotifierProvider.notifier)
          .save(maxDiscountAmount: Money.fromCents(500));

      expect(fakeSettings.updateCalled, isTrue);
      final state = container.read(organizationSettingsNotifierProvider);
      expect(state.value?.maxDiscountAmount, Money.fromCents(500));
    });

    test('employee é bloqueado ao tentar salvar', () async {
      final fakeSettings = FakeOrganizationSettingsRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        fakeSettings: fakeSettings,
      );
      addTearDown(container.dispose);
      await container.read(organizationSettingsNotifierProvider.future);
      container.listen(organizationSettingsNotifierProvider, (_, _) {});

      await container
          .read(organizationSettingsNotifierProvider.notifier)
          .save(maxDiscountAmount: Money.fromCents(500));

      final state = container.read(organizationSettingsNotifierProvider);
      expect(state.error, isA<PermissionException>());
      expect(fakeSettings.updateCalled, isFalse);
    });
  });
}
