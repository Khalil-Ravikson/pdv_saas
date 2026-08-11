import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/quantity.dart';
import 'package:pdv_saas/features/inventory/domain/entities/preparation.dart';
import 'package:pdv_saas/features/inventory/domain/entities/preparation_ingredient.dart';
import 'package:pdv_saas/features/inventory/domain/entities/preparation_movement.dart';
import 'package:pdv_saas/features/inventory/domain/entities/stock_unit.dart';
import 'package:pdv_saas/features/inventory/domain/repositories/preparation_repository.dart';

/// Fake de [PreparationRepository] para testes — sem rede.
class FakePreparationRepository implements PreparationRepository {
  List<Preparation> preparationsToReturn = const [];
  List<PreparationIngredient> recipeToReturn = const [];
  AppException? createException;
  AppException? produceBatchException;
  AppException? adjustmentException;
  AppException? lossException;
  bool createCalled = false;
  bool updateCalled = false;
  bool setActiveCalled = false;
  bool produceBatchCalled = false;
  bool setRecipeCalled = false;
  bool adjustmentCalled = false;
  bool lossCalled = false;
  Quantity? lastProducedQuantity;

  @override
  Future<List<Preparation>> listPreparations({
    required String organizationId,
    required String locationId,
  }) async => preparationsToReturn;

  @override
  Future<Preparation> createPreparation({
    required String organizationId,
    required String locationId,
    required String name,
    required StockUnit unit,
  }) async {
    createCalled = true;
    final exception = createException;
    if (exception != null) throw exception;
    return Preparation(
      id: 'prep-1',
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
  Future<Preparation> updatePreparation({
    required String id,
    required String name,
    required StockUnit unit,
  }) async {
    updateCalled = true;
    return Preparation(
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
  Future<Preparation> setPreparationActive({
    required String id,
    required bool active,
  }) async {
    setActiveCalled = true;
    return Preparation(
      id: id,
      organizationId: 'org-1',
      locationId: 'loc-1',
      name: 'Preparação',
      unit: StockUnit.gram,
      currentQuantity: Quantity.zero,
      active: active,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<List<PreparationMovement>> listMovements({
    required String preparationId,
  }) async => const [];

  @override
  Future<List<PreparationIngredient>> getRecipe({
    required String preparationId,
  }) async => recipeToReturn;

  @override
  Future<void> setRecipe({
    required String preparationId,
    required String organizationId,
    required List<PreparationIngredientInput> items,
  }) async {
    setRecipeCalled = true;
    recipeToReturn = [
      for (final item in items)
        PreparationIngredient(
          id: 'recipe-item',
          preparationId: preparationId,
          ingredientId: item.ingredientId,
          quantityPerUnit: item.quantityPerUnit,
        ),
    ];
  }

  @override
  Future<Preparation> produceBatch({
    required String preparationId,
    required Quantity quantityProduced,
  }) async {
    produceBatchCalled = true;
    lastProducedQuantity = quantityProduced;
    final exception = produceBatchException;
    if (exception != null) throw exception;
    return Preparation(
      id: preparationId,
      organizationId: 'org-1',
      locationId: 'loc-1',
      name: 'Preparação',
      unit: StockUnit.gram,
      currentQuantity: quantityProduced,
      active: true,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<PreparationMovement> registerAdjustment({
    required String preparationId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  }) async {
    adjustmentCalled = true;
    final exception = adjustmentException;
    if (exception != null) throw exception;
    return PreparationMovement(
      id: 'mov-1',
      organizationId: organizationId,
      locationId: locationId,
      preparationId: preparationId,
      type: PreparationMovementType.adjustment,
      quantity: quantity,
      reason: reason,
      createdBy: createdBy,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<PreparationMovement> registerLoss({
    required String preparationId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  }) async {
    lossCalled = true;
    final exception = lossException;
    if (exception != null) throw exception;
    return PreparationMovement(
      id: 'mov-1',
      organizationId: organizationId,
      locationId: locationId,
      preparationId: preparationId,
      type: PreparationMovementType.loss,
      quantity: quantity,
      reason: reason,
      createdBy: createdBy,
      createdAt: DateTime(2026),
    );
  }
}
