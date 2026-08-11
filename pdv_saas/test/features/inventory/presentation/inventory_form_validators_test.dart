import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/features/inventory/presentation/validators/inventory_form_validators.dart';

void main() {
  group('validateItemName', () {
    test('rejeita vazio', () {
      expect(validateItemName(''), isNotNull);
    });

    test('aceita nome válido', () {
      expect(validateItemName('Arroz'), isNull);
    });
  });

  group('validatePositiveQuantity', () {
    test('rejeita vazio', () {
      expect(validatePositiveQuantity(''), isNotNull);
    });

    test('rejeita zero', () {
      expect(validatePositiveQuantity('0'), isNotNull);
    });

    test('rejeita negativo', () {
      expect(validatePositiveQuantity('-5'), isNotNull);
    });

    test('aceita valor positivo', () {
      expect(validatePositiveQuantity('2,5'), isNull);
    });
  });

  group('validateNonZeroQuantity', () {
    test('rejeita zero', () {
      expect(validateNonZeroQuantity('0'), isNotNull);
    });

    test('aceita negativo', () {
      expect(validateNonZeroQuantity('-5'), isNull);
    });

    test('aceita positivo', () {
      expect(validateNonZeroQuantity('5'), isNull);
    });
  });

  group('validateStockReason', () {
    test('rejeita vazio', () {
      expect(validateStockReason(''), isNotNull);
    });

    test('rejeita só espaços', () {
      expect(validateStockReason('   '), isNotNull);
    });

    test('aceita motivo preenchido', () {
      expect(validateStockReason('contagem de fim de semana'), isNull);
    });
  });
}
