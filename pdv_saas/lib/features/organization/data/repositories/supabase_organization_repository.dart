import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/organization_membership.dart';
import '../../domain/repositories/organization_repository.dart';

/// Implementação de [OrganizationRepository] sobre o Supabase. Traduz
/// `PostgrestException`/erros de rede para as exceções tipadas de
/// `core/errors` — `presentation` nunca vê um erro cru do SDK.
final class SupabaseOrganizationRepository implements OrganizationRepository {
  const SupabaseOrganizationRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<OrganizationMembership?> fetchCurrentMembership() => _run(() async {
    final row = await _client
        .from('organization_members')
        .select('organization_id, location_id, role')
        .eq('active', true)
        .maybeSingle();
    if (row == null) return null;
    return _toMembership(row);
  });

  @override
  Future<OrganizationMembership> createOrganization({required String name}) =>
      _run(() async {
        final response = await _client.rpc<List<Map<String, dynamic>>>(
          'create_organization',
          params: {'p_name': name},
        );
        final row = response.first;
        return OrganizationMembership(
          organizationId: row['organization_id'] as String,
          locationId: row['location_id'] as String,
          role: OrgRole.fromDb(row['role'] as String),
        );
      });

  OrganizationMembership _toMembership(Map<String, dynamic> row) {
    return OrganizationMembership(
      organizationId: row['organization_id'] as String,
      locationId: row['location_id'] as String,
      role: OrgRole.fromDb(row['role'] as String),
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
      case 'PDV01':
        return ValidationException(
          'Você já pertence a uma organização.',
          cause: e,
        );
      case 'PDV02':
        return ValidationException('Informe o nome da organização.', cause: e);
      case 'PDV03':
        return PermissionException('Sessão inválida. Faça login novamente.', e);
      default:
        return ServerException(e.message, e);
    }
  }
}
