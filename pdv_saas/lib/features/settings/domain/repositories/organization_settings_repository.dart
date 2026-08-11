import '../../../../core/utils/money.dart';
import '../entities/organization_settings.dart';

abstract interface class OrganizationSettingsRepository {
  Future<OrganizationSettings> fetch({required String organizationId});

  /// Upsert — cria a linha na primeira alteração ou atualiza a existente.
  Future<OrganizationSettings> update({
    required String organizationId,
    required Money maxDiscountAmount,
    required String updatedBy,
  });
}
