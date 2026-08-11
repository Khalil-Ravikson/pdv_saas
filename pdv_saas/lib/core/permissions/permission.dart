/// Catálogo de permissões (CLAUDE.md seção 8). Cresce conforme novas
/// features passem a exigir controle de acesso.
///
/// `cashClose` é um gate grosso ("o papel pode fechar *algum* caixa") —
/// verdadeiro para os dois papéis, porque até um `employee` pode fechar o
/// caixa que ele mesmo abriu. A restrição fina "só o que abriu" é uma regra
/// por linha, não cabe num catálogo `papel → bool`; ver
/// `features/cash_register/application/cash_register_authorization.dart`.
enum Permission {
  categoriesCreate,
  categoriesRead,
  categoriesUpdate,
  categoriesDelete,
  productsCreate,
  productsRead,
  productsUpdate,
  productsDelete,
  cashOpen,
  cashRead,
  cashClose,
  cashWithdraw,
  cashSupply,
  ingredientsCreate,
  ingredientsRead,
  ingredientsUpdate,
  ingredientsDelete,
  preparationsCreate,
  preparationsRead,
  preparationsUpdate,
  preparationsDelete,
  stockPurchase,
  stockProduce,
  stockAdjust,
  salesCreate,
  salesRead,
  salesCancel,
  salesApplyDiscount,
  settingsRead,
  settingsUpdate,
}
