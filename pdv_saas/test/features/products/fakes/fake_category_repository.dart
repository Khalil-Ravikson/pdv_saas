import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/features/products/domain/entities/category.dart';
import 'package:pdv_saas/features/products/domain/repositories/category_repository.dart';

/// Fake de [CategoryRepository] para testes — sem rede. Flags `*Called`
/// permitem verificar que o repository não foi chamado quando a permissão
/// deveria ter bloqueado a operação antes disso.
class FakeCategoryRepository implements CategoryRepository {
  List<Category> categoriesToReturn = const [];
  AppException? createException;
  AppException? updateException;
  AppException? setActiveException;
  bool createCalled = false;
  bool updateCalled = false;
  bool setActiveCalled = false;

  @override
  Future<List<Category>> listCategories({
    required String organizationId,
  }) async => categoriesToReturn;

  @override
  Future<Category> createCategory({
    required String organizationId,
    required String name,
  }) async {
    createCalled = true;
    final exception = createException;
    if (exception != null) throw exception;
    return Category(
      id: 'cat-1',
      organizationId: organizationId,
      name: name,
      active: true,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<Category> updateCategory({
    required String id,
    required String name,
  }) async {
    updateCalled = true;
    final exception = updateException;
    if (exception != null) throw exception;
    return Category(
      id: id,
      organizationId: 'org-1',
      name: name,
      active: true,
      createdAt: DateTime(2026),
    );
  }

  @override
  Future<Category> setCategoryActive({
    required String id,
    required bool active,
  }) async {
    setActiveCalled = true;
    final exception = setActiveException;
    if (exception != null) throw exception;
    return Category(
      id: id,
      organizationId: 'org-1',
      name: 'Categoria',
      active: active,
      createdAt: DateTime(2026),
    );
  }
}
