import '../entities/organization_membership.dart';

/// Contrato de organização. Implementado em `data/repositories` contra o
/// Supabase; `application`/`presentation` só conhecem esta interface.
abstract interface class OrganizationRepository {
  /// Vínculo do usuário autenticado, se houver. `null` significa que o
  /// usuário ainda não criou/não pertence a nenhuma organização.
  Future<OrganizationMembership?> fetchCurrentMembership();

  /// Cria a organização (+ unidade padrão) e vincula o usuário autenticado
  /// como `owner`. Falha se o usuário já pertencer a uma organização.
  Future<OrganizationMembership> createOrganization({required String name});
}
