import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/cash_movement.dart';
import '../../domain/entities/cash_register.dart';
import '../../domain/repositories/cash_register_repository.dart';

/// Implementação de [CashRegisterRepository] sobre o Supabase. Traduz
/// `PostgrestException`/erros de rede para as exceções tipadas de
/// `core/errors` — `presentation` nunca vê um erro cru do SDK.
final class SupabaseCashRegisterRepository implements CashRegisterRepository {
  const SupabaseCashRegisterRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<CashRegister?> fetchOpenRegister({
    required String organizationId,
    required String locationId,
  }) => _run(() async {
    final row = await _client
        .from('cash_registers')
        .select()
        .eq('organization_id', organizationId)
        .eq('location_id', locationId)
        .eq('status', 'open')
        .maybeSingle();
    if (row == null) return null;
    return _toCashRegister(row);
  });

  @override
  Future<List<CashMovement>> listMovements({required String cashRegisterId}) =>
      _run(() async {
        final rows = await _client
            .from('cash_movements')
            .select()
            .eq('cash_register_id', cashRegisterId)
            .order('created_at', ascending: false);
        return rows.map(_toCashMovement).toList();
      });

  @override
  Future<CashRegister> openRegister({
    required String organizationId,
    required String locationId,
    required String openedBy,
    required Money openingBalance,
  }) => _run(() async {
    final row = await _client
        .from('cash_registers')
        .insert({
          'organization_id': organizationId,
          'location_id': locationId,
          'opened_by': openedBy,
          'opening_balance': openingBalance.toPostgresNumeric(),
          'status': 'open',
        })
        .select()
        .single();
    return _toCashRegister(row);
  });

  @override
  Future<CashMovement> addWithdrawal({
    required String cashRegisterId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Money amount,
    required String reason,
  }) => _run(() async {
    final row = await _client
        .from('cash_movements')
        .insert({
          'organization_id': organizationId,
          'location_id': locationId,
          'cash_register_id': cashRegisterId,
          'type': 'withdrawal',
          'amount': amount.negated.toPostgresNumeric(),
          'reason': reason,
          'created_by': createdBy,
        })
        .select()
        .single();
    return _toCashMovement(row);
  });

  @override
  Future<CashMovement> addSupply({
    required String cashRegisterId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Money amount,
    required String reason,
  }) => _run(() async {
    final row = await _client
        .from('cash_movements')
        .insert({
          'organization_id': organizationId,
          'location_id': locationId,
          'cash_register_id': cashRegisterId,
          'type': 'supply',
          'amount': amount.toPostgresNumeric(),
          'reason': reason,
          'created_by': createdBy,
        })
        .select()
        .single();
    return _toCashMovement(row);
  });

  @override
  Future<CashRegister> closeRegister({
    required String cashRegisterId,
    required Money actualBalance,
  }) => _run(() async {
    final response = await _client.rpc<List<Map<String, dynamic>>>(
      'close_cash_register',
      params: {
        'p_cash_register_id': cashRegisterId,
        'p_actual_balance': actualBalance.toPostgresNumeric(),
      },
    );
    return _toCashRegister(response.first);
  });

  CashRegister _toCashRegister(Map<String, dynamic> row) {
    return CashRegister(
      id: row['id'] as String,
      organizationId: row['organization_id'] as String,
      locationId: row['location_id'] as String,
      openedBy: row['opened_by'] as String,
      openingBalance: Money.fromDecimal(row['opening_balance'] as num),
      status: CashRegisterStatus.fromDb(row['status'] as String),
      openedAt: DateTime.parse(row['opened_at'] as String),
      closedBy: row['closed_by'] as String?,
      closedAt: row['closed_at'] == null
          ? null
          : DateTime.parse(row['closed_at'] as String),
      expectedBalance: row['expected_balance'] == null
          ? null
          : Money.fromDecimal(row['expected_balance'] as num),
      actualBalance: row['actual_balance'] == null
          ? null
          : Money.fromDecimal(row['actual_balance'] as num),
      difference: row['difference'] == null
          ? null
          : Money.fromDecimal(row['difference'] as num),
    );
  }

  CashMovement _toCashMovement(Map<String, dynamic> row) {
    return CashMovement(
      id: row['id'] as String,
      organizationId: row['organization_id'] as String,
      locationId: row['location_id'] as String,
      cashRegisterId: row['cash_register_id'] as String,
      type: CashMovementType.fromDb(row['type'] as String),
      amount: Money.fromDecimal(row['amount'] as num),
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
      case 'PDV04':
        return PermissionException('Sessão inválida. Faça login novamente.', e);
      case 'PDV05':
        return NotFoundException('Caixa não encontrado.', e);
      case 'PDV06':
        return ValidationException('Este caixa já está fechado.', cause: e);
      case 'PDV07':
        return const PermissionException(
          'Você não tem permissão para fechar este caixa.',
        );
      case 'PDV08':
        return ValidationException(
          'Informe um valor de fechamento válido.',
          cause: e,
        );
      case '23505':
        return ValidationException(
          'Já existe um caixa aberto nesta unidade.',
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
