import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/quantity.dart';
import '../application/ingredient_purchase_notifier.dart';
import '../domain/entities/ingredient.dart';
import 'validators/inventory_form_validators.dart';

class IngredientPurchasePage extends ConsumerStatefulWidget {
  const IngredientPurchasePage({super.key, required this.ingredient});

  final Ingredient ingredient;

  @override
  ConsumerState<IngredientPurchasePage> createState() =>
      _IngredientPurchasePageState();
}

class _IngredientPurchasePageState
    extends ConsumerState<IngredientPurchasePage> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final quantity = Quantity.tryParse(_quantityController.text)!;
    ref
        .read(ingredientPurchaseNotifierProvider.notifier)
        .submit(ingredientId: widget.ingredient.id, quantity: quantity);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(ingredientPurchaseNotifierProvider, (previous, next) {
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
      ingredientPurchaseNotifierProvider.select((state) => state.isLoading),
    );

    return Scaffold(
      appBar: AppBar(title: Text('Compra: ${widget.ingredient.name}')),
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
                    controller: _quantityController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Quantidade comprada',
                      suffixText: widget.ingredient.unit.label,
                    ),
                    validator: validatePositiveQuantity,
                    enabled: !isSubmitting,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: isSubmitting ? null : _submit,
                    child: Text(isSubmitting ? 'Salvando...' : 'Registrar'),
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
