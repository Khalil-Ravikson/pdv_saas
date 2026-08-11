import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/quantity.dart';
import '../../products/domain/entities/product.dart';
import '../application/ingredient_list_notifier.dart';
import '../application/preparation_list_notifier.dart';
import '../application/product_composition_notifier.dart';
import '../domain/entities/ingredient.dart';
import '../domain/entities/preparation.dart';
import '../domain/repositories/product_composition_repository.dart';
import 'validators/inventory_form_validators.dart';

class ProductCompositionPage extends ConsumerStatefulWidget {
  const ProductCompositionPage({super.key, required this.product});

  final Product product;

  @override
  ConsumerState<ProductCompositionPage> createState() =>
      _ProductCompositionPageState();
}

class _CompositionRow {
  _CompositionRow({this.componentKey, String? quantityText})
    : quantityController = TextEditingController(text: quantityText);

  /// `"ingredient:<id>"` ou `"preparation:<id>"`.
  String? componentKey;
  final TextEditingController quantityController;
}

class _ProductCompositionPageState
    extends ConsumerState<ProductCompositionPage> {
  final _formKey = GlobalKey<FormState>();
  final List<_CompositionRow> _rows = [];
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    ref
        .read(productCompositionNotifierProvider.notifier)
        .load(widget.product.id);
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.quantityController.dispose();
    }
    super.dispose();
  }

  void _addRow() => setState(() => _rows.add(_CompositionRow()));

  void _removeRow(int index) => setState(() {
    _rows[index].quantityController.dispose();
    _rows.removeAt(index);
  });

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final items = [
      for (final row in _rows)
        _toInput(row.componentKey!, row.quantityController.text),
    ];

    final ok = await ref
        .read(productCompositionNotifierProvider.notifier)
        .save(
          productId: widget.product.id,
          organizationId: widget.product.organizationId,
          items: items,
        );
    if (ok && mounted) context.pop();
  }

  ProductCompositionInput _toInput(String componentKey, String quantityText) {
    final quantity = Quantity.tryParse(quantityText)!;
    final parts = componentKey.split(':');
    final type = parts[0];
    final id = parts[1];
    return ProductCompositionInput(
      ingredientId: type == 'ingredient' ? id : null,
      preparationId: type == 'preparation' ? id : null,
      quantityPerUnit: quantity,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(productCompositionNotifierProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
        return;
      }
      final composition = next.value;
      if (!_initialized && composition != null) {
        _initialized = true;
        setState(() {
          _rows.addAll([
            for (final item in composition)
              _CompositionRow(
                componentKey: item.ingredientId != null
                    ? 'ingredient:${item.ingredientId}'
                    : 'preparation:${item.preparationId}',
                quantityText: item.quantityPerUnit.asDecimal.toString(),
              ),
          ]);
        });
      }
    });

    final compositionState = ref.watch(productCompositionNotifierProvider);
    final isSubmitting = compositionState.isLoading && _initialized;
    final ingredients =
        ref.watch(ingredientListNotifierProvider).value ?? const <Ingredient>[];
    final preparations =
        ref.watch(preparationListNotifierProvider).value ??
        const <Preparation>[];
    final activeIngredients = ingredients.where((i) => i.active).toList();
    final activePreparations = preparations.where((p) => p.active).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Composição: ${widget.product.name}')),
      body: !_initialized
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Text(
                    'Quanto de cada ingrediente ou preparação compõe 1 '
                    'unidade deste produto.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < _rows.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              initialValue: _rows[i].componentKey,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Ingrediente ou preparação',
                              ),
                              items: [
                                for (final ingredient in activeIngredients)
                                  DropdownMenuItem(
                                    value: 'ingredient:${ingredient.id}',
                                    child: Text('${ingredient.name} (insumo)'),
                                  ),
                                for (final preparation in activePreparations)
                                  DropdownMenuItem(
                                    value: 'preparation:${preparation.id}',
                                    child: Text(
                                      '${preparation.name} (preparação)',
                                    ),
                                  ),
                              ],
                              validator: (value) =>
                                  value == null ? 'Escolha um item.' : null,
                              onChanged: isSubmitting
                                  ? null
                                  : (value) => setState(
                                      () => _rows[i].componentKey = value,
                                    ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: TextFormField(
                              controller: _rows[i].quantityController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Qtd.',
                              ),
                              validator: validatePositiveQuantity,
                              enabled: !isSubmitting,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: isSubmitting
                                ? null
                                : () => _removeRow(i),
                          ),
                        ],
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: isSubmitting ? null : _addRow,
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar item'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: isSubmitting ? null : _submit,
                    child: Text(
                      isSubmitting ? 'Salvando...' : 'Salvar composição',
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
