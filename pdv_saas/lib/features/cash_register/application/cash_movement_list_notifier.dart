import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/cash_movement.dart';
import 'cash_register_providers.dart';
import 'current_cash_register_notifier.dart';

final cashMovementListNotifierProvider =
    AsyncNotifierProvider<CashMovementListNotifier, List<CashMovement>>(
      CashMovementListNotifier.new,
    );

class CashMovementListNotifier extends AsyncNotifier<List<CashMovement>> {
  @override
  Future<List<CashMovement>> build() async {
    final register = await ref.watch(
      currentCashRegisterNotifierProvider.future,
    );
    if (register == null) return const [];
    return ref
        .read(cashRegisterRepositoryProvider)
        .listMovements(cashRegisterId: register.id);
  }
}
