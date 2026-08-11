import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/utils/quantity.dart';

void main() {
  group('Quantity', () {
    test('fromDecimal converte para milésimos', () {
      expect(Quantity.fromDecimal(2.5).milliunits, 2500);
      expect(Quantity.fromDecimal(0).milliunits, 0);
    });

    test('tryParse aceita vírgula e ponto como separador decimal', () {
      expect(Quantity.tryParse('2,5')?.milliunits, 2500);
      expect(Quantity.tryParse('2.5')?.milliunits, 2500);
      expect(Quantity.tryParse('  500  ')?.milliunits, 500000);
    });

    test('tryParse rejeita entrada inválida', () {
      expect(Quantity.tryParse('abc'), isNull);
      expect(Quantity.tryParse(''), isNull);
    });

    test('toPostgresNumeric formata sem depender de double', () {
      expect(Quantity.fromDecimal(500).toPostgresNumeric(), '500.000');
      expect(Quantity.fromDecimal(2.5).toPostgresNumeric(), '2.500');
      expect(Quantity.fromDecimal(-2.5).toPostgresNumeric(), '-2.500');
    });

    test('format mostra valor cru com a unidade, sem converter', () {
      expect(Quantity.fromDecimal(500).format('g'), '500 g');
      expect(Quantity.fromDecimal(2.5).format('un'), '2,5 un');
      expect(Quantity.fromDecimal(1234.5).format('g'), '1.234,5 g');
    });

    test('negated inverte o sinal', () {
      expect(Quantity.fromDecimal(500).negated.milliunits, -500000);
      expect(Quantity.zero.negated.milliunits, 0);
    });

    test('== e hashCode comparam por milliunits', () {
      expect(Quantity.fromDecimal(1), Quantity.fromDecimal(1));
      expect(
        Quantity.fromDecimal(1).hashCode,
        Quantity.fromDecimal(1).hashCode,
      );
      expect(Quantity.fromDecimal(1) == Quantity.fromDecimal(2), isFalse);
    });
  });
}
