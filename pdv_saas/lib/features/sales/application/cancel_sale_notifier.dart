import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../auth/application/auth_notifier.dart';
import '../../organization/application/organization_membership_notifier.dart';
import '../../organization/domain/entities/organization_membership.dart';
import '../domain/entities/sale.dart';
import 'sale_history_notifier.dart';
import 'sales_authorization.dart';
import 'sales_providers.dart';

/// Cancela uma venda via RPC `cancel_sale`. A checagem de autorização aqui é
/// só conveniência de UI — a autoridade real está na função no banco
/// (CLAUDE.md seção 7).
final cancelSaleNotifierProvider =
    NotifierProvider.autoDispose<CancelSaleNotifier, AsyncValue<void>>(
      CancelSaleNotifier.new,
    );

class CancelSaleNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({required Sale sale, required String reason}) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.salesCancel)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }
    final membership = ref.read(organizationMembershipNotifierProvider).value;
    final userId = ref.read(authNotifierProvider).value?.userId;
    if (membership == null || userId == null) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }
    if (!canCancelSale(
      isOwner: membership.role == OrgRole.owner,
      currentUserId: userId,
      saleCreatedBy: sale.createdBy,
    )) {
      state = AsyncError(
        const PermissionException(
          'Você não tem permissão para cancelar esta venda.',
        ),
        StackTrace.current,
      );
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(salesRepositoryProvider)
          .cancelSale(saleId: sale.id, reason: reason),
    );
    if (!state.hasError) {
      ref.invalidate(saleHistoryNotifierProvider);
    }
  }
}
