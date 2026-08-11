import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/permissions/permission.dart';
import 'package:pdv_saas/core/permissions/role_permissions.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';

void main() {
  group('RolePermissions', () {
    test('owner tem todas as permissões', () {
      final permissions = RolePermissions.forRole(OrgRole.owner);
      expect(permissions, containsAll(Permission.values));
    });

    test(
      'employee tem leitura, operações rotineiras (caixa, compra, produção), '
      'mas não escrita de catálogo nem ajustes',
      () {
        final permissions = RolePermissions.forRole(OrgRole.employee);
        expect(permissions, {
          Permission.categoriesRead,
          Permission.productsRead,
          Permission.cashOpen,
          Permission.cashRead,
          Permission.cashClose,
          Permission.ingredientsRead,
          Permission.preparationsRead,
          Permission.stockPurchase,
          Permission.stockProduce,
          Permission.salesCreate,
          Permission.salesRead,
          Permission.salesCancel,
          Permission.salesApplyDiscount,
        });
      },
    );
  });
}
