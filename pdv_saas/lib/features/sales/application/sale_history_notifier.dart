import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../organization/application/organization_membership_notifier.dart';
import '../domain/entities/sale.dart';
import 'sales_providers.dart';

final saleHistoryNotifierProvider =
    AsyncNotifierProvider<SaleHistoryNotifier, List<Sale>>(
      SaleHistoryNotifier.new,
    );

class SaleHistoryNotifier extends AsyncNotifier<List<Sale>> {
  @override
  Future<List<Sale>> build() async {
    final membership = await ref.watch(
      organizationMembershipNotifierProvider.future,
    );
    if (membership == null) return const [];
    return ref
        .read(salesRepositoryProvider)
        .fetchSaleHistory(organizationId: membership.organizationId);
  }
}
