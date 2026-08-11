import '../../../../core/utils/quantity.dart';
import 'stock_unit.dart';

/// Lote de cozinha (arroz cozido, vinagrete, carne assada). Não é vendido
/// diretamente. `currentQuantity` é sempre calculado a partir de
/// `preparation_movements`.
final class Preparation {
  const Preparation({
    required this.id,
    required this.organizationId,
    required this.locationId,
    required this.name,
    required this.unit,
    required this.currentQuantity,
    required this.active,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String locationId;
  final String name;
  final StockUnit unit;
  final Quantity currentQuantity;
  final bool active;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preparation &&
          other.id == id &&
          other.organizationId == organizationId &&
          other.locationId == locationId &&
          other.name == name &&
          other.unit == unit &&
          other.currentQuantity == currentQuantity &&
          other.active == active &&
          other.createdAt == createdAt);

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    locationId,
    name,
    unit,
    currentQuantity,
    active,
    createdAt,
  );
}
