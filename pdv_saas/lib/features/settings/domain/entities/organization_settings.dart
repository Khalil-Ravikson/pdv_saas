import '../../../../core/utils/money.dart';

/// Configurações da organização relevantes para `sales` (CLAUDE.md seção
/// 17: limite de desconto era decisão pendente — `maxDiscountAmount` é o
/// valor configurável pelo `owner` que resolve essa pendência).
final class OrganizationSettings {
  const OrganizationSettings({
    required this.organizationId,
    required this.maxDiscountAmount,
    required this.updatedAt,
    this.updatedBy,
  });

  final String organizationId;
  final Money maxDiscountAmount;
  final DateTime updatedAt;
  final String? updatedBy;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrganizationSettings &&
          other.organizationId == organizationId &&
          other.maxDiscountAmount == maxDiscountAmount &&
          other.updatedAt == updatedAt &&
          other.updatedBy == updatedBy);

  @override
  int get hashCode =>
      Object.hash(organizationId, maxDiscountAmount, updatedAt, updatedBy);
}
