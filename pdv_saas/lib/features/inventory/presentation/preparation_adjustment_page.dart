import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/quantity.dart';
import '../application/preparation_adjustment_notifier.dart';
import '../domain/entities/preparation.dart';
import 'validators/inventory_form_validators.dart';

class PreparationAdjustmentPage extends ConsumerStatefulWidget {
  const PreparationAdjustmentPage({super.key, required this.preparation});

  final Preparation preparation;

  @override
  ConsumerState<PreparationAdjustmentPage> createState() =>
      _PreparationAdjustmentPageState();
}

class _PreparationAdjustmentPageState
    extends ConsumerState<PreparationAdjustmentPage> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();
  bool _isLoss = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final quantity = Quantity.tryParse(_quantityController.text)!;
    ref
        .read(preparationAdjustmentNotifierProvider.notifier)
        .submit(
          preparationId: widget.preparation.id,
          quantity: quantity,
          reason: _reasonController.text.trim(),
          isLoss: _isLoss,
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(preparationAdjustmentNotifierProvider, (previous, next) {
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
      preparationAdjustmentNotifierProvider.select((state) => state.isLoading),
    );

    return Scaffold(
      appBar: AppBar(title: Text('Ajuste: ${widget.preparation.name}')),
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
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('É uma perda?'),
                    subtitle: const Text(
                      'Desligado: correção (pode ser pra mais ou menos). '
                      'Ligado: perda/quebra.',
                    ),
                    value: _isLoss,
                    onChanged: isSubmitting
                        ? null
                        : (value) => setState(() => _isLoss = value),
                  ),
                  TextFormField(
                    controller: _quantityController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: InputDecoration(
                      labelText: _isLoss
                          ? 'Quantidade perdida'
                          : 'Ajuste (+ ou -)',
                      suffixText: widget.preparation.unit.label,
                    ),
                    validator: _isLoss
                        ? validatePositiveQuantity
                        : validateNonZeroQuantity,
                    enabled: !isSubmitting,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _reasonController,
                    decoration: const InputDecoration(labelText: 'Motivo'),
                    validator: validateStockReason,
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
