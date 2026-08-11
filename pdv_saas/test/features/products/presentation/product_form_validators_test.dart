import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/features/products/presentation/validators/product_form_validators.dart';

void main() {
  group('validateProductName', () {
    test('rejeita vazio', () {
      expect(validateProductName(''), isNotNull);
    });

    test('aceita nome válido', () {
      expect(validateProductName('Coca-Cola'), isNull);
    });
  });

  group('validateProductPrice', () {
    test('rejeita vazio', () {
      expect(validateProductPrice(''), isNotNull);
    });

    test('rejeita valor inválido', () {
      expect(validateProductPrice('abc'), isNotNull);
    });

    test('rejeita zero', () {
      expect(validateProductPrice('0'), isNotNull);
    });

    test('rejeita negativo', () {
      expect(validateProductPrice('-5'), isNotNull);
    });

    test('aceita vírgula e ponto como separador decimal', () {
      expect(validateProductPrice('19,90'), isNull);
      expect(validateProductPrice('19.90'), isNull);
    });
  });
}
