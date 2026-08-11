import '../../../../core/utils/quantity.dart';
import '../entities/preparation.dart';
import '../entities/preparation_ingredient.dart';
import '../entities/preparation_movement.dart';
import '../entities/stock_unit.dart';

/// Um item de receita a gravar — a receita inteira é recriada do zero ao
/// salvar (deletar + inserir de novo), não editada linha a linha.
final class PreparationIngredientInput {
  const PreparationIngredientInput({
    required this.ingredientId,
    required this.quantityPerUnit,
  });

  final String ingredientId;
  final Quantity quantityPerUnit;
}

/// Contrato de preparações. Sem `delete` — apenas desativação lógica
/// (CLAUDE.md seção 9). `current_quantity` nunca é escrita direto — só via
/// `produceBatch`/ajuste/perda.
abstract interface class PreparationRepository {
  Future<List<Preparation>> listPreparations({
    required String organizationId,
    required String locationId,
  });

  Future<Preparation> createPreparation({
    required String organizationId,
    required String locationId,
    required String name,
    required StockUnit unit,
  });

  Future<Preparation> updatePreparation({
    required String id,
    required String name,
    required StockUnit unit,
  });

  Future<Preparation> setPreparationActive({
    required String id,
    required bool active,
  });

  Future<List<PreparationMovement>> listMovements({
    required String preparationId,
  });

  Future<List<PreparationIngredient>> getRecipe({
    required String preparationId,
  });

  /// Recria a receita inteira a partir de [items].
  Future<void> setRecipe({
    required String preparationId,
    required String organizationId,
    required List<PreparationIngredientInput> items,
  });

  /// Via RPC `produce_preparation_batch` — soma [quantityProduced] ao
  /// estoque da preparação e desconta, no servidor, o consumo de cada
  /// ingrediente da receita. Retorna a preparação com o estoque atualizado.
  Future<Preparation> produceBatch({
    required String preparationId,
    required Quantity quantityProduced,
  });

  Future<PreparationMovement> registerAdjustment({
    required String preparationId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  });

  Future<PreparationMovement> registerLoss({
    required String preparationId,
    required String organizationId,
    required String locationId,
    required String createdBy,
    required Quantity quantity,
    required String reason,
  });
}
