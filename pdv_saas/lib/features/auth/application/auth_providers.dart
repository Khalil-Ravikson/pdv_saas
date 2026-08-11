import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_client_provider.dart';
import '../data/repositories/supabase_auth_repository.dart';
import '../domain/repositories/auth_repository.dart';

/// Composition root da feature `auth`: liga a interface de domínio à
/// implementação concreta do Supabase. `presentation` só depende do tipo
/// [AuthRepository], nunca de [SupabaseAuthRepository] diretamente.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(ref.watch(supabaseClientProvider)),
);
