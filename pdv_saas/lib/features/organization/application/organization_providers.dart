import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_client_provider.dart';
import '../data/repositories/supabase_organization_repository.dart';
import '../domain/repositories/organization_repository.dart';

/// Composition root da feature `organization`: liga a interface de domínio
/// à implementação concreta do Supabase.
final organizationRepositoryProvider = Provider<OrganizationRepository>(
  (ref) => SupabaseOrganizationRepository(ref.watch(supabaseClientProvider)),
);
