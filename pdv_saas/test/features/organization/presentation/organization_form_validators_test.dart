import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/features/organization/presentation/validators/organization_form_validators.dart';

void main() {
  group('validateOrganizationName', () {
    test('rejeita vazio', () {
      expect(validateOrganizationName(''), isNotNull);
    });

    test('rejeita nulo', () {
      expect(validateOrganizationName(null), isNotNull);
    });

    test('rejeita apenas espaços', () {
      expect(validateOrganizationName('   '), isNotNull);
    });

    test('aceita nome válido', () {
      expect(validateOrganizationName('Minha Lanchonete'), isNull);
    });
  });
}
