import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/utils/money.dart';
import '../../auth/application/auth_notifier.dart';
import '../../organization/application/organization_membership_notifier.dart';
import '../domain/entities/organization_settings.dart';
import 'organization_settings_providers.dart';

/// Carrega e salva `organization_settings`. `owner`-only na UI
/// (`Permission.settingsUpdate`) — a autoridade real é a RLS (CLAUDE.md
/// seção 7/8).
final organizationSettingsNotifierProvider =
    AsyncNotifierProvider<OrganizationSettingsNotifier, OrganizationSettings?>(
      OrganizationSettingsNotifier.new,
    );

class OrganizationSettingsNotifier
    extends AsyncNotifier<OrganizationSettings?> {
  @override
  Future<OrganizationSettings?> build() async {
    final membership = await ref.watch(
      organizationMembershipNotifierProvider.future,
    );
    if (membership == null) return null;
    return ref
        .read(organizationSettingsRepositoryProvider)
        .fetch(organizationId: membership.organizationId);
  }

  Future<void> save({required Money maxDiscountAmount}) async {
    if (!ref.read(permissionCheckerProvider).can(Permission.settingsUpdate)) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }
    final membership = ref.read(organizationMembershipNotifierProvider).value;
    final userId = ref.read(authNotifierProvider).value?.userId;
    if (membership == null || userId == null) {
      state = AsyncError(const PermissionException(), StackTrace.current);
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(organizationSettingsRepositoryProvider)
          .update(
            organizationId: membership.organizationId,
            maxDiscountAmount: maxDiscountAmount,
            updatedBy: userId,
          ),
    );
  }
}
