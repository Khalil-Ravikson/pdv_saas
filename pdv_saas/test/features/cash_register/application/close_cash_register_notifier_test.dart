import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/cash_register/application/cash_register_providers.dart';
import 'package:pdv_saas/features/cash_register/application/close_cash_register_notifier.dart';
import 'package:pdv_saas/features/cash_register/application/current_cash_register_notifier.dart';
import 'package:pdv_saas/features/cash_register/domain/entities/cash_register.dart';
import 'package:pdv_saas/features/organization/application/organization_membership_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';

import '../../auth/fakes/fake_auth_repository.dart';
import '../../organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_cash_register_repository.dart';

void main() {
  Future<ProviderContainer> buildContainer({
    required OrgRole role,
    required String loggedInUserId,
    required FakeCashRegisterRepository fakeCash,
    String? openedBy,
  }) async {
    if (openedBy != null) {
      fakeCash.openRegisterToReturn = CashRegister(
        id: 'r1',
        organizationId: 'org-1',
        locationId: 'loc-1',
        openedBy: openedBy,
        openingBalance: Money.fromCents(5000),
        status: CashRegisterStatus.open,
        openedAt: DateTime(2026),
      );
    }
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
        cashRegisterRepositoryProvider.overrideWithValue(fakeCash),
      ],
    );
    addTearDown(fakeAuth.dispose);
    await container.read(organizationMembershipNotifierProvider.future);
    await container.read(currentCashRegisterNotifierProvider.future);
    return container;
  }

  group('CloseCashRegisterNotifier', () {
    test('owner fecha caixa aberto por outro usuário', () async {
      final fake = FakeCashRegisterRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        loggedInUserId: 'owner-1',
        openedBy: 'employee-1',
        fakeCash: fake,
      );
      addTearDown(container.dispose);
      container.listen(closeCashRegisterNotifierProvider, (_, _) {});

      await container
          .read(closeCashRegisterNotifierProvider.notifier)
          .submit(actualBalance: Money.fromCents(5000));

      final state = container.read(closeCashRegisterNotifierProvider);
      expect(state.hasError, isFalse);
      expect(fake.closeCalled, isTrue);
    });

    test('employee fecha o próprio caixa que abriu', () async {
      final fake = FakeCashRegisterRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        loggedInUserId: 'employee-1',
        openedBy: 'employee-1',
        fakeCash: fake,
      );
      addTearDown(container.dispose);
      container.listen(closeCashRegisterNotifierProvider, (_, _) {});

      await container
          .read(closeCashRegisterNotifierProvider.notifier)
          .submit(actualBalance: Money.fromCents(5000));

      final state = container.read(closeCashRegisterNotifierProvider);
      expect(state.hasError, isFalse);
      expect(fake.closeCalled, isTrue);
    });

    test('employee é bloqueado ao tentar fechar caixa de outro', () async {
      final fake = FakeCashRegisterRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        loggedInUserId: 'employee-1',
        openedBy: 'other-employee',
        fakeCash: fake,
      );
      addTearDown(container.dispose);
      container.listen(closeCashRegisterNotifierProvider, (_, _) {});

      await container
          .read(closeCashRegisterNotifierProvider.notifier)
          .submit(actualBalance: Money.fromCents(5000));

      final state = container.read(closeCashRegisterNotifierProvider);
      expect(state.error, isA<PermissionException>());
      expect(fake.closeCalled, isFalse);
    });

    test('sem caixa aberto, bloqueado sem chamar o repositório', () async {
      final fake = FakeCashRegisterRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        loggedInUserId: 'owner-1',
        fakeCash: fake,
      );
      addTearDown(container.dispose);
      container.listen(closeCashRegisterNotifierProvider, (_, _) {});

      await container
          .read(closeCashRegisterNotifierProvider.notifier)
          .submit(actualBalance: Money.fromCents(5000));

      final state = container.read(closeCashRegisterNotifierProvider);
      expect(state.error, isA<PermissionException>());
      expect(fake.closeCalled, isFalse);
    });
  });
}
