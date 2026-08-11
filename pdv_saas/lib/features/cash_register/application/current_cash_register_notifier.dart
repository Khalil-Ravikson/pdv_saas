import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../organization/application/organization_membership_notifier.dart';
import '../domain/entities/cash_register.dart';
import 'cash_register_providers.dart';

/// Caixa aberto da unidade do usuário, se houver. Encadeado via `.future`
/// (não `.value` síncrono) — ler direto o `AsyncValue` de outro
/// `AsyncNotifier` já causou um hang real na Fase 4.
final currentCashRegisterNotifierProvider =
    AsyncNotifierProvider<CurrentCashRegisterNotifier, CashRegister?>(
      CurrentCashRegisterNotifier.new,
    );

class CurrentCashRegisterNotifier extends AsyncNotifier<CashRegister?> {
  @override
  Future<CashRegister?> build() async {
    final membership = await ref.watch(
      organizationMembershipNotifierProvider.future,
    );
    if (membership == null) return null;
    return ref
        .read(cashRegisterRepositoryProvider)
        .fetchOpenRegister(
          organizationId: membership.organizationId,
          locationId: membership.locationId,
        );
  }
}
