import '../../../../core/utils/quantity.dart';
import '../entities/product_composition.dart';

/// Um item de composição a gravar — exatamente um de
/// [ingredientId]/[preparationId]. A composição inteira é recriada do zero
/// ao salvar.
final class ProductCompositionInput {
  const ProductCompositionInput({
    this.ingredientId,
    this.preparationId,
    required this.quantityPerUnit,
  }) : assert(
         (ingredientId == null) != (preparationId == null),
         'exatamente um de ingredientId/preparationId deve ser informado',
       );

  final String? ingredientId;
  final String? preparationId;
  final Quantity quantityPerUnit;
}

/// Contrato de composição de produtos vendáveis (marmita = X g de
/// preparação A + Y g de preparação B). Sem integração com Vendas ainda —
/// só cadastro da receita, a baixa por venda é conectada quando a feature
/// de Vendas existir.
abstract interface class ProductCompositionRepository {
  Future<List<ProductComposition>> getComposition({required String productId});

  /// Recria a composição inteira a partir de [items].
  Future<void> setComposition({
    required String productId,
    required String organizationId,
    required List<ProductCompositionInput> items,
  });
}
