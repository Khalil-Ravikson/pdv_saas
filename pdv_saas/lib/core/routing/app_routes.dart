/// Caminhos de rota centralizados — evita strings soltas espalhadas pelas
/// features.
abstract final class AppRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String createOrganization = '/create-organization';
  static const String categories = '/categories';
  static const String newCategory = '/categories/new';
  static const String editCategory = '/categories/edit';
  static const String products = '/products';
  static const String newProduct = '/products/new';
  static const String editProduct = '/products/edit';
  static const String cashRegister = '/cash-register';
  static const String openCashRegister = '/cash-register/open';
  static const String cashWithdrawal = '/cash-register/withdrawal';
  static const String cashSupply = '/cash-register/supply';
  static const String closeCashRegister = '/cash-register/close';
  static const String ingredients = '/ingredients';
  static const String newIngredient = '/ingredients/new';
  static const String editIngredient = '/ingredients/edit';
  static const String ingredientPurchase = '/ingredients/purchase';
  static const String ingredientAdjustment = '/ingredients/adjustment';
  static const String preparations = '/preparations';
  static const String newPreparation = '/preparations/new';
  static const String editPreparation = '/preparations/edit';
  static const String preparationRecipe = '/preparations/recipe';
  static const String preparationBatch = '/preparations/batch';
  static const String preparationAdjustment = '/preparations/adjustment';
  static const String productComposition = '/products/composition';
}
