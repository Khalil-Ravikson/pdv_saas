import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/quantity.dart';
import 'package:pdv_saas/features/inventory/domain/entities/ingredient.dart';
import 'package:pdv_saas/features/inventory/domain/entities/ingredient_movement.dart';
import 'package:pdv_saas/features/inventory/domain/entities/stock_unit.dart';
import 'package:pdv_saas/features/inventory/domain/repositories/ingredient_repository.dart';

/// Fake de [IngredientRepository] para testes — sem rede.
class FakeIngredientRepository implements IngredientRepository {
  List<Ingredient> ingredientsToReturn = const [];
  AppException? createException;
  AppException? purchaseException;
  AppException? adjustmentException;
  AppException? lossException;
  bool createCalled = false;
  bool updateCalled = false;
  bool setActiveCalled = false;
  bool purchaseCalled = false;
  bool adjustmentCalled = false;
  bool lossCalled = false;
  Quantity? lastAdjustmentQuantity;

  @override
  Future<List<Ingredient>> listIngredients({
    required String organizationId,
    required String locationId,
  }) async => ingredientsToReturn;

  @override
  Future<Ingredient> createIngredient({
    required String organizationId,
    required String locationId,
    required String name,
    required StockUnit unit,
  }) async {
    createCalled = true;
    final exception = createException;
    if (exception != null) throw exception;
    return Ingredient(
      id: 'ing-1',
      organizationId: organizationId,
      locationId: locationId,
      name: name,
      unit: unit,
      currentQuantity: Quantity.zero,
      active: true,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<Ingredient> updateIngredient({
    required String id,
    required String name,
    required StockUnit unit,
  }) async {
    updateCalled = true;
    return Ingredient(
      id: id,
      organizationId: 'org-1',
      locationId: 'loc-1',
      name: name,
      unit: unit,
      currentQuantity: Quantity.zero,
      active: true,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<Ingredient> setIngredientActive({
    required String id,
    required bool active,
  }) async {
    setActiveCalled = true;
    return Ingredient(
      id: id,
      organizationId: 'org-1',
      locationId: 'loc-1',
      name: 'Ingrediente',
      unit: StockUnit.gram,
      currentQuantity: Quantity.zero,
      active: active,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<List<IngredientMovement>> listMovements({
    required String ingredientId,
  }) async => const [];

  @override
  Future<IngredientMovement> registerPurchase({
    required String ingredientId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
  }) async {
    purchaseCalled = true;
    final exception = purchaseException;
    if (exception != null) throw exception;
    return IngredientMovement(
      id: 'mov-1',
      organizationId: organizationId,
      locationId: locationId,
      ingredientId: ingredientId,
      type: IngredientMovementType.purchase,
      quantity: quantity,
      createdBy: createdBy,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<IngredientMovement> registerAdjustment({
    required String ingredientId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  }) async {
    adjustmentCalled = true;
    lastAdjustmentQuantity = quantity;
    final exception = adjustmentException;
    if (exception != null) throw exception;
    return IngredientMovement(
      id: 'mov-1',
      organizationId: organizationId,
      locationId: locationId,
      ingredientId: ingredientId,
      type: IngredientMovementType.adjustment,
      quantity: quantity,
      reason: reason,
      createdBy: createdBy,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<IngredientMovement> registerLoss({
    required String ingredientId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  }) async {
    lossCalled = true;
    final exception = lossException;
    if (exception != null) throw exception;
    return IngredientMovement(
      id: 'mov-1',
      organizationId: organizationId,
      locationId: locationId,
      ingredientId: ingredientId,
      type: IngredientMovementType.loss,
      quantity: quantity,
      reason: reason,
      createdBy: createdBy,
      createdAt: DateTime(2026),
    );
  }
}
