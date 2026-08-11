import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';
import 'package:pdv_saas/features/organization/domain/repositories/organization_repository.dart';

/// Fake de [OrganizationRepository] para testes — sem rede.
class FakeOrganizationRepository implements OrganizationRepository {
  FakeOrganizationRepository({this.membership});

  OrganizationMembership? membership;
  AppException? createException;

  static const _createdMembership = OrganizationMembership(
    organizationId: 'fake-org-id',
    locationId: 'fake-location-id',
    role: OrgRole.owner,
  );

  @override
  Future<OrganizationMembership?> fetchCurrentMembership() async => membership;

  @override
  Future<OrganizationMembership> createOrganization({
    required String name,
  }) async {
    final exception = createException;
    if (exception != null) throw exception;
    membership = _createdMembership;
    return _createdMembership;
  }
}
