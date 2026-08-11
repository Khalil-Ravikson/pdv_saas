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
import '../application/preparation_activation_notifier.dart';
import '../application/preparation_list_notifier.dart';
import '../domain/entities/preparation.dart';

class PreparationListPage extends ConsumerWidget {
  const PreparationListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(preparationActivationNotifierProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      }
    });

    final preparationsAsync = ref.watch(preparationListNotifierProvider);
    final checker = ref.watch(permissionCheckerProvider);
    final isToggling = ref.watch(
      preparationActivationNotifierProvider.select((state) => state.isLoading),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Preparações')),
      body: preparationsAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, stackTrace) => AppErrorView(
          message: failureFromError(error).message,
          onRetry: () => ref.invalidate(preparationListNotifierProvider),
        ),
        data: (preparations) {
          if (preparations.isEmpty) {
            return const AppEmptyView(
              message: 'Nenhuma preparação cadastrada ainda.',
            );
          }
          return ListView.builder(
            itemCount: preparations.length,
            itemBuilder: (context, index) => _PreparationTile(
              preparation: preparations[index],
              canUpdate: checker.can(Permission.preparationsUpdate),
              canToggle: checker.can(Permission.preparationsDelete),
              canProduce: checker.can(Permission.stockProduce),
              canAdjust: checker.can(Permission.stockAdjust),
              isToggling: isToggling,
            ),
          );
        },
      ),
      floatingActionButton: checker.can(Permission.preparationsCreate)
          ? FloatingActionButton(
              onPressed: () => context.push(AppRoutes.newPreparation),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class _PreparationTile extends ConsumerWidget {
  const _PreparationTile({
    required this.preparation,
    required this.canUpdate,
    required this.canToggle,
    required this.canProduce,
    required this.canAdjust,
    required this.isToggling,
  });

  final Preparation preparation;
  final bool canUpdate;
  final bool canToggle;
  final bool canProduce;
  final bool canAdjust;
  final bool isToggling;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      title: Text(preparation.name),
      subtitle: Text(
        '${preparation.currentQuantity.format(preparation.unit.label)} · '
        '${preparation.active ? 'Ativa' : 'Inativa'}',
      ),
      onTap: canUpdate
          ? () => context.push(AppRoutes.editPreparation, extra: preparation)
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canUpdate)
            IconButton(
              icon: const Icon(Icons.list_alt_outlined),
              tooltip: 'Receita',
              onPressed: () =>
                  context.push(AppRoutes.preparationRecipe, extra: preparation),
            ),
          if (canProduce)
            IconButton(
              icon: const Icon(Icons.outdoor_grill_outlined),
              tooltip: 'Produzir lote',
              onPressed: () =>
                  context.push(AppRoutes.preparationBatch, extra: preparation),
            ),
          if (canAdjust)
            IconButton(
              icon: const Icon(Icons.tune),
              tooltip: 'Ajustar estoque',
              onPressed: () => context.push(
                AppRoutes.preparationAdjustment,
                extra: preparation,
              ),
            ),
          if (canToggle)
            Switch(
              value: preparation.active,
              onChanged: isToggling
                  ? null
                  : (value) => ref
                        .read(preparationActivationNotifierProvider.notifier)
                        .toggle(id: preparation.id, active: value),
            ),
        ],
      ),
    );
  }
}
