import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';
import 'package:pdv_saas/main.dart';

import 'features/auth/fakes/fake_auth_repository.dart';
import 'features/organization/fakes/fake_organization_repository.dart';

void main() {
  testWidgets('Sem sessão, a rota inicial redireciona para o login', (
    tester,
  ) async {
    final fakeAuth = FakeAuthRepository();
    final fakeOrg = FakeOrganizationRepository();
    addTearDown(fakeAuth.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
        ],
        child: const PdvSaasApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsWidgets);
    expect(find.text('Login concluído.'), findsNothing);
  });

  testWidgets(
    'Com sessão e sem organização, redireciona para criar organização',
    (tester) async {
      const session = AppSession(userId: 'u1', email: 'a@b.com');
      final fakeAuth = FakeAuthRepository(initialSession: session);
      final fakeOrg = FakeOrganizationRepository();
      addTearDown(fakeAuth.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(fakeAuth),
            organizationRepositoryProvider.overrideWithValue(fakeOrg),
          ],
          child: const PdvSaasApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Como se chama o seu negócio?'), findsOneWidget);
      expect(find.text('Login concluído.'), findsNothing);
    },
  );

  testWidgets('Com sessão e organização, exibe a home', (tester) async {
    const session = AppSession(userId: 'u1', email: 'a@b.com');
    const membership = OrganizationMembership(
      organizationId: 'org-1',
      locationId: 'loc-1',
      role: OrgRole.owner,
    );
    final fakeAuth = FakeAuthRepository(initialSession: session);
    final fakeOrg = FakeOrganizationRepository(membership: membership);
    addTearDown(fakeAuth.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
        ],
        child: const PdvSaasApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Login concluído.'), findsOneWidget);
  });
}
