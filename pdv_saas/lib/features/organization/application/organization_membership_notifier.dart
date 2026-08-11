import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_notifier.dart';
import '../domain/entities/organization_membership.dart';
import 'organization_providers.dart';

/// Vínculo do usuário autenticado com uma organização, se houver. Depende
/// de [authNotifierProvider]: refaz a busca ao logar e volta para `null` ao
/// deslogar (evita vazar a organização de um usuário anterior no mesmo
/// dispositivo para o próximo que logar).
final organizationMembershipNotifierProvider =
    AsyncNotifierProvider<
      OrganizationMembershipNotifier,
      OrganizationMembership?
    >(OrganizationMembershipNotifier.new);

class OrganizationMembershipNotifier
    extends AsyncNotifier<OrganizationMembership?> {
  @override
  Future<OrganizationMembership?> build() async {
    final session = ref.watch(authNotifierProvider).value;
    if (session == null) return null;
    return ref.read(organizationRepositoryProvider).fetchCurrentMembership();
  }
}
