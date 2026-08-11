import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/quantity.dart';
import '../../organization/application/organization_membership_notifier.dart';
import '../application/ingredient_list_notifier.dart';
import '../application/preparation_recipe_notifier.dart';
import '../domain/entities/ingredient.dart';
import '../domain/entities/preparation.dart';
import '../domain/repositories/preparation_repository.dart';
import 'validators/inventory_form_validators.dart';

class PreparationRecipePage extends ConsumerStatefulWidget {
  const PreparationRecipePage({super.key, required this.preparation});

  final Preparation preparation;

  @override
  ConsumerState<PreparationRecipePage> createState() =>
      _PreparationRecipePageState();
}

class _RecipeRow {
  _RecipeRow({this.ingredientId, String? quantityText})
    : quantityController = TextEditingController(text: quantityText);

  String? ingredientId;
  final TextEditingController quantityController;
}

class _PreparationRecipePageState extends ConsumerState<PreparationRecipePage> {
  final _formKey = GlobalKey<FormState>();
  final List<_RecipeRow> _rows = [];
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    ref
        .read(preparationRecipeNotifierProvider.notifier)
        .load(widget.preparation.id);
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.quantityController.dispose();
    }
    super.dispose();
  }

  void _addRow() => setState(() => _rows.add(_RecipeRow()));

  void _removeRow(int index) => setState(() {
    _rows[index].quantityController.dispose();
    _rows.removeAt(index);
  });

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final membership = ref.read(organizationMembershipNotifierProvider).value;
    if (membership == null) return;

    final items = [
      for (final row in _rows)
        PreparationIngredientInput(
          ingredientId: row.ingredientId!,
          quantityPerUnit: Quantity.tryParse(row.quantityController.text)!,
        ),
    ];

    final ok = await ref
        .read(preparationRecipeNotifierProvider.notifier)
        .save(
          preparationId: widget.preparation.id,
          organizationId: membership.organizationId,
          items: items,
        );
    if (ok && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(preparationRecipeNotifierProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
        return;
      }
      final recipe = next.value;
      if (!_initialized && recipe != null) {
        _initialized = true;
        setState(() {
          _rows.addAll([
            for (final item in recipe)
              _RecipeRow(
                ingredientId: item.ingredientId,
                quantityText: item.quantityPerUnit.asDecimal.toString(),
              ),
          ]);
        });
      }
    });

    final recipeState = ref.watch(preparationRecipeNotifierProvider);
    final isSubmitting = recipeState.isLoading && _initialized;
    final ingredients =
        ref.watch(ingredientListNotifierProvider).value ?? const <Ingredient>[];
    final activeIngredients = ingredients.where((i) => i.active).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Receita: ${widget.preparation.name}')),
      body: !_initialized
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Text(
                    'Quanto de cada ingrediente é consumido para produzir '
                    '1 ${widget.preparation.unit.label} desta preparação.',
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
                              initialValue: _rows[i].ingredientId,
                              decoration: const InputDecoration(
                                labelText: 'Ingrediente',
                              ),
                              items: [
                                for (final ingredient in activeIngredients)
                                  DropdownMenuItem(
                                    value: ingredient.id,
                                    child: Text(ingredient.name),
                                  ),
                              ],
                              validator: (value) => value == null
                                  ? 'Escolha um ingrediente.'
                                  : null,
                              onChanged: isSubmitting
                                  ? null
                                  : (value) => setState(
                                      () => _rows[i].ingredientId = value,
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
                    label: const Text('Adicionar ingrediente'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: isSubmitting ? null : _submit,
                    child: Text(
                      isSubmitting ? 'Salvando...' : 'Salvar receita',
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
