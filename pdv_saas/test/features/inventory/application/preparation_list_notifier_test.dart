import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/utils/quantity.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/inventory/application/inventory_providers.dart';
import 'package:pdv_saas/features/inventory/application/preparation_list_notifier.dart';
import 'package:pdv_saas/features/inventory/domain/entities/preparation.dart';
import 'package:pdv_saas/features/inventory/domain/entities/stock_unit.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';

import '../../auth/fakes/fake_auth_repository.dart';
import '../../organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_preparation_repository.dart';

void main() {
  group('PreparationListNotifier', () {
    test(
      'sem sessão, retorna lista vazia sem consultar o repositório',
      () async {
        final fakeAuth = FakeAuthRepository();
        final fakeOrg = FakeOrganizationRepository();
        final fakePreparations = FakePreparationRepository()
          ..preparationsToReturn = [
            Preparation(
              id: 'p1',
              organizationId: 'org-1',
              locationId: 'loc-1',
              name: 'Arroz cozido',
              unit: StockUnit.gram,
              currentQuantity: Quantity.fromDecimal(500),
              active: true,
              createdAt: DateTime(2026),
            ),
          ];
        final container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(fakeAuth),
            organizationRepositoryProvider.overrideWithValue(fakeOrg),
            preparationRepositoryProvider.overrideWithValue(fakePreparations),
          ],
        );
        addTearDown(container.dispose);
        addTearDown(fakeAuth.dispose);

        final result = await container.read(
          preparationListNotifierProvider.future,
        );
        expect(result, isEmpty);
      },
    );

    test('com organização, retorna as preparações da unidade', () async {
      const session = AppSession(userId: 'u1', email: 'a@b.com');
      const membership = OrganizationMembership(
        organizationId: 'org-1',
        locationId: 'loc-1',
        role: OrgRole.owner,
      );
      final preparation = Preparation(
        id: 'p1',
        organizationId: 'org-1',
        locationId: 'loc-1',
        name: 'Arroz cozido',
        unit: StockUnit.gram,
        currentQuantity: Quantity.fromDecimal(500),
        active: true,
        createdAt: DateTime(2026),
      );
      final fakeAuth = FakeAuthRepository(initialSession: session);
      final fakeOrg = FakeOrganizationRepository(membership: membership);
      final fakePreparations = FakePreparationRepository()
        ..preparationsToReturn = [preparation];
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
          preparationRepositoryProvider.overrideWithValue(fakePreparations),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(fakeAuth.dispose);

      final result = await container.read(
        preparationListNotifierProvider.future,
      );
      expect(result, [preparation]);
    });
  });
}
