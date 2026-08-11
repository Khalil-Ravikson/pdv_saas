import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/sales/application/cart_notifier.dart';
import 'package:pdv_saas/features/sales/domain/entities/payment.dart';
import 'package:pdv_saas/features/products/domain/entities/product.dart';

Product _product({String id = 'p1', int cents = 1000}) => Product(
  id: id,
  organizationId: 'org-1',
  locationId: 'loc-1',
  name: 'Produto $id',
  price: Money.fromCents(cents),
  stockControlled: false,
  active: true,
  createdAt: DateTime(2026),
);

void main() {
  group('CartNotifier', () {
    test('addItem soma quantidade quando produto já está no carrinho', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartNotifierProvider.notifier);
      final product = _product();

      notifier.addItem(product);
      notifier.addItem(product);

      final state = container.read(cartNotifierProvider);
      expect(state.lines, hasLength(1));
      expect(state.lines.single.quantity, 2);
      expect(state.subtotal, Money.fromCents(2000));
    });

    test('updateQuantity para zero remove o item', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartNotifierProvider.notifier);
      final product = _product();
      notifier.addItem(product);

      notifier.updateQuantity(product.id, 0);

      expect(container.read(cartNotifierProvider).lines, isEmpty);
    });

    test('total é subtotal menos desconto', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartNotifierProvider.notifier);
      notifier.addItem(_product(cents: 1000));
      notifier.setDiscount(Money.fromCents(200));

      expect(container.read(cartNotifierProvider).total, Money.fromCents(800));
    });

    test('addPayment/removePayment atualizam paidAmount', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartNotifierProvider.notifier);

      notifier.addPayment(PaymentMethod.cash, Money.fromCents(500));
      expect(
        container.read(cartNotifierProvider).paidAmount,
        Money.fromCents(500),
      );

      notifier.removePayment(0);
      expect(container.read(cartNotifierProvider).paidAmount, Money.zero);
    });

    test('clear reseta o carrinho', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cartNotifierProvider.notifier);
      notifier.addItem(_product());
      notifier.setDiscount(Money.fromCents(100));

      notifier.clear();

      final state = container.read(cartNotifierProvider);
      expect(state.lines, isEmpty);
      expect(state.discountAmount, Money.zero);
    });
  });
}
