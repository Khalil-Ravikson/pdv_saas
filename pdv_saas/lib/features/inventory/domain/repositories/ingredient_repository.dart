import '../../../../core/utils/quantity.dart';
import '../entities/ingredient.dart';
import '../entities/ingredient_movement.dart';
import '../entities/stock_unit.dart';

/// Contrato de ingredientes. Sem `delete` — apenas desativação lógica
/// (CLAUDE.md seção 9). `current_quantity` nunca é escrita direto — só via
/// as movimentações abaixo.
abstract interface class IngredientRepository {
  Future<List<Ingredient>> listIngredients({
    required String organizationId,
    required String locationId,
  });

  Future<Ingredient> createIngredient({
    required String organizationId,
    required String locationId,
    required String name,
    required StockUnit unit,
  });

  Future<Ingredient> updateIngredient({
    required String id,
    required String name,
    required StockUnit unit,
  });

  Future<Ingredient> setIngredientActive({
    required String id,
    required bool active,
  });

  Future<List<IngredientMovement>> listMovements({
    required String ingredientId,
  });

  Future<IngredientMovement> registerPurchase({
    required String ingredientId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
  });

  /// [quantity] pode ser positiva ou negativa (correção em qualquer sentido).
  Future<IngredientMovement> registerAdjustment({
    required String ingredientId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  });

  /// [quantity] é a magnitude positiva perdida; a implementação grava
  /// negativo.
  Future<IngredientMovement> registerLoss({
    required String ingredientId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  });
}
