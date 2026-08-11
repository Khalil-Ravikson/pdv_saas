import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../organization/application/organization_membership_notifier.dart';
import '../domain/entities/product.dart';
import 'products_providers.dart';

final productListNotifierProvider =
    AsyncNotifierProvider<ProductListNotifier, List<Product>>(
      ProductListNotifier.new,
    );

class ProductListNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    final membership = await ref.watch(
      organizationMembershipNotifierProvider.future,
    );
    if (membership == null) return const [];
    return ref
        .read(productRepositoryProvider)
        .listProducts(
          organizationId: membership.organizationId,
          locationId: membership.locationId,
        );
  }
}
