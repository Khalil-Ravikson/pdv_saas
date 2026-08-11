import '../../../../core/utils/money.dart';

/// Produto de uma unidade específica (varia por `location`, conforme
/// CLAUDE.md seção 6). `categoryId` é opcional — "sem categoria" é válido.
final class Product {
  const Product({
    required this.id,
    required this.organizationId,
    required this.locationId,
    this.categoryId,
    required this.name,
    required this.price,
    required this.stockControlled,
    required this.active,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String locationId;
  final String? categoryId;
  final String name;
  final Money price;
  final bool stockControlled;
  final bool active;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == id &&
          other.organizationId == organizationId &&
          other.locationId == locationId &&
          other.categoryId == categoryId &&
          other.name == name &&
          other.price == price &&
          other.stockControlled == stockControlled &&
          other.active == active &&
          other.createdAt == createdAt);

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    locationId,
    categoryId,
    name,
    price,
    stockControlled,
    active,
    createdAt,
  );
}
