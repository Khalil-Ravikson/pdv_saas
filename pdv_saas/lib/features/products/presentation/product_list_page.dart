import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../application/category_list_notifier.dart';
import '../application/product_activation_notifier.dart';
import '../application/product_list_notifier.dart';
import '../domain/entities/category.dart';
import '../domain/entities/product.dart';

class ProductListPage extends ConsumerWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(productActivationNotifierProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      }
    });

    final productsAsync = ref.watch(productListNotifierProvider);
    final categoriesAsync = ref.watch(categoryListNotifierProvider);
    final checker = ref.watch(permissionCheckerProvider);
    final isToggling = ref.watch(
      productActivationNotifierProvider.select((state) => state.isLoading),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Produtos')),
      body: productsAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, stackTrace) => AppErrorView(
          message: failureFromError(error).message,
          onRetry: () => ref.invalidate(productListNotifierProvider),
        ),
        data: (products) {
          if (products.isEmpty) {
            return const AppEmptyView(
              message: 'Nenhum produto cadastrado ainda.',
            );
          }
          final categoriesById = <String, Category>{
            for (final category in categoriesAsync.value ?? const <Category>[])
              category.id: category,
          };
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return _ProductTile(
                product: product,
                categoryName: product.categoryId == null
                    ? 'Sem categoria'
                    : (categoriesById[product.categoryId]?.name ??
                          'Sem categoria'),
                canUpdate: checker.can(Permission.productsUpdate),
                canToggle: checker.can(Permission.productsDelete),
                isToggling: isToggling,
              );
            },
          );
        },
      ),
      floatingActionButton: checker.can(Permission.productsCreate)
          ? FloatingActionButton(
              onPressed: () => context.push(AppRoutes.newProduct),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class _ProductTile extends ConsumerWidget {
  const _ProductTile({
    required this.product,
    required this.categoryName,
    required this.canUpdate,
    required this.canToggle,
    required this.isToggling,
  });

  final Product product;
  final String categoryName;
  final bool canUpdate;
  final bool canToggle;
  final bool isToggling;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      title: Text(product.name),
      subtitle: Text(
        '${product.price.format()} · $categoryName · '
        '${product.active ? 'Ativo' : 'Inativo'}',
      ),
      onTap: canUpdate
          ? () => context.push(AppRoutes.editProduct, extra: product)
          : null,
      trailing: canToggle
          ? Switch(
              value: product.active,
              onChanged: isToggling
                  ? null
                  : (value) => ref
                        .read(productActivationNotifierProvider.notifier)
                        .toggle(id: product.id, active: value),
            )
          : null,
    );
  }
}
