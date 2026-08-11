import '../../../../core/utils/money.dart';

/// Validadores puros do formulário de produto — sem `BuildContext`.
String? validateProductName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Informe o nome do produto.';
  return null;
}

String? validateProductPrice(String? value) {
  final input = value?.trim() ?? '';
  if (input.isEmpty) return 'Informe o preço.';
  final money = Money.tryParse(input);
  if (money == null) return 'Preço inválido.';
  if (money.cents <= 0) return 'O preço deve ser maior que zero.';
  return null;
}
