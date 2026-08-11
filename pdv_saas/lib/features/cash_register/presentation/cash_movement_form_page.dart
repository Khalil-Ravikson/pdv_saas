import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/money.dart';
import '../application/cash_supply_form_notifier.dart';
import '../application/cash_withdrawal_form_notifier.dart';
import '../domain/entities/cash_movement.dart';
import 'validators/cash_form_validators.dart';

/// Form único para sangria (`CashMovementType.withdrawal`) e suprimento
/// (`CashMovementType.supply`). Só sangria exige diálogo de confirmação
/// (CLAUDE.md seção 10 lista "sangria" explicitamente, não suprimento).
class CashMovementFormPage extends ConsumerStatefulWidget {
  const CashMovementFormPage({super.key, required this.type});

  final CashMovementType type;

  @override
  ConsumerState<CashMovementFormPage> createState() =>
      _CashMovementFormPageState();
}

class _CashMovementFormPageState extends ConsumerState<CashMovementFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();

  bool get _isWithdrawal => widget.type == CashMovementType.withdrawal;

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = Money.tryParse(_amountController.text)!;
    final reason = _reasonController.text.trim();

    if (_isWithdrawal) {
      final confirmed = await _confirmWithdrawal(
        amount: amount,
        reason: reason,
      );
      if (confirmed != true) return;
    }

    if (!mounted) return;
    if (_isWithdrawal) {
      await ref
          .read(cashWithdrawalFormNotifierProvider.notifier)
          .submit(amount: amount, reason: reason);
    } else {
      await ref
          .read(cashSupplyFormNotifierProvider.notifier)
          .submit(amount: amount, reason: reason);
    }
  }

  Future<bool?> _confirmWithdrawal({
    required Money amount,
    required String reason,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar sangria'),
        content: Text('Retirar ${amount.format()}?\nMotivo: $reason'),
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
  }

  @override
  Widget build(BuildContext context) {
    final provider = _isWithdrawal
        ? cashWithdrawalFormNotifierProvider
        : cashSupplyFormNotifierProvider;

    ref.listen(provider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      } else if (previous?.isLoading == true && next.hasValue) {
        context.pop();
      }
    });

    final isSubmitting = ref.watch(provider.select((state) => state.isLoading));

    return Scaffold(
      appBar: AppBar(title: Text(_isWithdrawal ? 'Sangria' : 'Suprimento')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Valor',
                      prefixText: 'R\$ ',
                    ),
                    validator: validatePositiveMoney,
                    enabled: !isSubmitting,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _reasonController,
                    decoration: const InputDecoration(labelText: 'Motivo'),
                    validator: validateCashReason,
                    enabled: !isSubmitting,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: isSubmitting ? null : _submit,
                    child: Text(isSubmitting ? 'Salvando...' : 'Confirmar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
