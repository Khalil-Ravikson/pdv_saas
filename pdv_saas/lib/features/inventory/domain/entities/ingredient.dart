import '../../../../core/utils/quantity.dart';
import 'stock_unit.dart';

/// Insumo cru comprado (arroz cru, fraldinha crua). `currentQuantity` é
/// sempre calculado a partir de `ingredient_movements` — nunca uma coluna
/// redundante (mesmo padrão de `CashRegister` na Fase 5).
final class Ingredient {
  const Ingredient({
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
      (other is Ingredient &&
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
