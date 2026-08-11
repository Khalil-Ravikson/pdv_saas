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
import '../application/ingredient_activation_notifier.dart';
import '../application/ingredient_list_notifier.dart';
import '../domain/entities/ingredient.dart';

class IngredientListPage extends ConsumerWidget {
  const IngredientListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(ingredientActivationNotifierProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      }
    });

    final ingredientsAsync = ref.watch(ingredientListNotifierProvider);
    final checker = ref.watch(permissionCheckerProvider);
    final isToggling = ref.watch(
      ingredientActivationNotifierProvider.select((state) => state.isLoading),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Ingredientes')),
      body: ingredientsAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, stackTrace) => AppErrorView(
          message: failureFromError(error).message,
          onRetry: () => ref.invalidate(ingredientListNotifierProvider),
        ),
        data: (ingredients) {
          if (ingredients.isEmpty) {
            return const AppEmptyView(
              message: 'Nenhum ingrediente cadastrado ainda.',
            );
          }
          return ListView.builder(
            itemCount: ingredients.length,
            itemBuilder: (context, index) => _IngredientTile(
              ingredient: ingredients[index],
              canUpdate: checker.can(Permission.ingredientsUpdate),
              canToggle: checker.can(Permission.ingredientsDelete),
              canPurchase: checker.can(Permission.stockPurchase),
              canAdjust: checker.can(Permission.stockAdjust),
              isToggling: isToggling,
            ),
          );
        },
      ),
      floatingActionButton: checker.can(Permission.ingredientsCreate)
          ? FloatingActionButton(
              onPressed: () => context.push(AppRoutes.newIngredient),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class _IngredientTile extends ConsumerWidget {
  const _IngredientTile({
    required this.ingredient,
    required this.canUpdate,
    required this.canToggle,
    required this.canPurchase,
    required this.canAdjust,
    required this.isToggling,
  });

  final Ingredient ingredient;
  final bool canUpdate;
  final bool canToggle;
  final bool canPurchase;
  final bool canAdjust;
  final bool isToggling;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      title: Text(ingredient.name),
      subtitle: Text(
        '${ingredient.currentQuantity.format(ingredient.unit.label)} · '
        '${ingredient.active ? 'Ativo' : 'Inativo'}',
      ),
      onTap: canUpdate
          ? () => context.push(AppRoutes.editIngredient, extra: ingredient)
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canPurchase)
            IconButton(
              icon: const Icon(Icons.add_shopping_cart_outlined),
              tooltip: 'Registrar compra',
              onPressed: () =>
                  context.push(AppRoutes.ingredientPurchase, extra: ingredient),
            ),
          if (canAdjust)
            IconButton(
              icon: const Icon(Icons.tune),
              tooltip: 'Ajustar estoque',
              onPressed: () => context.push(
                AppRoutes.ingredientAdjustment,
                extra: ingredient,
              ),
            ),
          if (canToggle)
            Switch(
              value: ingredient.active,
              onChanged: isToggling
                  ? null
                  : (value) => ref
                        .read(ingredientActivationNotifierProvider.notifier)
                        .toggle(id: ingredient.id, active: value),
            ),
        ],
      ),
    );
  }
}
