import '../../../../core/utils/money.dart';

/// Validador puro do formulário de configurações — sem `BuildContext`.
String? validateNonNegativeMoney(String? value) {
  final input = value?.trim() ?? '';
  if (input.isEmpty) return 'Informe um valor.';
  final money = Money.tryParse(input);
  if (money == null) return 'Valor inválido.';
  if (money.cents < 0) return 'O valor não pode ser negativo.';
  return null;
}
