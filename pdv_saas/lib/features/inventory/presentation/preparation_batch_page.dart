import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/quantity.dart';
import '../application/ingredient_list_notifier.dart';
import '../application/preparation_recipe_notifier.dart';
import '../application/produce_preparation_batch_notifier.dart';
import '../domain/entities/ingredient.dart';
import '../domain/entities/preparation.dart';
import 'validators/inventory_form_validators.dart';

class PreparationBatchPage extends ConsumerStatefulWidget {
  const PreparationBatchPage({super.key, required this.preparation});

  final Preparation preparation;

  @override
  ConsumerState<PreparationBatchPage> createState() =>
      _PreparationBatchPageState();
}

class _PreparationBatchPageState extends ConsumerState<PreparationBatchPage> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref
        .read(preparationRecipeNotifierProvider.notifier)
        .load(widget.preparation.id);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final quantity = Quantity.tryParse(_quantityController.text)!;
    ref
        .read(producePreparationBatchNotifierProvider.notifier)
        .submit(
          preparationId: widget.preparation.id,
          quantityProduced: quantity,
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(producePreparationBatchNotifierProvider, (previous, next) {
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
      producePreparationBatchNotifierProvider.select(
        (state) => state.isLoading,
      ),
    );
    final recipe =
        ref.watch(preparationRecipeNotifierProvider).value ?? const [];
    final ingredientsById = <String, Ingredient>{
      for (final ingredient
          in ref.watch(ingredientListNotifierProvider).value ??
              const <Ingredient>[])
        ingredient.id: ingredient,
    };
    final quantityProduced = Quantity.tryParse(_quantityController.text);

    return Scaffold(
      appBar: AppBar(title: Text('Produzir: ${widget.preparation.name}')),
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
                      labelText: 'Quantidade produzida',
                      suffixText: widget.preparation.unit.label,
                    ),
                    validator: validatePositiveQuantity,
                    enabled: !isSubmitting,
                    onChanged: (_) => setState(() {}),
                  ),
                  if (recipe.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Consumo estimado de ingredientes:',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final item in recipe)
                      Text(
                        '${ingredientsById[item.ingredientId]?.name ?? item.ingredientId}: '
                        '${_estimate(item.quantityPerUnit, quantityProduced).format(ingredientsById[item.ingredientId]?.unit.label ?? '')}',
                      ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: isSubmitting ? null : _submit,
                    child: Text(
                      isSubmitting ? 'Salvando...' : 'Registrar lote',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Quantity _estimate(Quantity perUnit, Quantity? produced) {
    if (produced == null) return Quantity.zero;
    final estimateMilli = (perUnit.milliunits * produced.milliunits) / 1000;
    return Quantity.fromMilliunits(estimateMilli.round());
  }
}
