import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

/// Implementação de [CategoryRepository] sobre o Supabase. Traduz
/// `PostgrestException`/erros de rede para as exceções tipadas de
/// `core/errors` — `presentation` nunca vê um erro cru do SDK.
final class SupabaseCategoryRepository implements CategoryRepository {
  const SupabaseCategoryRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Category>> listCategories({required String organizationId}) =>
      _run(() async {
        final rows = await _client
            .from('categories')
            .select()
            .eq('organization_id', organizationId)
            .order('name');
        return rows.map(_toCategory).toList();
      });

  @override
  Future<Category> createCategory({
    required String organizationId,
    required String name,
  }) => _run(() async {
    final row = await _client
        .from('categories')
        .insert({'organization_id': organizationId, 'name': name})
        .select()
        .single();
    return _toCategory(row);
  });

  @override
  Future<Category> updateCategory({required String id, required String name}) =>
      _run(() async {
        final row = await _client
            .from('categories')
            .update({'name': name})
            .eq('id', id)
            .select()
            .single();
        return _toCategory(row);
      });

  @override
  Future<Category> setCategoryActive({
    required String id,
    required bool active,
  }) => _run(() async {
    final row = await _client
        .from('categories')
        .update({'active': active})
        .eq('id', id)
        .select()
        .single();
    return _toCategory(row);
  });

  Category _toCategory(Map<String, dynamic> row) {
    return Category(
      id: row['id'] as String,
      organizationId: row['organization_id'] as String,
      name: row['name'] as String,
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
      case '23505':
        return ValidationException(
          'Já existe uma categoria com esse nome.',
          cause: e,
        );
      case 'PGRST116':
      case '42501':
        return const PermissionException();
      default:
        return ServerException(e.message, e);
    }
  }
}
