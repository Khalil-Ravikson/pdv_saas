import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/cash_register/domain/entities/cash_movement.dart';
import 'package:pdv_saas/features/cash_register/domain/entities/cash_register.dart';
import 'package:pdv_saas/features/cash_register/domain/repositories/cash_register_repository.dart';

/// Fake de [CashRegisterRepository] para testes — sem rede. Flags `*Called`
/// permitem verificar que o repository não foi chamado quando a permissão
/// deveria ter bloqueado a operação antes disso.
class FakeCashRegisterRepository implements CashRegisterRepository {
  CashRegister? openRegisterToReturn;
  List<CashMovement> movementsToReturn = const [];
  AppException? openException;
  AppException? withdrawException;
  AppException? supplyException;
  AppException? closeException;
  bool openCalled = false;
  bool addWithdrawalCalled = false;
  bool addSupplyCalled = false;
  bool closeCalled = false;
  Money? lastClosedActualBalance;

  @override
  Future<CashRegister?> fetchOpenRegister({
    required String organizationId,
    required String locationId,
  }) async => openRegisterToReturn;

  @override
  Future<List<CashMovement>> listMovements({
    required String cashRegisterId,
  }) async => movementsToReturn;

  @override
  Future<CashRegister> openRegister({
    required String organizationId,
    required String locationId,
    required String openedBy,
    required Money openingBalance,
  }) async {
    openCalled = true;
    final exception = openException;
    if (exception != null) throw exception;
    final register = CashRegister(
      id: 'register-1',
      organizationId: organizationId,
      locationId: locationId,
      openedBy: openedBy,
      openingBalance: openingBalance,
      status: CashRegisterStatus.open,
      openedAt: DateTime(2026),
    );
    openRegisterToReturn = register;
    return register;
  }

  @override
  Future<CashMovement> addWithdrawal({
    required String cashRegisterId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Money amount,
    required String reason,
  }) async {
    addWithdrawalCalled = true;
    final exception = withdrawException;
    if (exception != null) throw exception;
    return CashMovement(
      id: 'movement-1',
      organizationId: organizationId,
      locationId: locationId,
      cashRegisterId: cashRegisterId,
      type: CashMovementType.withdrawal,
      amount: amount.negated,
      reason: reason,
      createdBy: createdBy,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<CashMovement> addSupply({
    required String cashRegisterId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Money amount,
    required String reason,
  }) async {
    addSupplyCalled = true;
    final exception = supplyException;
    if (exception != null) throw exception;
    return CashMovement(
      id: 'movement-1',
      organizationId: organizationId,
      locationId: locationId,
      cashRegisterId: cashRegisterId,
      type: CashMovementType.supply,
      amount: amount,
      reason: reason,
      createdBy: createdBy,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<CashRegister> closeRegister({
    required String cashRegisterId,
    required Money actualBalance,
  }) async {
    closeCalled = true;
    lastClosedActualBalance = actualBalance;
    final exception = closeException;
    if (exception != null) throw exception;
    final base = openRegisterToReturn;
    final closed = CashRegister(
      id: cashRegisterId,
      organizationId: base?.organizationId ?? 'org-1',
      locationId: base?.locationId ?? 'loc-1',
      openedBy: base?.openedBy ?? 'u1',
      openingBalance: base?.openingBalance ?? Money.zero,
      status: CashRegisterStatus.closed,
      openedAt: base?.openedAt ?? DateTime(2026),
      closedBy: 'u1',
      closedAt: DateTime(2026),
      expectedBalance: base?.openingBalance ?? Money.zero,
      actualBalance: actualBalance,
      difference: Money.fromCents(
        actualBalance.cents - (base?.openingBalance.cents ?? 0),
      ),
    );
    openRegisterToReturn = null;
    return closed;
  }
}
