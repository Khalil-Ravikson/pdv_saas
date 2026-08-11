import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/quantity.dart';
import '../../domain/entities/preparation.dart';
import '../../domain/entities/preparation_ingredient.dart';
import '../../domain/entities/preparation_movement.dart';
import '../../domain/entities/stock_unit.dart';
import '../../domain/repositories/preparation_repository.dart';

/// Implementação de [PreparationRepository] sobre o Supabase. Lê estoque
/// atual da view `preparations_with_stock`; produção de lote passa pela
/// função `produce_preparation_batch` (SECURITY DEFINER — CLAUDE.md
/// seção 7, cálculo servidor-autoritativo).
final class SupabasePreparationRepository implements PreparationRepository {
  const SupabasePreparationRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Preparation>> listPreparations({
    required String organizationId,
    required String locationId,
  }) => _run(() async {
    final rows = await _client
        .from('preparations_with_stock')
        .select()
        .eq('organization_id', organizationId)
        .eq('location_id', locationId)
        .order('name');
    return rows.map(_toPreparation).toList();
  });

  @override
  Future<Preparation> createPreparation({
    required String organizationId,
    required String locationId,
    required String name,
    required StockUnit unit,
  }) => _run(() async {
    final row = await _client
        .from('preparations')
        .insert({
          'organization_id': organizationId,
          'location_id': locationId,
          'name': name,
          'unit_of_measure': unit.toDb(),
        })
        .select()
        .single();
    return _toPreparation({...row, 'current_quantity': 0});
  });

  @override
  Future<Preparation> updatePreparation({
    required String id,
    required String name,
    required StockUnit unit,
  }) => _run(() async {
    await _client
        .from('preparations')
        .update({'name': name, 'unit_of_measure': unit.toDb()})
        .eq('id', id);
    return _fetchWithStock(id);
  });

  @override
  Future<Preparation> setPreparationActive({
    required String id,
    required bool active,
  }) => _run(() async {
    await _client.from('preparations').update({'active': active}).eq('id', id);
    return _fetchWithStock(id);
  });

  @override
  Future<List<PreparationMovement>> listMovements({
    required String preparationId,
  }) => _run(() async {
    final rows = await _client
        .from('preparation_movements')
        .select()
        .eq('preparation_id', preparationId)
        .order('created_at', ascending: false);
    return rows.map(_toMovement).toList();
  });

  @override
  Future<List<PreparationIngredient>> getRecipe({
    required String preparationId,
  }) => _run(() async {
    final rows = await _client
        .from('preparation_ingredients')
        .select()
        .eq('preparation_id', preparationId);
    return rows.map(_toRecipeItem).toList();
  });

  @override
  Future<void> setRecipe({
    required String preparationId,
    required String organizationId,
    required List<PreparationIngredientInput> items,
  }) => _run(() async {
    await _client
        .from('preparation_ingredients')
        .delete()
        .eq('preparation_id', preparationId);
    if (items.isEmpty) return;
    await _client.from('preparation_ingredients').insert([
      for (final item in items)
        {
          'organization_id': organizationId,
          'preparation_id': preparationId,
          'ingredient_id': item.ingredientId,
          'quantity_per_unit': item.quantityPerUnit.toPostgresNumeric(),
        },
    ]);
  });

  @override
  Future<Preparation> produceBatch({
    required String preparationId,
    required Quantity quantityProduced,
  }) => _run(() async {
    final response = await _client.rpc<List<Map<String, dynamic>>>(
      'produce_preparation_batch',
      params: {
        'p_preparation_id': preparationId,
        'p_quantity_produced': quantityProduced.toPostgresNumeric(),
      },
    );
    return _toPreparation(response.first);
  });

  @override
  Future<PreparationMovement> registerAdjustment({
    required String preparationId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  }) => _insertMovement(
    preparationId: preparationId,
    organizationId: organizationId,
    locationId: locationId,
    createdBy: createdBy,
    type: PreparationMovementType.adjustment,
    quantity: quantity,
    reason: reason,
  );

  @override
  Future<PreparationMovement> registerLoss({
    required String preparationId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  }) => _insertMovement(
    preparationId: preparationId,
    organizationId: organizationId,
    locationId: locationId,
    createdBy: createdBy,
    type: PreparationMovementType.loss,
    quantity: quantity.negated,
    reason: reason,
  );

  Future<PreparationMovement> _insertMovement({
    required String preparationId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required PreparationMovementType type,
    required Quantity quantity,
    String? reason,
  }) => _run(() async {
    final row = await _client
        .from('preparation_movements')
        .insert({
          'organization_id': organizationId,
          'location_id': locationId,
          'preparation_id': preparationId,
          'type': type.toDb(),
          'quantity': quantity.toPostgresNumeric(),
          'reason': reason,
          'created_by': createdBy,
        })
        .select()
        .single();
    return _toMovement(row);
  });

  Future<Preparation> _fetchWithStock(String id) async {
    final row = await _client
        .from('preparations_with_stock')
        .select()
        .eq('id', id)
        .single();
    return _toPreparation(row);
  }

  Preparation _toPreparation(Map<String, dynamic> row) {
    return Preparation(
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

  PreparationIngredient _toRecipeItem(Map<String, dynamic> row) {
    return PreparationIngredient(
      id: row['id'] as String,
      preparationId: row['preparation_id'] as String,
      ingredientId: row['ingredient_id'] as String,
      quantityPerUnit: Quantity.fromDecimal(row['quantity_per_unit'] as num),
    );
  }

  PreparationMovement _toMovement(Map<String, dynamic> row) {
    return PreparationMovement(
      id: row['id'] as String,
      organizationId: row['organization_id'] as String,
      locationId: row['location_id'] as String,
      preparationId: row['preparation_id'] as String,
      type: PreparationMovementType.fromDb(row['type'] as String),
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
      case 'PDV09':
        return PermissionException('Sessão inválida. Faça login novamente.', e);
      case 'PDV10':
        return NotFoundException('Preparação não encontrada.', e);
      case 'PDV11':
        return const PermissionException(
          'Você não tem permissão para produzir esta preparação.',
        );
      case 'PDV12':
        return ValidationException(
          'Informe uma quantidade produzida válida.',
          cause: e,
        );
      case '23505':
        return ValidationException(
          'Já existe uma preparação com esse nome.',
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
