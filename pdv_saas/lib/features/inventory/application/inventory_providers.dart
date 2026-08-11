import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_client_provider.dart';
import '../data/repositories/supabase_ingredient_repository.dart';
import '../data/repositories/supabase_preparation_repository.dart';
import '../data/repositories/supabase_product_composition_repository.dart';
import '../domain/repositories/ingredient_repository.dart';
import '../domain/repositories/preparation_repository.dart';
import '../domain/repositories/product_composition_repository.dart';

/// Composition root da feature `inventory`.
final ingredientRepositoryProvider = Provider<IngredientRepository>(
  (ref) => SupabaseIngredientRepository(ref.watch(supabaseClientProvider)),
);

final preparationRepositoryProvider = Provider<PreparationRepository>(
  (ref) => SupabasePreparationRepository(ref.watch(supabaseClientProvider)),
);

final productCompositionRepositoryProvider =
    Provider<ProductCompositionRepository>(
      (ref) => SupabaseProductCompositionRepository(
        ref.watch(supabaseClientProvider),
      ),
    );
