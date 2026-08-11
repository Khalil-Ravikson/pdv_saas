import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/utils/money.dart';

void main() {
  group('Money', () {
    test('fromDecimal converte para centavos', () {
      expect(Money.fromDecimal(19.9).cents, 1990);
      expect(Money.fromDecimal(0).cents, 0);
    });

    test('tryParse aceita vírgula e ponto como separador decimal', () {
      expect(Money.tryParse('19,90')?.cents, 1990);
      expect(Money.tryParse('19.90')?.cents, 1990);
      expect(Money.tryParse('  19,90  ')?.cents, 1990);
    });

    test('tryParse rejeita entrada inválida', () {
      expect(Money.tryParse('abc'), isNull);
      expect(Money.tryParse(''), isNull);
    });

    test('toPostgresNumeric formata sem depender de double', () {
      expect(Money.fromCents(1990).toPostgresNumeric(), '19.90');
      expect(Money.fromCents(5).toPostgresNumeric(), '0.05');
      expect(Money.fromCents(-550).toPostgresNumeric(), '-5.50');
    });

    test('format exibe em reais, locale pt_BR', () {
      // NumberFormat.currency insere um espaço não separável (U+00A0)
      // entre o símbolo e o valor — não é um espaço ASCII comum.
      const nbsp = '\u{00A0}';
      expect(
        Money.fromCents(1990).format(),
        'R\$$nbsp'
        '19,90',
      );
      expect(
        Money.fromCents(123456).format(),
        'R\$$nbsp'
        '1.234,56',
      );
    });

    test('negated inverte o sinal', () {
      expect(Money.fromCents(500).negated.cents, -500);
      expect(Money.fromCents(-500).negated.cents, 500);
      expect(Money.zero.negated.cents, 0);
    });

    test('== e hashCode comparam por centavos', () {
      expect(Money.fromCents(100), Money.fromCents(100));
      expect(Money.fromCents(100).hashCode, Money.fromCents(100).hashCode);
      expect(Money.fromCents(100) == Money.fromCents(200), isFalse);
    });

    test('operator+ soma centavos', () {
      expect(Money.fromCents(100) + Money.fromCents(250), Money.fromCents(350));
      expect(Money.zero + Money.fromCents(100), Money.fromCents(100));
    });

    test('operator- subtrai centavos, podendo ficar negativo', () {
      expect(Money.fromCents(500) - Money.fromCents(200), Money.fromCents(300));
      expect(
        Money.fromCents(100) - Money.fromCents(300),
        Money.fromCents(-200),
      );
    });
  });
}
