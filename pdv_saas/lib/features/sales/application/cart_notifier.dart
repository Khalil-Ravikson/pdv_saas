import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/money.dart';
import '../../products/domain/entities/product.dart';
import '../domain/entities/payment.dart';
import '../domain/repositories/sales_repository.dart';

/// Uma linha do carrinho em edição, com o [Product] completo (para exibir
/// nome/preço) — não confundir com [CartLineInput], que é o formato mínimo
/// enviado ao servidor.
final class CartLine {
  const CartLine({required this.product, required this.quantity});

  final Product product;
  final num quantity;

  /// Total da linha para exibição — não autoritativo (ver [CartState]).
  Money get lineTotal =>
      Money.fromCents((product.price.cents * quantity).round());

  CartLine copyWith({num? quantity}) =>
      CartLine(product: product, quantity: quantity ?? this.quantity);
}

/// Uma forma de pagamento adicionada ao carrinho em edição.
final class CartPayment {
  const CartPayment({required this.method, required this.amount});

  final PaymentMethod method;
  final Money amount;
}

/// Estado do carrinho em construção. `subtotal`/`total` aqui são **apenas
/// para exibição** — a RPC `complete_sale` recalcula tudo a partir de
/// `products` no servidor e é a única fonte de verdade (CLAUDE.md seção 7/9).
final class CartState {
  const CartState({
    this.lines = const [],
    this.discountAmount = Money.zero,
    this.payments = const [],
  });

  final List<CartLine> lines;
  final Money discountAmount;
  final List<CartPayment> payments;

  /// Soma dos itens — valor local, exibido antes de confirmar. Não é o total
  /// final da venda.
  Money get subtotal =>
      lines.fold(Money.zero, (sum, line) => sum + line.lineTotal);

  /// Subtotal menos desconto — apenas para exibição/conferência do
  /// operador antes de enviar; o servidor recalcula e é quem decide.
  Money get total => subtotal - discountAmount;

  Money get paidAmount =>
      payments.fold(Money.zero, (sum, payment) => sum + payment.amount);

  bool get isEmpty => lines.isEmpty;

  CartState copyWith({
    List<CartLine>? lines,
    Money? discountAmount,
    List<CartPayment>? payments,
  }) => CartState(
    lines: lines ?? this.lines,
    discountAmount: discountAmount ?? this.discountAmount,
    payments: payments ?? this.payments,
  );
}

/// Carrinho de venda em edição — estado puramente local, sem chamada a
/// Supabase (CLAUDE.md seção 5: `application` orquestra, não acessa o SDK
/// diretamente; aqui nem chega a orquestrar, é só estado de UI em memória).
final cartNotifierProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  void addItem(Product product, {num quantity = 1}) {
    final lines = [...state.lines];
    final index = lines.indexWhere((l) => l.product.id == product.id);
    if (index >= 0) {
      lines[index] = lines[index].copyWith(
        quantity: lines[index].quantity + quantity,
      );
    } else {
      lines.add(CartLine(product: product, quantity: quantity));
    }
    state = state.copyWith(lines: lines);
  }

  void removeItem(String productId) {
    state = state.copyWith(
      lines: state.lines.where((l) => l.product.id != productId).toList(),
    );
  }

  void updateQuantity(String productId, num quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }
    state = state.copyWith(
      lines: [
        for (final line in state.lines)
          if (line.product.id == productId)
            line.copyWith(quantity: quantity)
          else
            line,
      ],
    );
  }

  void setDiscount(Money amount) {
    state = state.copyWith(discountAmount: amount);
  }

  void addPayment(PaymentMethod method, Money amount) {
    state = state.copyWith(
      payments: [
        ...state.payments,
        CartPayment(method: method, amount: amount),
      ],
    );
  }

  void removePayment(int index) {
    final payments = [...state.payments]..removeAt(index);
    state = state.copyWith(payments: payments);
  }

  void clear() {
    state = const CartState();
  }
}
