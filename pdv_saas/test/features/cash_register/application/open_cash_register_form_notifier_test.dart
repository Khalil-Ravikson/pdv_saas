import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/cash_register/application/cash_register_providers.dart';
import 'package:pdv_saas/features/cash_register/application/current_cash_register_notifier.dart';
import 'package:pdv_saas/features/cash_register/application/open_cash_register_form_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_membership_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';

import '../../auth/fakes/fake_auth_repository.dart';
import '../../organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_cash_register_repository.dart';

void main() {
  const session = AppSession(userId: 'u1', email: 'a@b.com');

  Future<ProviderContainer> buildContainer({
    required OrgRole role,
    required FakeCashRegisterRepository fakeCash,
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
        cashRegisterRepositoryProvider.overrideWithValue(fakeCash),
      ],
    );
    addTearDown(fakeAuth.dispose);
    await container.read(organizationMembershipNotifierProvider.future);
    await container.read(currentCashRegisterNotifierProvider.future);
    return container;
  }

  group('OpenCashRegisterFormNotifier', () {
    test('owner: submit abre o caixa com sucesso', () async {
      final fake = FakeCashRegisterRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        fakeCash: fake,
      );
      addTearDown(container.dispose);
      container.listen(openCashRegisterFormNotifierProvider, (_, _) {});

      await container
          .read(openCashRegisterFormNotifierProvider.notifier)
          .submit(openingBalance: Money.fromCents(5000));

      final state = container.read(openCashRegisterFormNotifierProvider);
      expect(state.hasError, isFalse);
      expect(fake.openCalled, isTrue);
    });

    test('employee: também pode abrir o caixa', () async {
      final fake = FakeCashRegisterRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        fakeCash: fake,
      );
      addTearDown(container.dispose);
      container.listen(openCashRegisterFormNotifierProvider, (_, _) {});

      await container
          .read(openCashRegisterFormNotifierProvider.notifier)
          .submit(openingBalance: Money.fromCents(5000));

      final state = container.read(openCashRegisterFormNotifierProvider);
      expect(state.hasError, isFalse);
      expect(fake.openCalled, isTrue);
    });
  });
}
