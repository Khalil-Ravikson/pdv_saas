import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_client_provider.dart';
import '../data/repositories/supabase_cash_register_repository.dart';
import '../domain/repositories/cash_register_repository.dart';

/// Composition root da feature `cash_register`.
final cashRegisterRepositoryProvider = Provider<CashRegisterRepository>(
  (ref) => SupabaseCashRegisterRepository(ref.watch(supabaseClientProvider)),
);
