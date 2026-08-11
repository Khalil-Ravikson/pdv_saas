import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/money.dart';
import '../application/category_list_notifier.dart';
import '../application/create_product_form_notifier.dart';
import '../application/edit_product_form_notifier.dart';
import '../domain/entities/category.dart';
import '../domain/entities/product.dart';
import 'validators/product_form_validators.dart';

/// `product` nulo = criar; não-nulo = editar.
class ProductFormPage extends ConsumerStatefulWidget {
  const ProductFormPage({super.key, this.product});

  final Product? product;

  @override
  ConsumerState<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends ConsumerState<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.product?.name,
  );
  late final _priceController = TextEditingController(
    text: widget.product?.price.asDecimal
        .toStringAsFixed(2)
        .replaceAll('.', ','),
  );
  late bool _stockControlled = widget.product?.stockControlled ?? false;
  late String? _categoryId = widget.product?.categoryId;

  bool get _isEditing => widget.product != null;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameController.text.trim();
    final price = Money.tryParse(_priceController.text)!;
    if (_isEditing) {
      ref
          .read(editProductFormNotifierProvider.notifier)
          .submit(
            id: widget.product!.id,
            categoryId: _categoryId,
            name: name,
            price: price,
            stockControlled: _stockControlled,
          );
    } else {
      ref
          .read(createProductFormNotifierProvider.notifier)
          .submit(
            categoryId: _categoryId,
            name: name,
            price: price,
            stockControlled: _stockControlled,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = _isEditing
        ? editProductFormNotifierProvider
        : createProductFormNotifierProvider;

    ref.listen(provider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      }
    });

    final isSubmitting = ref.watch(provider.select((state) => state.isLoading));
    final categories = ref
        .watch(categoryListNotifierProvider)
        .value
        ?.where((category) => category.active)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar produto' : 'Novo produto'),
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
                    validator: validateProductName,
                    enabled: !isSubmitting,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Preço',
                      prefixText: 'R\$ ',
                    ),
                    validator: validateProductPrice,
                    enabled: !isSubmitting,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String?>(
                    initialValue: _categoryId,
                    decoration: const InputDecoration(labelText: 'Categoria'),
                    items: [
                      const DropdownMenuItem<String?>(
                        child: Text('Sem categoria'),
                      ),
                      for (final category in categories ?? const <Category>[])
                        DropdownMenuItem<String?>(
                          value: category.id,
                          child: Text(category.name),
                        ),
                    ],
                    onChanged: isSubmitting
                        ? null
                        : (value) => setState(() => _categoryId = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Controla estoque'),
                    value: _stockControlled,
                    onChanged: isSubmitting
                        ? null
                        : (value) => setState(() => _stockControlled = value),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: isSubmitting ? null : _submit,
                    child: Text(isSubmitting ? 'Salvando...' : 'Salvar'),
                  ),
                  if (_isEditing) ...[
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton(
                      onPressed: () => context.push(
                        AppRoutes.productComposition,
                        extra: widget.product,
                      ),
                      child: const Text(
                        'Composição (ingredientes/preparações)',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
