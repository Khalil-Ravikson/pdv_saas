import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/money.dart';
import '../application/open_cash_register_form_notifier.dart';
import 'validators/cash_form_validators.dart';

class OpenCashRegisterPage extends ConsumerStatefulWidget {
  const OpenCashRegisterPage({super.key});

  @override
  ConsumerState<OpenCashRegisterPage> createState() =>
      _OpenCashRegisterPageState();
}

class _OpenCashRegisterPageState extends ConsumerState<OpenCashRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _balanceController = TextEditingController(text: '0,00');

  @override
  void dispose() {
    _balanceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final balance = Money.tryParse(_balanceController.text)!;
    ref
        .read(openCashRegisterFormNotifierProvider.notifier)
        .submit(openingBalance: balance);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(openCashRegisterFormNotifierProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      } else if (previous?.isLoading == true && next.hasValue) {
        context.pop();
      }
    });

    final isSubmitting = ref.watch(
      openCashRegisterFormNotifierProvider.select((state) => state.isLoading),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Abrir caixa')),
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
                    controller: _balanceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Valor de abertura',
                      prefixText: 'R\$ ',
                    ),
                    validator: validateNonNegativeMoney,
                    enabled: !isSubmitting,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: isSubmitting ? null : _submit,
                    child: Text(isSubmitting ? 'Abrindo...' : 'Abrir caixa'),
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
