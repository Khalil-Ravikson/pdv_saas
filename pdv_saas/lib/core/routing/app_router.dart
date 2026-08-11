import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_notifier.dart';
import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/cash_register/domain/entities/cash_movement.dart';
import '../../features/cash_register/presentation/cash_movement_form_page.dart';
import '../../features/cash_register/presentation/cash_register_page.dart';
import '../../features/cash_register/presentation/close_cash_register_page.dart';
import '../../features/cash_register/presentation/open_cash_register_page.dart';
import '../../features/inventory/domain/entities/ingredient.dart';
import '../../features/inventory/domain/entities/preparation.dart';
import '../../features/inventory/presentation/ingredient_adjustment_page.dart';
import '../../features/inventory/presentation/ingredient_form_page.dart';
import '../../features/inventory/presentation/ingredient_list_page.dart';
import '../../features/inventory/presentation/ingredient_purchase_page.dart';
import '../../features/inventory/presentation/preparation_adjustment_page.dart';
import '../../features/inventory/presentation/preparation_batch_page.dart';
import '../../features/inventory/presentation/preparation_form_page.dart';
import '../../features/inventory/presentation/preparation_list_page.dart';
import '../../features/inventory/presentation/preparation_recipe_page.dart';
import '../../features/inventory/presentation/product_composition_page.dart';
import '../../features/organization/application/organization_membership_notifier.dart';
import '../../features/organization/presentation/create_organization_page.dart';
import '../../features/products/domain/entities/category.dart';
import '../../features/products/domain/entities/product.dart';
import '../../features/products/presentation/category_form_page.dart';
import '../../features/products/presentation/category_list_page.dart';
import '../../features/products/presentation/product_form_page.dart';
import '../../features/products/presentation/product_list_page.dart';
import '../widgets/app_error_view.dart';
import '../widgets/home_placeholder_page.dart';
import 'app_routes.dart';
import 'go_router_refresh_stream.dart';
import 'provider_refresh_listenable.dart';

const _publicRoutes = {AppRoutes.login, AppRoutes.forgotPassword};

/// Configuração central de rotas do app, com dois guards em cascata:
/// 1. Sessão (feature `auth`) — sem sessão, só rotas públicas são acessíveis.
/// 2. Organização (feature `organization`) — com sessão mas sem organização,
///    só `/create-organization` é acessível.
final appRouterProvider = Provider<GoRouter>((ref) {
  final membershipRefresh = ProviderRefreshListenable();
  ref.listen(organizationMembershipNotifierProvider, (previous, next) {
    membershipRefresh.notify();
  });
  ref.onDispose(membershipRefresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: Listenable.merge([
      GoRouterRefreshStream(
        ref.watch(authRepositoryProvider).authStateChanges(),
      ),
      membershipRefresh,
    ]),
    redirect: (context, state) {
      final target = state.matchedLocation;
      final isPublicRoute = _publicRoutes.contains(target);
      final session = ref.read(authNotifierProvider).value;

      if (session == null) {
        return isPublicRoute ? null : AppRoutes.login;
      }

      final membership = ref.read(organizationMembershipNotifierProvider);
      if (membership.isLoading || membership.hasError) {
        // Ainda não sabemos se há organização — não força redirect para
        // evitar loop; a UI atual permanece até o estado resolver.
        return null;
      }

      final hasOrganization = membership.value != null;
      final isCreateOrganizationRoute = target == AppRoutes.createOrganization;

      if (!hasOrganization) {
        return isCreateOrganizationRoute ? null : AppRoutes.createOrganization;
      }

      if (isPublicRoute || isCreateOrganizationRoute) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => HomePlaceholderPage(
          onSignOut: () => ref.read(authRepositoryProvider).signOut(),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.createOrganization,
        builder: (context, state) => const CreateOrganizationPage(),
      ),
      GoRoute(
        path: AppRoutes.categories,
        builder: (context, state) => const CategoryListPage(),
      ),
      GoRoute(
        path: AppRoutes.newCategory,
        builder: (context, state) => const CategoryFormPage(),
      ),
      GoRoute(
        path: AppRoutes.editCategory,
        builder: (context, state) =>
            CategoryFormPage(category: state.extra as Category),
      ),
      GoRoute(
        path: AppRoutes.products,
        builder: (context, state) => const ProductListPage(),
      ),
      GoRoute(
        path: AppRoutes.newProduct,
        builder: (context, state) => const ProductFormPage(),
      ),
      GoRoute(
        path: AppRoutes.editProduct,
        builder: (context, state) =>
            ProductFormPage(product: state.extra as Product),
      ),
      GoRoute(
        path: AppRoutes.cashRegister,
        builder: (context, state) => const CashRegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.openCashRegister,
        builder: (context, state) => const OpenCashRegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.cashWithdrawal,
        builder: (context, state) =>
            const CashMovementFormPage(type: CashMovementType.withdrawal),
      ),
      GoRoute(
        path: AppRoutes.cashSupply,
        builder: (context, state) =>
            const CashMovementFormPage(type: CashMovementType.supply),
      ),
      GoRoute(
        path: AppRoutes.closeCashRegister,
        builder: (context, state) => const CloseCashRegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.ingredients,
        builder: (context, state) => const IngredientListPage(),
      ),
      GoRoute(
        path: AppRoutes.newIngredient,
        builder: (context, state) => const IngredientFormPage(),
      ),
      GoRoute(
        path: AppRoutes.editIngredient,
        builder: (context, state) =>
            IngredientFormPage(ingredient: state.extra as Ingredient),
      ),
      GoRoute(
        path: AppRoutes.ingredientPurchase,
        builder: (context, state) =>
            IngredientPurchasePage(ingredient: state.extra as Ingredient),
      ),
      GoRoute(
        path: AppRoutes.ingredientAdjustment,
        builder: (context, state) =>
            IngredientAdjustmentPage(ingredient: state.extra as Ingredient),
      ),
      GoRoute(
        path: AppRoutes.preparations,
        builder: (context, state) => const PreparationListPage(),
      ),
      GoRoute(
        path: AppRoutes.newPreparation,
        builder: (context, state) => const PreparationFormPage(),
      ),
      GoRoute(
        path: AppRoutes.editPreparation,
        builder: (context, state) =>
            PreparationFormPage(preparation: state.extra as Preparation),
      ),
      GoRoute(
        path: AppRoutes.preparationRecipe,
        builder: (context, state) =>
            PreparationRecipePage(preparation: state.extra as Preparation),
      ),
      GoRoute(
        path: AppRoutes.preparationBatch,
        builder: (context, state) =>
            PreparationBatchPage(preparation: state.extra as Preparation),
      ),
      GoRoute(
        path: AppRoutes.preparationAdjustment,
        builder: (context, state) =>
            PreparationAdjustmentPage(preparation: state.extra as Preparation),
      ),
      GoRoute(
        path: AppRoutes.productComposition,
        builder: (context, state) =>
            ProductCompositionPage(product: state.extra as Product),
      ),
    ],
    errorBuilder: (context, state) =>
        AppErrorView(message: 'Página não encontrada.'),
  );
});
