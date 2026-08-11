import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/money.dart';
import '../application/cart_notifier.dart';
import '../application/complete_sale_notifier.dart';
import '../domain/entities/payment.dart';
import 'validators/sales_form_validators.dart';

/// Tela de checkout: desconto, formas de pagamento e confirmação. Total
/// final é sempre recalculado e validado pelo servidor (RPC `complete_sale`)
/// — os valores aqui são só para conferência do operador antes de enviar.
class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final _discountFormKey = GlobalKey<FormState>();
  final _discountController = TextEditingController();
  final _paymentFormKey = GlobalKey<FormState>();
  final _paymentAmountController = TextEditingController();
  PaymentMethod _paymentMethod = PaymentMethod.cash;

  @override
  void dispose() {
    _discountController.dispose();
    _paymentAmountController.dispose();
    super.dispose();
  }

  void _applyDiscount() {
    if (!(_discountFormKey.currentState?.validate() ?? false)) return;
    final text = _discountController.text.trim();
    final money = text.isEmpty ? Money.zero : Money.tryParse(text);
    if (money == null) return;
    ref.read(cartNotifierProvider.notifier).setDiscount(money);
  }

  void _addPayment() {
    if (!(_paymentFormKey.currentState?.validate() ?? false)) return;
    final money = Money.tryParse(_paymentAmountController.text);
    if (money == null) return;
    ref.read(cartNotifierProvider.notifier).addPayment(_paymentMethod, money);
    _paymentAmountController.clear();
  }

  Future<void> _confirm() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar venda'),
        content: const Text(
          'O valor final é calculado pelo sistema ao confirmar. Deseja '
          'continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!mounted) return;
    await ref.read(completeSaleNotifierProvider.notifier).submit();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(completeSaleNotifierProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      }
      if (next.value != null) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Venda concluída.')));
      }
    });

    final cart = ref.watch(cartNotifierProvider);
    final completeState = ref.watch(completeSaleNotifierProvider);
    final isSubmitting = completeState.isLoading;
    final checker = ref.watch(permissionCheckerProvider);
    final canApplyDiscount = checker.can(Permission.salesApplyDiscount);
    final remaining = cart.total - cart.paidAmount;
    final canConfirm =
        !isSubmitting && cart.lines.isNotEmpty && cart.paidAmount.cents > 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Pagamento')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Subtotal: ${cart.subtotal.format()}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            if (canApplyDiscount) ...[
              Form(
                key: _discountFormKey,
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _discountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Desconto',
                          prefixText: 'R\$ ',
                        ),
                        validator: validateDiscountAmount,
                        enabled: !isSubmitting,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    OutlinedButton(
                      onPressed: isSubmitting ? null : _applyDiscount,
                      child: const Text('Aplicar'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Text(
              'Total (estimado): ${cart.total.format()}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Formas de pagamento',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            ...cart.payments.asMap().entries.map(
              (entry) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(_paymentLabel(entry.value.method)),
                subtitle: Text(entry.value.amount.format()),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: isSubmitting
                      ? null
                      : () => ref
                            .read(cartNotifierProvider.notifier)
                            .removePayment(entry.key),
                ),
              ),
            ),
            Form(
              key: _paymentFormKey,
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<PaymentMethod>(
                      initialValue: _paymentMethod,
                      decoration: const InputDecoration(labelText: 'Forma'),
                      items: PaymentMethod.values
                          .map(
                            (method) => DropdownMenuItem(
                              value: method,
                              child: Text(_paymentLabel(method)),
                            ),
                          )
                          .toList(),
                      onChanged: isSubmitting
                          ? null
                          : (value) {
                              if (value == null) return;
                              setState(() => _paymentMethod = value);
                            },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextFormField(
                      controller: _paymentAmountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Valor',
                        prefixText: 'R\$ ',
                      ),
                      validator: validatePaymentAmount,
                      enabled: !isSubmitting,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle),
                    onPressed: isSubmitting ? null : _addPayment,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              remaining.cents > 0
                  ? 'Falta pagar: ${remaining.format()}'
                  : 'Pago: ${cart.paidAmount.format()}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: canConfirm ? _confirm : null,
              child: Text(isSubmitting ? 'Enviando...' : 'Confirmar venda'),
            ),
          ],
        ),
      ),
    );
  }

  String _paymentLabel(PaymentMethod method) => switch (method) {
    PaymentMethod.cash => 'Dinheiro',
    PaymentMethod.card => 'Cartão',
    PaymentMethod.pix => 'Pix',
  };
}
