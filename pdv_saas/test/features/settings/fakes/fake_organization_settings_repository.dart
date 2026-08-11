import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/settings/domain/entities/organization_settings.dart';
import 'package:pdv_saas/features/settings/domain/repositories/organization_settings_repository.dart';

/// Fake de [OrganizationSettingsRepository] para testes — sem rede.
class FakeOrganizationSettingsRepository
    implements OrganizationSettingsRepository {
  FakeOrganizationSettingsRepository({this.settings});

  OrganizationSettings? settings;
  AppException? fetchException;
  AppException? updateException;
  bool updateCalled = false;

  @override
  Future<OrganizationSettings> fetch({required String organizationId}) async {
    final exception = fetchException;
    if (exception != null) throw exception;
    return settings ??
        OrganizationSettings(
          organizationId: organizationId,
          maxDiscountAmount: Money.zero,
          updatedAt: DateTime(2026),
        );
  }

  @override
  Future<OrganizationSettings> update({
    required String organizationId,
    required Money maxDiscountAmount,
    required String updatedBy,
  }) async {
    updateCalled = true;
    final exception = updateException;
    if (exception != null) throw exception;
    final updated = OrganizationSettings(
      organizationId: organizationId,
      maxDiscountAmount: maxDiscountAmount,
      updatedAt: DateTime(2026),
      updatedBy: updatedBy,
    );
    settings = updated;
    return updated;
  }
}
