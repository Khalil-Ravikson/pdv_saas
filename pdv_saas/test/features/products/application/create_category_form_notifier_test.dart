import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/organization/application/organization_membership_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';
import 'package:pdv_saas/features/products/application/create_category_form_notifier.dart';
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
    // Garante que a membership já resolveu antes do teste chamar submit(),
    // igual ao app real (o roteamento só mostra o formulário depois disso).
    await container.read(organizationMembershipNotifierProvider.future);
    return container;
  }

  group('CreateCategoryFormNotifier', () {
    test('owner: submit cria a categoria com sucesso', () async {
      final fake = FakeCategoryRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        fakeCategories: fake,
      );
      addTearDown(container.dispose);
      container.listen(createCategoryFormNotifierProvider, (_, _) {});

      await container
          .read(createCategoryFormNotifierProvider.notifier)
          .submit(name: 'Bebidas');

      final state = container.read(createCategoryFormNotifierProvider);
      expect(state.hasError, isFalse);
      expect(fake.createCalled, isTrue);
    });

    test('owner: exceção do repositório é propagada', () async {
      final fake = FakeCategoryRepository()
        ..createException = const ValidationException(
          'Já existe uma categoria com esse nome.',
        );
      final container = await buildContainer(
        role: OrgRole.owner,
        fakeCategories: fake,
      );
      addTearDown(container.dispose);
      container.listen(createCategoryFormNotifierProvider, (_, _) {});

      await container
          .read(createCategoryFormNotifierProvider.notifier)
          .submit(name: 'Bebidas');

      final state = container.read(createCategoryFormNotifierProvider);
      expect(state.error, isA<ValidationException>());
    });

    test('employee: bloqueado sem chamar o repositório', () async {
      final fake = FakeCategoryRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        fakeCategories: fake,
      );
      addTearDown(container.dispose);
      container.listen(createCategoryFormNotifierProvider, (_, _) {});

      await container
          .read(createCategoryFormNotifierProvider.notifier)
          .submit(name: 'Bebidas');

      final state = container.read(createCategoryFormNotifierProvider);
      expect(state.error, isA<PermissionException>());
      expect(fake.createCalled, isFalse);
    });
  });
}
