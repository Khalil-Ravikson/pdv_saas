import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../routing/app_routes.dart';

/// Tela inicial provisória, exibida após o login, até a feature `dashboard`
/// existir.
class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key, this.onSignOut});

  /// Ação de logout. Quando `null`, a ação "Sair" não é exibida.
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDV SaaS'),
        actions: [
          if (onSignOut != null)
            IconButton(
              onPressed: onSignOut,
              icon: const Icon(Icons.logout),
              tooltip: 'Sair',
            ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.storefront_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Login concluído.',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'As próximas fases vão adicionar organização e as demais features do MVP.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.categories),
                icon: const Icon(Icons.category_outlined),
                label: const Text('Categorias'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.products),
                icon: const Icon(Icons.inventory_2_outlined),
                label: const Text('Produtos'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.cashRegister),
                icon: const Icon(Icons.point_of_sale_outlined),
                label: const Text('Caixa'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.ingredients),
                icon: const Icon(Icons.grass_outlined),
                label: const Text('Ingredientes'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.preparations),
                icon: const Icon(Icons.outdoor_grill_outlined),
                label: const Text('Preparações'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
