import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/organization_settings.dart';
import '../../domain/repositories/organization_settings_repository.dart';

/// Implementação sobre o Supabase. Se a organização ainda não tem uma linha
/// em `organization_settings`, [fetch] retorna o padrão (`max_discount_amount
/// = 0`) sem gravar nada — só [update] grava (upsert).
final class SupabaseOrganizationSettingsRepository
    implements OrganizationSettingsRepository {
  const SupabaseOrganizationSettingsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<OrganizationSettings> fetch({required String organizationId}) =>
      _run(() async {
        final row = await _client
            .from('organization_settings')
            .select()
            .eq('organization_id', organizationId)
            .maybeSingle();
        if (row == null) {
          return OrganizationSettings(
            organizationId: organizationId,
            maxDiscountAmount: Money.zero,
            updatedAt: DateTime.now().toUtc(),
          );
        }
        return _toSettings(row);
      });

  @override
  Future<OrganizationSettings> update({
    required String organizationId,
    required Money maxDiscountAmount,
    required String updatedBy,
  }) => _run(() async {
    final row = await _client
        .from('organization_settings')
        .upsert({
          'organization_id': organizationId,
          'max_discount_amount': maxDiscountAmount.toPostgresNumeric(),
          'updated_by': updatedBy,
        })
        .select()
        .single();
    return _toSettings(row);
  });

  OrganizationSettings _toSettings(Map<String, dynamic> row) {
    return OrganizationSettings(
      organizationId: row['organization_id'] as String,
      maxDiscountAmount: Money.fromDecimal(row['max_discount_amount'] as num),
      updatedAt: DateTime.parse(row['updated_at'] as String),
      updatedBy: row['updated_by'] as String?,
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
        return const PermissionException(
          'Você não tem permissão para alterar as configurações.',
        );
      case '23514':
        return ValidationException(
          'Informe um valor de desconto máximo válido.',
          cause: e,
        );
      default:
        return ServerException(e.message, e);
    }
  }
}
