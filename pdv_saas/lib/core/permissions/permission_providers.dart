import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/organization/application/organization_membership_notifier.dart';
import 'permission_checker.dart';

/// Reconstrói sempre que a organização/membership do usuário mudar.
final permissionCheckerProvider = Provider<PermissionChecker>(
  (ref) => PermissionChecker(
    ref.watch(organizationMembershipNotifierProvider).value,
  ),
);
