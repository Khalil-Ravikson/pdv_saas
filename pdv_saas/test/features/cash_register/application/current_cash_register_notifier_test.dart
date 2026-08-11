import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/cash_register/application/cash_register_providers.dart';
import 'package:pdv_saas/features/cash_register/application/current_cash_register_notifier.dart';
import 'package:pdv_saas/features/cash_register/domain/entities/cash_register.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';

import '../../auth/fakes/fake_auth_repository.dart';
import '../../organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_cash_register_repository.dart';

void main() {
  group('CurrentCashRegisterNotifier', () {
    test('sem sessão, retorna null sem consultar o repositório', () async {
      final fakeAuth = FakeAuthRepository();
      final fakeOrg = FakeOrganizationRepository();
      final fakeCash = FakeCashRegisterRepository()
        ..openRegisterToReturn = CashRegister(
          id: 'r1',
          organizationId: 'org-1',
          locationId: 'loc-1',
          openedBy: 'u1',
          openingBalance: Money.zero,
          status: CashRegisterStatus.open,
          openedAt: DateTime(2026),
        );
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
          cashRegisterRepositoryProvider.overrideWithValue(fakeCash),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(fakeAuth.dispose);

      final result = await container.read(
        currentCashRegisterNotifierProvider.future,
      );
      expect(result, isNull);
    });

    test('com organização, retorna o caixa aberto da unidade', () async {
      const session = AppSession(userId: 'u1', email: 'a@b.com');
      const membership = OrganizationMembership(
        organizationId: 'org-1',
        locationId: 'loc-1',
        role: OrgRole.owner,
      );
      final register = CashRegister(
        id: 'r1',
        organizationId: 'org-1',
        locationId: 'loc-1',
        openedBy: 'u1',
        openingBalance: Money.zero,
        status: CashRegisterStatus.open,
        openedAt: DateTime(2026),
      );
      final fakeAuth = FakeAuthRepository(initialSession: session);
      final fakeOrg = FakeOrganizationRepository(membership: membership);
      final fakeCash = FakeCashRegisterRepository()
        ..openRegisterToReturn = register;
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
          cashRegisterRepositoryProvider.overrideWithValue(fakeCash),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(fakeAuth.dispose);

      final result = await container.read(
        currentCashRegisterNotifierProvider.future,
      );
      expect(result, register);
    });
  });
}
