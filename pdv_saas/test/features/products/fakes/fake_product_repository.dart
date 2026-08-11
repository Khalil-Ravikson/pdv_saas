import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/products/domain/entities/product.dart';
import 'package:pdv_saas/features/products/domain/repositories/product_repository.dart';

/// Fake de [ProductRepository] para testes — sem rede. Flags `*Called`
/// permitem verificar que o repository não foi chamado quando a permissão
/// deveria ter bloqueado a operação antes disso.
class FakeProductRepository implements ProductRepository {
  List<Product> productsToReturn = const [];
  AppException? createException;
  AppException? updateException;
  AppException? setActiveException;
  bool createCalled = false;
  bool updateCalled = false;
  bool setActiveCalled = false;

  @override
  Future<List<Product>> listProducts({
    required String organizationId,
    required String locationId,
  }) async => productsToReturn;

  @override
  Future<Product> createProduct({
    required String organizationId,
    required String locationId,
    String? categoryId,
    required String name,
    required Money price,
    required bool stockControlled,
  }) async {
    createCalled = true;
    final exception = createException;
    if (exception != null) throw exception;
    return Product(
      id: 'prod-1',
      organizationId: organizationId,
      locationId: locationId,
      categoryId: categoryId,
      name: name,
      price: price,
      stockControlled: stockControlled,
      active: true,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<Product> updateProduct({
    required String id,
    String? categoryId,
    required String name,
    required Money price,
    required bool stockControlled,
  }) async {
    updateCalled = true;
    final exception = updateException;
    if (exception != null) throw exception;
    return Product(
      id: id,
      organizationId: 'org-1',
      locationId: 'loc-1',
      categoryId: categoryId,
      name: name,
      price: price,
      stockControlled: stockControlled,
      active: true,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<Product> setProductActive({
    required String id,
    required bool active,
  }) async {
    setActiveCalled = true;
    final exception = setActiveException;
    if (exception != null) throw exception;
    return Product(
      id: id,
      organizationId: 'org-1',
      locationId: 'loc-1',
      name: 'Produto',
      price: Money.zero,
      stockControlled: false,
      active: active,
      createdAt: DateTime(2026),
    );
  }
}
