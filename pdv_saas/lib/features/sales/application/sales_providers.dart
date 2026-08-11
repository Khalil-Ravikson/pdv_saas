import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_client_provider.dart';
import '../data/repositories/supabase_sales_repository.dart';
import '../domain/repositories/sales_repository.dart';

/// Composition root da feature `sales`.
final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => SupabaseSalesRepository(ref.watch(supabaseClientProvider)),
);
