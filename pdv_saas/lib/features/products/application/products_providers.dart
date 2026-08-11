import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_client_provider.dart';
import '../data/repositories/supabase_category_repository.dart';
import '../data/repositories/supabase_product_repository.dart';
import '../domain/repositories/category_repository.dart';
import '../domain/repositories/product_repository.dart';

/// Composition root da feature `products`.
final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => SupabaseCategoryRepository(ref.watch(supabaseClientProvider)),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => SupabaseProductRepository(ref.watch(supabaseClientProvider)),
);
