/// Categoria de produtos, compartilhada por toda a organização (não varia
/// por unidade — ver CLAUDE.md seção 6).
final class Category {
  const Category({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.active,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String name;
  final bool active;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == id &&
          other.organizationId == organizationId &&
          other.name == name &&
          other.active == active &&
          other.createdAt == createdAt);

  @override
  int get hashCode => Object.hash(id, organizationId, name, active, createdAt);
}
