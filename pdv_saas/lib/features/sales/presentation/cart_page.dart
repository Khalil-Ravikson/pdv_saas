import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../../products/application/product_list_notifier.dart';
import '../../products/domain/entities/product.dart';
import '../application/cart_notifier.dart';
import 'checkout_page.dart';

/// Tela de montagem do carrinho — lista produtos ativos disponíveis e o
/// carrinho em edição. O total mostrado aqui é só para conferência do
/// operador; o valor final é recalculado no servidor ao finalizar
/// (CLAUDE.md seção 7/9).
class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productListNotifierProvider);
    final cart = ref.watch(cartNotifierProvider);
    final checker = ref.watch(permissionCheckerProvider);
    final canSell = checker.can(Permission.salesCreate);

    return Scaffold(
      appBar: AppBar(title: const Text('Vender')),
      body: Column(
        children: [
          Expanded(
            child: productsAsync.when(
              loading: () => const AppLoadingView(),
              error: (error, stackTrace) => AppErrorView(
                message: failureFromError(error).message,
                onRetry: () => ref.invalidate(productListNotifierProvider),
              ),
              data: (products) {
                final active = products.where((p) => p.active).toList();
                if (active.isEmpty) {
                  return const AppEmptyView(
                    message: 'Nenhum produto disponível para venda.',
                    icon: Icons.inventory_2_outlined,
                  );
                }
                return ListView.builder(
                  itemCount: active.length,
                  itemBuilder: (context, index) {
                    final product = active[index];
                    return ListTile(
                      title: Text(product.name),
                      subtitle: Text(product.price.format()),
                      trailing: FilledButton(
                        onPressed: canSell
                            ? () => ref
                                  .read(cartNotifierProvider.notifier)
                                  .addItem(product)
                            : null,
                        child: const Text('Adicionar'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const Divider(height: 1),
          if (cart.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Text('Carrinho vazio.'),
            )
          else
            _CartSummary(cart: cart, canCheckout: canSell),
        ],
      ),
    );
  }
}

class _CartSummary extends ConsumerWidget {
  const _CartSummary({required this.cart, required this.canCheckout});

  final CartState cart;
  final bool canCheckout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...cart.lines.map((line) => _CartLineTile(line: line)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Subtotal (estimado): ${cart.subtotal.format()}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: canCheckout
                ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CheckoutPage(),
                    ),
                  )
                : null,
            child: const Text('Continuar para pagamento'),
          ),
        ],
      ),
    );
  }
}

class _CartLineTile extends ConsumerWidget {
  const _CartLineTile({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Product product = line.product;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(product.name),
      subtitle: Text('${line.quantity} x ${product.price.format()}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: () => ref
                .read(cartNotifierProvider.notifier)
                .updateQuantity(product.id, line.quantity - 1),
          ),
          Text('${line.quantity}'),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => ref
                .read(cartNotifierProvider.notifier)
                .updateQuantity(product.id, line.quantity + 1),
          ),
        ],
      ),
    );
  }
}
