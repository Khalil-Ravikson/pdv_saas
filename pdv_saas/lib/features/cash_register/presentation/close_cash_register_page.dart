import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/money.dart';
import '../application/cash_movement_list_notifier.dart';
import '../application/close_cash_register_notifier.dart';
import '../application/current_cash_register_notifier.dart';
import '../domain/entities/cash_register.dart';
import 'validators/cash_form_validators.dart';

class CloseCashRegisterPage extends ConsumerStatefulWidget {
  const CloseCashRegisterPage({super.key});

  @override
  ConsumerState<CloseCashRegisterPage> createState() =>
      _CloseCashRegisterPageState();
}

class _CloseCashRegisterPageState extends ConsumerState<CloseCashRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _actualBalanceController = TextEditingController();

  @override
  void dispose() {
    _actualBalanceController.dispose();
    super.dispose();
  }

  Future<void> _submit(Money estimatedExpected) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final actualBalance = Money.tryParse(_actualBalanceController.text)!;
    final estimatedDifference = Money.fromCents(
      actualBalance.cents - estimatedExpected.cents,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar fechamento do caixa'),
        content: Text(
          'Valor contado: ${actualBalance.format()}\n'
          'Diferença estimada: ${estimatedDifference.format()}\n\n'
          'O valor final é calculado pelo sistema ao confirmar.',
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

    await ref
        .read(closeCashRegisterNotifierProvider.notifier)
        .submit(actualBalance: actualBalance);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(closeCashRegisterNotifierProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      }
    });

    final closeState = ref.watch(closeCashRegisterNotifierProvider);
    final closedRegister = closeState.value;

    if (closedRegister != null) {
      return _ClosedResultView(register: closedRegister);
    }

    final register = ref.watch(currentCashRegisterNotifierProvider).value;
    final movements =
        ref.watch(cashMovementListNotifierProvider).value ?? const [];
    final isSubmitting = closeState.isLoading;

    final estimatedExpected = register == null
        ? Money.zero
        : Money.fromCents(
            register.openingBalance.cents +
                movements.fold<int>(0, (sum, m) => sum + m.amount.cents),
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Fechar caixa')),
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
                  Text(
                    'Saldo esperado (estimado): ${estimatedExpected.format()}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    'Valor estimado — o valor final é calculado pelo sistema '
                    'no momento do fechamento.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: _actualBalanceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Valor contado',
                      prefixText: 'R\$ ',
                    ),
                    validator: validateNonNegativeMoney,
                    enabled: !isSubmitting,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: isSubmitting
                        ? null
                        : () => _submit(estimatedExpected),
                    child: Text(isSubmitting ? 'Fechando...' : 'Fechar caixa'),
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

class _ClosedResultView extends StatelessWidget {
  const _ClosedResultView({required this.register});

  final CashRegister register;

  @override
  Widget build(BuildContext context) {
    // Um CashRegister fechado sempre tem expected/actual/difference
    // preenchidos — garantido pelo constraint cash_registers_closed_fields_chk.
    final expectedBalance = register.expectedBalance!;
    final actualBalance = register.actualBalance!;
    final difference = register.difference!;
    final hasDifference = difference.cents != 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Caixa fechado')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Saldo esperado: ${expectedBalance.format()}'),
              Text('Saldo contado: ${actualBalance.format()}'),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Diferença: ${difference.format()}',
                style: TextStyle(
                  color: hasDifference
                      ? Theme.of(context).colorScheme.error
                      : null,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => context.go('/cash-register'),
                child: const Text('Voltar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
