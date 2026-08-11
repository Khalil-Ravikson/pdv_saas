import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/inventory/application/create_ingredient_form_notifier.dart';
import 'package:pdv_saas/features/inventory/application/inventory_providers.dart';
import 'package:pdv_saas/features/inventory/domain/entities/stock_unit.dart';
import 'package:pdv_saas/features/organization/application/organization_membership_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';

import '../../auth/fakes/fake_auth_repository.dart';
import '../../organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_ingredient_repository.dart';

void main() {
  const session = AppSession(userId: 'u1', email: 'a@b.com');

  Future<ProviderContainer> buildContainer({
    required OrgRole role,
    required FakeIngredientRepository fakeIngredients,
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
        ingredientRepositoryProvider.overrideWithValue(fakeIngredients),
      ],
    );
    addTearDown(fakeAuth.dispose);
    await container.read(organizationMembershipNotifierProvider.future);
    return container;
  }

  group('CreateIngredientFormNotifier', () {
    test('owner: submit cria o ingrediente com sucesso', () async {
      final fake = FakeIngredientRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        fakeIngredients: fake,
      );
      addTearDown(container.dispose);
      container.listen(createIngredientFormNotifierProvider, (_, _) {});

      await container
          .read(createIngredientFormNotifierProvider.notifier)
          .submit(name: 'Arroz', unit: StockUnit.gram);

      final state = container.read(createIngredientFormNotifierProvider);
      expect(state.hasError, isFalse);
      expect(fake.createCalled, isTrue);
    });

    test('employee: bloqueado sem chamar o repositório', () async {
      final fake = FakeIngredientRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        fakeIngredients: fake,
      );
      addTearDown(container.dispose);
      container.listen(createIngredientFormNotifierProvider, (_, _) {});

      await container
          .read(createIngredientFormNotifierProvider.notifier)
          .submit(name: 'Arroz', unit: StockUnit.gram);

      final state = container.read(createIngredientFormNotifierProvider);
      expect(state.error, isA<PermissionException>());
      expect(fake.createCalled, isFalse);
    });
  });
}
