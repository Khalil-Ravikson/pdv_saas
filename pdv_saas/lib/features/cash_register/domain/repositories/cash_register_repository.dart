import '../../../../core/utils/money.dart';
import '../entities/cash_movement.dart';
import '../entities/cash_register.dart';

/// Contrato de caixa. Fechamento sempre passa pelo servidor (`closeRegister`
/// chama a função `close_cash_register`) — `expected_balance` nunca é
/// calculado/confiado no client (CLAUDE.md seção 7).
abstract interface class CashRegisterRepository {
  /// Caixa aberto da unidade, se houver.
  Future<CashRegister?> fetchOpenRegister({
    required String organizationId,
    required String locationId,
  });

  /// Movimentações de um caixa, mais recentes primeiro.
  Future<List<CashMovement>> listMovements({required String cashRegisterId});

  Future<CashRegister> openRegister({
    required String organizationId,
    required String locationId,
    required String openedBy,
    required Money openingBalance,
  });

  /// [amount] é a magnitude positiva informada pelo operador; a
  /// implementação grava o valor negativo no banco.
  Future<CashMovement> addWithdrawal({
    required String cashRegisterId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Money amount,
    required String reason,
  });

  Future<CashMovement> addSupply({
    required String cashRegisterId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Money amount,
    required String reason,
  });

  /// Via RPC `close_cash_register` — retorna o caixa já fechado, com
  /// `expectedBalance`/`actualBalance`/`difference` calculados no servidor.
  Future<CashRegister> closeRegister({
    required String cashRegisterId,
    required Money actualBalance,
  });
}
