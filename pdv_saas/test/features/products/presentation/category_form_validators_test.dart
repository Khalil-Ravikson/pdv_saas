import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/features/products/presentation/validators/category_form_validators.dart';

void main() {
  group('validateCategoryName', () {
    test('rejeita vazio', () {
      expect(validateCategoryName(''), isNotNull);
    });

    test('rejeita nulo', () {
      expect(validateCategoryName(null), isNotNull);
    });

    test('aceita nome válido', () {
      expect(validateCategoryName('Bebidas'), isNull);
    });
  });
}
