import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/features/cash_register/presentation/validators/cash_form_validators.dart';

void main() {
  group('validateNonNegativeMoney', () {
    test('rejeita vazio', () {
      expect(validateNonNegativeMoney(''), isNotNull);
    });

    test('rejeita negativo', () {
      expect(validateNonNegativeMoney('-5'), isNotNull);
    });

    test('aceita zero', () {
      expect(validateNonNegativeMoney('0'), isNull);
    });

    test('aceita valor positivo', () {
      expect(validateNonNegativeMoney('50,00'), isNull);
    });
  });

  group('validatePositiveMoney', () {
    test('rejeita zero', () {
      expect(validatePositiveMoney('0'), isNotNull);
    });

    test('rejeita negativo', () {
      expect(validatePositiveMoney('-5'), isNotNull);
    });

    test('aceita valor positivo', () {
      expect(validatePositiveMoney('10,00'), isNull);
    });
  });

  group('validateCashReason', () {
    test('rejeita vazio', () {
      expect(validateCashReason(''), isNotNull);
    });

    test('rejeita só espaços', () {
      expect(validateCashReason('   '), isNotNull);
    });

    test('aceita motivo preenchido', () {
      expect(validateCashReason('troco pro motoboy'), isNull);
    });
  });
}
