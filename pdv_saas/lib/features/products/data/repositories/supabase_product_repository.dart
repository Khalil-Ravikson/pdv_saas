import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

/// Implementação de [ProductRepository] sobre o Supabase. Traduz
/// `PostgrestException`/erros de rede para as exceções tipadas de
/// `core/errors` — `presentation` nunca vê um erro cru do SDK.
final class SupabaseProductRepository implements ProductRepository {
  const SupabaseProductRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Product>> listProducts({
    required String organizationId,
    required String locationId,
  }) => _run(() async {
    final rows = await _client
        .from('products')
        .select()
        .eq('organization_id', organizationId)
        .eq('location_id', locationId)
        .order('name');
    return rows.map(_toProduct).toList();
  });

  @override
  Future<Product> createProduct({
    required String organizationId,
    required String locationId,
    String? categoryId,
    required String name,
    required Money price,
    required bool stockControlled,
  }) => _run(() async {
    final row = await _client
        .from('products')
        .insert({
          'organization_id': organizationId,
          'location_id': locationId,
          'category_id': categoryId,
          'name': name,
          'price': price.toPostgresNumeric(),
          'stock_controlled': stockControlled,
        })
        .select()
        .single();
    return _toProduct(row);
  });

  @override
  Future<Product> updateProduct({
    required String id,
    String? categoryId,
    required String name,
    required Money price,
    required bool stockControlled,
  }) => _run(() async {
    final row = await _client
        .from('products')
        .update({
          'category_id': categoryId,
          'name': name,
          'price': price.toPostgresNumeric(),
          'stock_controlled': stockControlled,
        })
        .eq('id', id)
        .select()
        .single();
    return _toProduct(row);
  });

  @override
  Future<Product> setProductActive({
    required String id,
    required bool active,
  }) => _run(() async {
    final row = await _client
        .from('products')
        .update({'active': active})
        .eq('id', id)
        .select()
        .single();
    return _toProduct(row);
  });

  Product _toProduct(Map<String, dynamic> row) {
    return Product(
      id: row['id'] as String,
      organizationId: row['organization_id'] as String,
      locationId: row['location_id'] as String,
      categoryId: row['category_id'] as String?,
      name: row['name'] as String,
      price: Money.fromDecimal(row['price'] as num),
      stockControlled: row['stock_controlled'] as bool,
      active: row['active'] as bool,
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
      case 'PGRST116':
      case '42501':
        return const PermissionException();
      default:
        return ServerException(e.message, e);
    }
  }
}
