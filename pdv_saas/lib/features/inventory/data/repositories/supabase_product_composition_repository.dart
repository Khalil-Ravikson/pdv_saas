import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/quantity.dart';
import '../../domain/entities/product_composition.dart';
import '../../domain/repositories/product_composition_repository.dart';

/// Implementação de [ProductCompositionRepository] sobre o Supabase.
final class SupabaseProductCompositionRepository
    implements ProductCompositionRepository {
  const SupabaseProductCompositionRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<ProductComposition>> getComposition({
    required String productId,
  }) => _run(() async {
    final rows = await _client
        .from('product_compositions')
        .select()
        .eq('product_id', productId);
    return rows.map(_toComposition).toList();
  });

  @override
  Future<void> setComposition({
    required String productId,
    required String organizationId,
    required List<ProductCompositionInput> items,
  }) => _run(() async {
    await _client
        .from('product_compositions')
        .delete()
        .eq('product_id', productId);
    if (items.isEmpty) return;
    await _client.from('product_compositions').insert([
      for (final item in items)
        {
          'organization_id': organizationId,
          'product_id': productId,
          'ingredient_id': item.ingredientId,
          'preparation_id': item.preparationId,
          'quantity_per_unit': item.quantityPerUnit.toPostgresNumeric(),
        },
    ]);
  });

  ProductComposition _toComposition(Map<String, dynamic> row) {
    return ProductComposition(
      id: row['id'] as String,
      productId: row['product_id'] as String,
      ingredientId: row['ingredient_id'] as String?,
      preparationId: row['preparation_id'] as String?,
      quantityPerUnit: Quantity.fromDecimal(row['quantity_per_unit'] as num),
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
      case 'PGRST116':
      case '42501':
        return const PermissionException();
      default:
        return ServerException(e.message, e);
    }
  }
}
