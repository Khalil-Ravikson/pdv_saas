import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/organization/application/organization_membership_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';

import '../../auth/fakes/fake_auth_repository.dart';
import '../fakes/fake_organization_repository.dart';

void main() {
  group('OrganizationMembershipNotifier', () {
    test('sem sessão, retorna null sem consultar o repositório', () async {
      final fakeAuth = FakeAuthRepository();
      final fakeOrg = FakeOrganizationRepository(
        membership: const OrganizationMembership(
          organizationId: 'org-1',
          locationId: 'loc-1',
          role: OrgRole.owner,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(fakeAuth.dispose);

      final value = await container.read(
        organizationMembershipNotifierProvider.future,
      );
      expect(value, isNull);
    });

    test('com sessão e sem organização, retorna null', () async {
      const session = AppSession(userId: 'u1', email: 'a@b.com');
      final fakeAuth = FakeAuthRepository(initialSession: session);
      final fakeOrg = FakeOrganizationRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(fakeAuth.dispose);

      final value = await container.read(
        organizationMembershipNotifierProvider.future,
      );
      expect(value, isNull);
    });

    test('com sessão e organização existente, retorna o vínculo', () async {
      const session = AppSession(userId: 'u1', email: 'a@b.com');
      const membership = OrganizationMembership(
        organizationId: 'org-1',
        locationId: 'loc-1',
        role: OrgRole.owner,
      );
      final fakeAuth = FakeAuthRepository(initialSession: session);
      final fakeOrg = FakeOrganizationRepository(membership: membership);
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(fakeAuth.dispose);

      final value = await container.read(
        organizationMembershipNotifierProvider.future,
      );
      expect(value, membership);
    });
  });
}
