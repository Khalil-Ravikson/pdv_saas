import 'package:intl/intl.dart';

/// Valor monetário representado em centavos — nunca `double` para dinheiro
/// (CLAUDE.md seção 6). Suporta soma/subtração (usadas por `sales` para
/// somar itens/pagamentos para exibição no client).
final class Money {
  const Money.fromCents(this.cents);

  /// Usado ao ler uma coluna `numeric` do Postgres (chega como `num`) ou um
  /// valor já validado como decimal.
  Money.fromDecimal(num value) : cents = (value * 100).round();

  static const Money zero = Money.fromCents(0);

  final int cents;

  /// Aceita vírgula ou ponto como separador decimal ("19,90", "19.90").
  /// Retorna `null` se `input` não for um valor válido.
  static Money? tryParse(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    if (value == null) return null;
    return Money.fromDecimal(value);
  }

  double get asDecimal => cents / 100;

  /// Usado por `cash_register` para gravar sangrias como valor negativo
  /// (CLAUDE.md seção 9: `amount` assinado em `cash_movements`).
  Money get negated => Money.fromCents(-cents);

  /// Soma/subtração — necessárias para `sales` somar itens/pagamentos para
  /// exibição no client (nunca fonte de verdade do total final, sempre
  /// recalculado no servidor — CLAUDE.md seção 7/9).
  Money operator +(Money other) => Money.fromCents(cents + other.cents);

  Money operator -(Money other) => Money.fromCents(cents - other.cents);

  /// Representação decimal para escrever numa coluna `numeric(12,2)` do
  /// Postgres, montada a partir dos centavos inteiros — não depende da
  /// formatação de `double` no caminho de escrita.
  String toPostgresNumeric() {
    final negative = cents < 0;
    final absCents = cents.abs();
    final reais = absCents ~/ 100;
    final centavos = absCents % 100;
    return '${negative ? '-' : ''}$reais.${centavos.toString().padLeft(2, '0')}';
  }

  /// "R$ 19,90" — locale `pt_BR`.
  String format() {
    return NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    ).format(asDecimal);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Money && other.cents == cents);

  @override
  int get hashCode => cents.hashCode;

  @override
  String toString() => format();
}
