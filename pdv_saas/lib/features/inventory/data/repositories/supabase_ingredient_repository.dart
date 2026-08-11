import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/quantity.dart';
import '../../domain/entities/ingredient.dart';
import '../../domain/entities/ingredient_movement.dart';
import '../../domain/entities/stock_unit.dart';
import '../../domain/repositories/ingredient_repository.dart';

/// Implementação de [IngredientRepository] sobre o Supabase. Lê estoque
/// atual da view `ingredients_with_stock` (soma de `ingredient_movements`,
/// nunca uma coluna redundante); escreve via `ingredients` (catálogo) e
/// `ingredient_movements` (estoque).
final class SupabaseIngredientRepository implements IngredientRepository {
  const SupabaseIngredientRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Ingredient>> listIngredients({
    required String organizationId,
    required String locationId,
  }) => _run(() async {
    final rows = await _client
        .from('ingredients_with_stock')
        .select()
        .eq('organization_id', organizationId)
        .eq('location_id', locationId)
        .order('name');
    return rows.map(_toIngredient).toList();
  });

  @override
  Future<Ingredient> createIngredient({
    required String organizationId,
    required String locationId,
    required String name,
    required StockUnit unit,
  }) => _run(() async {
    final row = await _client
        .from('ingredients')
        .insert({
          'organization_id': organizationId,
          'location_id': locationId,
          'name': name,
          'unit_of_measure': unit.toDb(),
        })
        .select()
        .single();
    return _toIngredient({...row, 'current_quantity': 0});
  });

  @override
  Future<Ingredient> updateIngredient({
    required String id,
    required String name,
    required StockUnit unit,
  }) => _run(() async {
    await _client
        .from('ingredients')
        .update({'name': name, 'unit_of_measure': unit.toDb()})
        .eq('id', id);
    return _fetchWithStock(id);
  });

  @override
  Future<Ingredient> setIngredientActive({
    required String id,
    required bool active,
  }) => _run(() async {
    await _client.from('ingredients').update({'active': active}).eq('id', id);
    return _fetchWithStock(id);
  });

  @override
  Future<List<IngredientMovement>> listMovements({
    required String ingredientId,
  }) => _run(() async {
    final rows = await _client
        .from('ingredient_movements')
        .select()
        .eq('ingredient_id', ingredientId)
        .order('created_at', ascending: false);
    return rows.map(_toMovement).toList();
  });

  @override
  Future<IngredientMovement> registerPurchase({
    required String ingredientId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
  }) => _insertMovement(
    ingredientId: ingredientId,
    organizationId: organizationId,
    locationId: locationId,
    createdBy: createdBy,
    type: IngredientMovementType.purchase,
    quantity: quantity,
  );

  @override
  Future<IngredientMovement> registerAdjustment({
    required String ingredientId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  }) => _insertMovement(
    ingredientId: ingredientId,
    organizationId: organizationId,
    locationId: locationId,
    createdBy: createdBy,
    type: IngredientMovementType.adjustment,
    quantity: quantity,
    reason: reason,
  );

  @override
  Future<IngredientMovement> registerLoss({
    required String ingredientId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  }) => _insertMovement(
    ingredientId: ingredientId,
    organizationId: organizationId,
    locationId: locationId,
    createdBy: createdBy,
    type: IngredientMovementType.loss,
    quantity: quantity.negated,
    reason: reason,
  );

  Future<IngredientMovement> _insertMovement({
    required String ingredientId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required IngredientMovementType type,
    required Quantity quantity,
    String? reason,
  }) => _run(() async {
    final row = await _client
        .from('ingredient_movements')
        .insert({
          'organization_id': organizationId,
          'location_id': locationId,
          'ingredient_id': ingredientId,
          'type': type.toDb(),
          'quantity': quantity.toPostgresNumeric(),
          'reason': reason,
          'created_by': createdBy,
        })
        .select()
        .single();
    return _toMovement(row);
  });

  Future<Ingredient> _fetchWithStock(String id) async {
    final row = await _client
        .from('ingredients_with_stock')
        .select()
        .eq('id', id)
        .single();
    return _toIngredient(row);
  }

  Ingredient _toIngredient(Map<String, dynamic> row) {
    return Ingredient(
      id: row['id'] as String,
      organizationId: row['organization_id'] as String,
      locationId: row['location_id'] as String,
      name: row['name'] as String,
      unit: StockUnit.fromDb(row['unit_of_measure'] as String),
      currentQuantity: Quantity.fromDecimal(row['current_quantity'] as num),
      active: row['active'] as bool,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  IngredientMovement _toMovement(Map<String, dynamic> row) {
    return IngredientMovement(
      id: row['id'] as String,
      organizationId: row['organization_id'] as String,
      locationId: row['location_id'] as String,
      ingredientId: row['ingredient_id'] as String,
      type: IngredientMovementType.fromDb(row['type'] as String),
      quantity: Quantity.fromDecimal(row['quantity'] as num),
      reason: row['reason'] as String?,
      createdBy: row['created_by'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } on SocketException catch (e) {
      throw NetworkException(
        'Falha de conexão. Verifique sua internet e tente novamente.',
        e,
      );
    } catch (e) {
      throw UnknownException('Ocorreu um erro inesperado.', e);
    }
  }

  AppException _mapPostgrestException(PostgrestException e) {
    switch (e.code) {
      case '23505':
        return ValidationException(
          'Já existe um ingrediente com esse nome.',
          cause: e,
        );
      case '23514':
        return ValidationException('Preencha o motivo.', cause: e);
      case 'PGRST116':
      case '42501':
        return const PermissionException();
      default:
        return ServerException(e.message, e);
    }
  }
}
