import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/organization/application/organization_membership_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';
import 'package:pdv_saas/features/products/application/category_activation_notifier.dart';
import 'package:pdv_saas/features/products/application/products_providers.dart';

import '../../auth/fakes/fake_auth_repository.dart';
import '../../organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_category_repository.dart';

void main() {
  const session = AppSession(userId: 'u1', email: 'a@b.com');

  Future<ProviderContainer> buildContainer({
    required OrgRole role,
    required FakeCategoryRepository fakeCategories,
  }) async {
    final membership = OrganizationMembership(
      organizationId: 'org-1',
      locationId: 'loc-1',
      role: role,
    );
    final fakeAuth = FakeAuthRepository(initialSession: session);
    final fakeOrg = FakeOrganizationRepository(membership: membership);
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(fakeAuth),
        organizationRepositoryProvider.overrideWithValue(fakeOrg),
        categoryRepositoryProvider.overrideWithValue(fakeCategories),
      ],
    );
    addTearDown(fakeAuth.dispose);
    await container.read(organizationMembershipNotifierProvider.future);
    return container;
  }

  group('CategoryActivationNotifier', () {
    test('owner: toggle desativa a categoria com sucesso', () async {
      final fake = FakeCategoryRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        fakeCategories: fake,
      );
      addTearDown(container.dispose);
      container.listen(categoryActivationNotifierProvider, (_, _) {});

      await container
          .read(categoryActivationNotifierProvider.notifier)
          .toggle(id: 'cat-1', active: false);

      final state = container.read(categoryActivationNotifierProvider);
      expect(state.hasError, isFalse);
      expect(fake.setActiveCalled, isTrue);
    });

    test('employee: bloqueado sem chamar o repositório', () async {
      final fake = FakeCategoryRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        fakeCategories: fake,
      );
      addTearDown(container.dispose);
      container.listen(categoryActivationNotifierProvider, (_, _) {});

      await container
          .read(categoryActivationNotifierProvider.notifier)
          .toggle(id: 'cat-1', active: false);

      final state = container.read(categoryActivationNotifierProvider);
      expect(state.error, isA<PermissionException>());
      expect(fake.setActiveCalled, isFalse);
    });
  });
}
