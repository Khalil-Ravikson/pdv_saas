import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/features/auth/presentation/validators/auth_form_validators.dart';

void main() {
  group('validateEmail', () {
    test('rejeita vazio', () {
      expect(validateEmail(''), isNotNull);
    });

    test('rejeita nulo', () {
      expect(validateEmail(null), isNotNull);
    });

    test('rejeita formato inválido', () {
      expect(validateEmail('not-an-email'), isNotNull);
    });

    test('aceita e-mail válido', () {
      expect(validateEmail('user@example.com'), isNull);
    });
  });

  group('validatePassword', () {
    test('rejeita vazio', () {
      expect(validatePassword(''), isNotNull);
    });

    test('rejeita senha curta', () {
      expect(validatePassword('123'), isNotNull);
    });

    test('aceita senha válida', () {
      expect(validatePassword('123456'), isNull);
    });
  });
}
