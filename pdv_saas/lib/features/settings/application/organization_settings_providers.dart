import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_client_provider.dart';
import '../data/repositories/supabase_organization_settings_repository.dart';
import '../domain/repositories/organization_settings_repository.dart';

/// Composition root da feature `settings`.
final organizationSettingsRepositoryProvider =
    Provider<OrganizationSettingsRepository>(
      (ref) => SupabaseOrganizationSettingsRepository(
        ref.watch(supabaseClientProvider),
      ),
    );
