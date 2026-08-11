import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/cash_register/application/cash_register_providers.dart';
import 'package:pdv_saas/features/cash_register/application/current_cash_register_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_membership_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';
import 'package:pdv_saas/features/products/domain/entities/product.dart';
import 'package:pdv_saas/features/sales/application/cart_notifier.dart';
import 'package:pdv_saas/features/sales/application/complete_sale_notifier.dart';
import 'package:pdv_saas/features/sales/application/sales_providers.dart';
import 'package:pdv_saas/features/sales/domain/entities/payment.dart';

import '../../../features/auth/fakes/fake_auth_repository.dart';
import '../../../features/cash_register/fakes/fake_cash_register_repository.dart';
import '../../../features/organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_sales_repository.dart';

Product _product() => Product(
  id: 'p1',
  organizationId: 'org-1',
  locationId: 'loc-1',
  name: 'Produto',
  price: Money.fromCents(1000),
  stockControlled: false,
  active: true,
  createdAt: DateTime(2026),
);

void main() {
  Future<ProviderContainer> buildContainer({
    required OrgRole role,
    required FakeSalesRepository fakeSales,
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
    final fakeCash = FakeCashRegisterRepository();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(fakeAuth),
        organizationRepositoryProvider.overrideWithValue(fakeOrg),
        cashRegisterRepositoryProvider.overrideWithValue(fakeCash),
        salesRepositoryProvider.overrideWithValue(fakeSales),
      ],
    );
    addTearDown(fakeAuth.dispose);
    await container.read(organizationMembershipNotifierProvider.future);
    await container.read(currentCashRegisterNotifierProvider.future);
    return container;
  }

  group('CompleteSaleNotifier', () {
    test('carrinho vazio é bloqueado sem chamar o repositório', () async {
      final fakeSales = FakeSalesRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        fakeSales: fakeSales,
      );
      addTearDown(container.dispose);
      container.listen(completeSaleNotifierProvider, (_, _) {});

      await container.read(completeSaleNotifierProvider.notifier).submit();

      final state = container.read(completeSaleNotifierProvider);
      expect(state.error, isA<ValidationException>());
      expect(fakeSales.completeCalled, isFalse);
    });

    test(
      'com item no carrinho, chama o repositório e limpa o carrinho',
      () async {
        final fakeSales = FakeSalesRepository();
        final container = await buildContainer(
          role: OrgRole.owner,
          fakeSales: fakeSales,
        );
        addTearDown(container.dispose);
        container.listen(completeSaleNotifierProvider, (_, _) {});
        container.read(cartNotifierProvider.notifier).addItem(_product());
        container
            .read(cartNotifierProvider.notifier)
            .addPayment(PaymentMethod.cash, Money.fromCents(1000));

        await container.read(completeSaleNotifierProvider.notifier).submit();

        final state = container.read(completeSaleNotifierProvider);
        expect(state.hasError, isFalse);
        expect(fakeSales.completeCalled, isTrue);
        expect(container.read(cartNotifierProvider).lines, isEmpty);
      },
    );

    test('employee sem permissão de venda é bloqueado', () async {
      // A matriz padrão dá salesCreate a employee; este teste cobre o gate
      // em si simulando ausência de membership (usuário deslogado da
      // organização), que produz o mesmo bloqueio de permissão.
      final fakeSales = FakeSalesRepository();
      final fakeAuth = FakeAuthRepository();
      final fakeOrg = FakeOrganizationRepository();
      final fakeCash = FakeCashRegisterRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
          cashRegisterRepositoryProvider.overrideWithValue(fakeCash),
          salesRepositoryProvider.overrideWithValue(fakeSales),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(fakeAuth.dispose);
      container.listen(completeSaleNotifierProvider, (_, _) {});

      await container.read(completeSaleNotifierProvider.notifier).submit();

      final state = container.read(completeSaleNotifierProvider);
      expect(state.error, isA<PermissionException>());
      expect(fakeSales.completeCalled, isFalse);
    });
  });
}
