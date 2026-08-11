import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/permissions/permission.dart';
import 'package:pdv_saas/core/permissions/permission_checker.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';

void main() {
  group('PermissionChecker', () {
    test('sem membership, nunca autoriza', () {
      const checker = PermissionChecker(null);
      expect(checker.can(Permission.categoriesRead), isFalse);
      expect(checker.can(Permission.productsCreate), isFalse);
    });

    test('owner pode criar e ler categorias e produtos', () {
      const checker = PermissionChecker(
        OrganizationMembership(
          organizationId: 'org-1',
          locationId: 'loc-1',
          role: OrgRole.owner,
        ),
      );
      expect(checker.can(Permission.categoriesCreate), isTrue);
      expect(checker.can(Permission.productsCreate), isTrue);
      expect(checker.can(Permission.productsRead), isTrue);
    });

    test('employee só pode ler', () {
      const checker = PermissionChecker(
        OrganizationMembership(
          organizationId: 'org-1',
          locationId: 'loc-1',
          role: OrgRole.employee,
        ),
      );
      expect(checker.can(Permission.categoriesRead), isTrue);
      expect(checker.can(Permission.productsRead), isTrue);
      expect(checker.can(Permission.categoriesCreate), isFalse);
      expect(checker.can(Permission.productsDelete), isFalse);
    });
  });
}
