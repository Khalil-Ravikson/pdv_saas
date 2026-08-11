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
import '../application/category_activation_notifier.dart';
import '../application/category_list_notifier.dart';
import '../domain/entities/category.dart';

class CategoryListPage extends ConsumerWidget {
  const CategoryListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(categoryActivationNotifierProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      }
    });

    final categoriesAsync = ref.watch(categoryListNotifierProvider);
    final checker = ref.watch(permissionCheckerProvider);
    final isToggling = ref.watch(
      categoryActivationNotifierProvider.select((state) => state.isLoading),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      body: categoriesAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, stackTrace) => AppErrorView(
          message: failureFromError(error).message,
          onRetry: () => ref.invalidate(categoryListNotifierProvider),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return const AppEmptyView(
              message: 'Nenhuma categoria cadastrada ainda.',
            );
          }
          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) => _CategoryTile(
              category: categories[index],
              canUpdate: checker.can(Permission.categoriesUpdate),
              canToggle: checker.can(Permission.categoriesDelete),
              isToggling: isToggling,
            ),
          );
        },
      ),
      floatingActionButton: checker.can(Permission.categoriesCreate)
          ? FloatingActionButton(
              onPressed: () => context.push(AppRoutes.newCategory),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({
    required this.category,
    required this.canUpdate,
    required this.canToggle,
    required this.isToggling,
  });

  final Category category;
  final bool canUpdate;
  final bool canToggle;
  final bool isToggling;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      title: Text(category.name),
      subtitle: Text(category.active ? 'Ativa' : 'Inativa'),
      onTap: canUpdate
          ? () => context.push(AppRoutes.editCategory, extra: category)
          : null,
      trailing: canToggle
          ? Switch(
              value: category.active,
              onChanged: isToggling
                  ? null
                  : (value) => ref
                        .read(categoryActivationNotifierProvider.notifier)
                        .toggle(id: category.id, active: value),
            )
          : null,
    );
  }
}
