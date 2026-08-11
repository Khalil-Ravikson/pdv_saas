/// Papéis do MVP (CLAUDE.md seção 8). Conversão explícita de/para o valor
/// `text` armazenado no banco — nunca `.name` cru.
enum OrgRole {
  owner,
  employee;

  static OrgRole fromDb(String value) => switch (value) {
    'owner' => OrgRole.owner,
    'employee' => OrgRole.employee,
    _ => throw ArgumentError('OrgRole desconhecido: $value'),
  };

  String toDb() => switch (this) {
    OrgRole.owner => 'owner',
    OrgRole.employee => 'employee',
  };
}

/// Vínculo do usuário autenticado com uma organização e uma unidade. Não
/// carrega dados de exibição da organização (nome, etc.) — isso é buscado
/// separadamente quando necessário.
final class OrganizationMembership {
  const OrganizationMembership({
    required this.organizationId,
    required this.locationId,
    required this.role,
  });

  final String organizationId;
  final String locationId;
  final OrgRole role;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrganizationMembership &&
          other.organizationId == organizationId &&
          other.locationId == locationId &&
          other.role == role);

  @override
  int get hashCode => Object.hash(organizationId, locationId, role);
}
