import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/organization/application/organization_membership_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';
import 'package:pdv_saas/features/sales/application/cancel_sale_notifier.dart';
import 'package:pdv_saas/features/sales/application/sales_providers.dart';
import 'package:pdv_saas/features/sales/domain/entities/sale.dart';

import '../../../features/auth/fakes/fake_auth_repository.dart';
import '../../../features/organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_sales_repository.dart';

Sale _sale({required String createdBy}) => Sale(
  id: 'sale-1',
  organizationId: 'org-1',
  locationId: 'loc-1',
  status: SaleStatus.completed,
  subtotal: Money.fromCents(1000),
  discountAmount: Money.zero,
  total: Money.fromCents(1000),
  clientOperationId: 'op-1',
  createdBy: createdBy,
  createdAt: DateTime(2026),
);

void main() {
  Future<ProviderContainer> buildContainer({
    required OrgRole role,
    required String loggedInUserId,
    required FakeSalesRepository fakeSales,
  }) async {
    final membership = OrganizationMembership(
      organizationId: 'org-1',
      locationId: 'loc-1',
      role: role,
    );
    final fakeAuth = FakeAuthRepository(
      initialSession: AppSession(userId: loggedInUserId, email: 'a@b.com'),
    );
    final fakeOrg = FakeOrganizationRepository(membership: membership);
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(fakeAuth),
        organizationRepositoryProvider.overrideWithValue(fakeOrg),
        salesRepositoryProvider.overrideWithValue(fakeSales),
      ],
    );
    addTearDown(fakeAuth.dispose);
    await container.read(organizationMembershipNotifierProvider.future);
    return container;
  }

  group('CancelSaleNotifier', () {
    test('owner cancela venda criada por outro usuário', () async {
      final fakeSales = FakeSalesRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        loggedInUserId: 'owner-1',
        fakeSales: fakeSales,
      );
      addTearDown(container.dispose);
      container.listen(cancelSaleNotifierProvider, (_, _) {});

      await container
          .read(cancelSaleNotifierProvider.notifier)
          .submit(
            sale: _sale(createdBy: 'employee-1'),
            reason: 'engano',
          );

      final state = container.read(cancelSaleNotifierProvider);
      expect(state.hasError, isFalse);
      expect(fakeSales.cancelCalled, isTrue);
      expect(fakeSales.lastCancelReason, 'engano');
    });

    test('employee cancela a própria venda', () async {
      final fakeSales = FakeSalesRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        loggedInUserId: 'employee-1',
        fakeSales: fakeSales,
      );
      addTearDown(container.dispose);
      container.listen(cancelSaleNotifierProvider, (_, _) {});

      await container
          .read(cancelSaleNotifierProvider.notifier)
          .submit(
            sale: _sale(createdBy: 'employee-1'),
            reason: 'engano',
          );

      expect(fakeSales.cancelCalled, isTrue);
    });

    test('employee é bloqueado ao cancelar venda de outro', () async {
      final fakeSales = FakeSalesRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        loggedInUserId: 'employee-1',
        fakeSales: fakeSales,
      );
      addTearDown(container.dispose);
      container.listen(cancelSaleNotifierProvider, (_, _) {});

      await container
          .read(cancelSaleNotifierProvider.notifier)
          .submit(
            sale: _sale(createdBy: 'other-employee'),
            reason: 'engano',
          );

      final state = container.read(cancelSaleNotifierProvider);
      expect(state.error, isA<PermissionException>());
      expect(fakeSales.cancelCalled, isFalse);
    });
  });
}
