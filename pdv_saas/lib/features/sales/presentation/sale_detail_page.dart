import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../../auth/application/auth_notifier.dart';
import '../../organization/application/organization_membership_notifier.dart';
import '../../organization/domain/entities/organization_membership.dart';
import '../application/cancel_sale_notifier.dart';
import '../application/sale_detail_providers.dart';
import '../application/sales_authorization.dart';
import '../domain/entities/payment.dart';
import '../domain/entities/sale.dart';
import 'validators/sales_form_validators.dart';

/// Detalhe de uma venda: itens, pagamentos e (se autorizado) cancelamento.
/// Cancelamento é uma operação destrutiva — exige confirmação explícita e
/// motivo (CLAUDE.md seção 9/10).
class SaleDetailPage extends ConsumerWidget {
  const SaleDetailPage({super.key, required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(saleItemsProvider(sale.id));
    final paymentsAsync = ref.watch(salePaymentsProvider(sale.id));
    final checker = ref.watch(permissionCheckerProvider);
    final membership = ref.watch(organizationMembershipNotifierProvider).value;
    final userId = ref.watch(authNotifierProvider).value?.userId;
    final canCancel =
        sale.status != SaleStatus.cancelled &&
        checker.can(Permission.salesCancel) &&
        membership != null &&
        userId != null &&
        canCancelSale(
          isOwner: membership.role == OrgRole.owner,
          currentUserId: userId,
          saleCreatedBy: sale.createdBy,
        );

    ref.listen(cancelSaleNotifierProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      }
    });
    final cancelState = ref.watch(cancelSaleNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhe da venda')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            'Total: ${sale.total.format()}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text('Status: ${_statusLabel(sale.status)}'),
          if (sale.status == SaleStatus.cancelled && sale.cancelReason != null)
            Text('Motivo do cancelamento: ${sale.cancelReason}'),
          const Divider(height: AppSpacing.xl),
          Text('Itens', style: Theme.of(context).textTheme.titleMedium),
          itemsAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, stackTrace) =>
                AppErrorView(message: failureFromError(error).message),
            data: (items) => Column(
              children: [
                for (final item in items)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.productNameSnapshot),
                    subtitle: Text(
                      '${item.quantity} x ${item.unitPrice.format()}',
                    ),
                    trailing: Text(item.lineTotal.format()),
                  ),
              ],
            ),
          ),
          const Divider(height: AppSpacing.xl),
          Text('Pagamentos', style: Theme.of(context).textTheme.titleMedium),
          paymentsAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, stackTrace) =>
                AppErrorView(message: failureFromError(error).message),
            data: (payments) => Column(
              children: [
                for (final payment in payments)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_paymentMethodLabel(payment)),
                    trailing: Text(payment.amount.format()),
                  ),
              ],
            ),
          ),
          if (canCancel) ...[
            const SizedBox(height: AppSpacing.xl),
            FilledButton.tonal(
              onPressed: cancelState.isLoading
                  ? null
                  : () => _confirmCancel(context, ref),
              child: Text(
                cancelState.isLoading ? 'Cancelando...' : 'Cancelar venda',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancelar venda'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: reasonController,
            decoration: const InputDecoration(labelText: 'Motivo'),
            validator: validateCancelReason,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              Navigator.of(dialogContext).pop(true);
            },
            child: const Text('Confirmar cancelamento'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref
        .read(cancelSaleNotifierProvider.notifier)
        .submit(sale: sale, reason: reasonController.text.trim());
  }

  String _statusLabel(SaleStatus status) => switch (status) {
    SaleStatus.draft => 'Rascunho',
    SaleStatus.completed => 'Concluída',
    SaleStatus.cancelled => 'Cancelada',
    SaleStatus.pendingSync => 'Pendente de sincronização',
  };

  String _paymentMethodLabel(Payment payment) => switch (payment.method) {
    PaymentMethod.cash => 'Dinheiro',
    PaymentMethod.card => 'Cartão',
    PaymentMethod.pix => 'Pix',
  };
}
