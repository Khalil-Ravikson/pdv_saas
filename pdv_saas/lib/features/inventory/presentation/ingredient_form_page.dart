import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/create_ingredient_form_notifier.dart';
import '../application/edit_ingredient_form_notifier.dart';
import '../domain/entities/ingredient.dart';
import '../domain/entities/stock_unit.dart';
import 'validators/inventory_form_validators.dart';

/// `ingredient` nulo = criar; não-nulo = editar.
class IngredientFormPage extends ConsumerStatefulWidget {
  const IngredientFormPage({super.key, this.ingredient});

  final Ingredient? ingredient;

  @override
  ConsumerState<IngredientFormPage> createState() => _IngredientFormPageState();
}

class _IngredientFormPageState extends ConsumerState<IngredientFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.ingredient?.name,
  );
  late StockUnit _unit = widget.ingredient?.unit ?? StockUnit.gram;

  bool get _isEditing => widget.ingredient != null;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameController.text.trim();
    if (_isEditing) {
      ref
          .read(editIngredientFormNotifierProvider.notifier)
          .submit(id: widget.ingredient!.id, name: name, unit: _unit);
    } else {
      ref
          .read(createIngredientFormNotifierProvider.notifier)
          .submit(name: name, unit: _unit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = _isEditing
        ? editIngredientFormNotifierProvider
        : createIngredientFormNotifierProvider;

    ref.listen(provider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      }
    });

    final isSubmitting = ref.watch(provider.select((state) => state.isLoading));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar ingrediente' : 'Novo ingrediente'),
      ),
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
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nome'),
                    validator: validateItemName,
                    enabled: !isSubmitting,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<StockUnit>(
                    initialValue: _unit,
                    decoration: const InputDecoration(labelText: 'Unidade'),
                    items: [
                      for (final unit in StockUnit.values)
                        DropdownMenuItem(value: unit, child: Text(unit.label)),
                    ],
                    onChanged: isSubmitting
                        ? null
                        : (value) => setState(() => _unit = value!),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: isSubmitting ? null : _submit,
                    child: Text(isSubmitting ? 'Salvando...' : 'Salvar'),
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
