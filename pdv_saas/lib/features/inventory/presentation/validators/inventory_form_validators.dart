import '../../../../core/utils/quantity.dart';

/// Validadores puros dos formulários de estoque — sem `BuildContext`.
String? validateItemName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Informe o nome.';
  return null;
}

String? validatePositiveQuantity(String? value) {
  final input = value?.trim() ?? '';
  if (input.isEmpty) return 'Informe uma quantidade.';
  final quantity = Quantity.tryParse(input);
  if (quantity == null) return 'Quantidade inválida.';
  if (quantity.milliunits <= 0) return 'A quantidade deve ser maior que zero.';
  return null;
}

/// Aceita qualquer valor não nulo/parseável, positivo ou negativo — usado
/// no ajuste de estoque, que pode corrigir em qualquer sentido.
String? validateNonZeroQuantity(String? value) {
  final input = value?.trim() ?? '';
  if (input.isEmpty) return 'Informe uma quantidade.';
  final quantity = Quantity.tryParse(input);
  if (quantity == null) return 'Quantidade inválida.';
  if (quantity.milliunits == 0) return 'A quantidade não pode ser zero.';
  return null;
}

String? validateStockReason(String? value) {
  final reason = value?.trim() ?? '';
  if (reason.isEmpty) return 'Informe o motivo.';
  return null;
}
