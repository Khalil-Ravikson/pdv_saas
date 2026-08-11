import '../../features/organization/domain/entities/organization_membership.dart';
import 'permission.dart';

/// Matriz papel → permissões (CLAUDE.md seção 8). Fonte única de verdade;
/// mudar aqui é a única forma de alterar o que cada papel pode fazer.
abstract final class RolePermissions {
  static const Map<OrgRole, Set<Permission>> _byRole = {
    OrgRole.owner: {
      Permission.categoriesCreate,
      Permission.categoriesRead,
      Permission.categoriesUpdate,
      Permission.categoriesDelete,
      Permission.productsCreate,
      Permission.productsRead,
      Permission.productsUpdate,
      Permission.productsDelete,
      Permission.cashOpen,
      Permission.cashRead,
      Permission.cashClose,
      Permission.cashWithdraw,
      Permission.cashSupply,
      Permission.ingredientsCreate,
      Permission.ingredientsRead,
      Permission.ingredientsUpdate,
      Permission.ingredientsDelete,
      Permission.preparationsCreate,
      Permission.preparationsRead,
      Permission.preparationsUpdate,
      Permission.preparationsDelete,
      Permission.stockPurchase,
      Permission.stockProduce,
      Permission.stockAdjust,
      Permission.salesCreate,
      Permission.salesRead,
      Permission.salesCancel,
      Permission.salesApplyDiscount,
      Permission.settingsRead,
      Permission.settingsUpdate,
    },
    OrgRole.employee: {
      Permission.categoriesRead,
      Permission.productsRead,
      Permission.cashOpen,
      Permission.cashRead,
      Permission.cashClose,
      Permission.ingredientsRead,
      Permission.preparationsRead,
      Permission.stockPurchase,
      Permission.stockProduce,
      // Gates de visibilidade de UI apenas — os limites reais (desconto
      // máximo, cancelamento de venda de terceiro) são impostos pelas RPCs
      // `complete_sale`/`cancel_sale` no servidor (CLAUDE.md seção 7/8).
      Permission.salesCreate,
      Permission.salesRead,
      Permission.salesCancel,
      Permission.salesApplyDiscount,
    },
  };

  static Set<Permission> forRole(OrgRole role) => _byRole[role] ?? const {};
}
