import '../../features/organization/domain/entities/organization_membership.dart';
import 'permission.dart';
import 'role_permissions.dart';

/// Único ponto de decisão de autorização na UI. Nunca comparar
/// `membership.role` diretamente fora daqui (CLAUDE.md seção 8: "Nunca:
/// `if (user.role == 'owner')`"). Isto é só conveniência de UI — a barreira
/// real é sempre a RLS no backend.
final class PermissionChecker {
  const PermissionChecker(this.membership);

  final OrganizationMembership? membership;

  bool can(Permission permission) {
    final role = membership?.role;
    if (role == null) return false;
    return RolePermissions.forRole(role).contains(permission);
  }
}
