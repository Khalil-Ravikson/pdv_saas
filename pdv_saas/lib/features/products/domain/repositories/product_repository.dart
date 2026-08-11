import '../../../../core/utils/money.dart';
import '../entities/product.dart';

/// Contrato de produtos. Sem `delete` — apenas desativação lógica
/// (CLAUDE.md seção 9).
abstract interface class ProductRepository {
  /// Todos os produtos da unidade, ativos e inativos.
  Future<List<Product>> listProducts({
    required String organizationId,
    required String locationId,
  });

  Future<Product> createProduct({
    required String organizationId,
    required String locationId,
    String? categoryId,
    required String name,
    required Money price,
    required bool stockControlled,
  });

  Future<Product> updateProduct({
    required String id,
    String? categoryId,
    required String name,
    required Money price,
    required bool stockControlled,
  });

  Future<Product> setProductActive({required String id, required bool active});
}
