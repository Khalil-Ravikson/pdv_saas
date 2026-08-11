import '../entities/category.dart';

/// Contrato de categorias. Sem `delete` — apenas desativação lógica
/// (CLAUDE.md seção 9).
abstract interface class CategoryRepository {
  /// Todas as categorias da organização, ativas e inativas.
  Future<List<Category>> listCategories({required String organizationId});

  Future<Category> createCategory({
    required String organizationId,
    required String name,
  });

  Future<Category> updateCategory({required String id, required String name});

  Future<Category> setCategoryActive({
    required String id,
    required bool active,
  });
}
