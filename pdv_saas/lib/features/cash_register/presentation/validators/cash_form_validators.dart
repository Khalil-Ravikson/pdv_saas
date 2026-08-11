import '../../../../core/utils/money.dart';

/// Validadores puros do formulário de caixa — sem `BuildContext`.
String? validateNonNegativeMoney(String? value) {
  final input = value?.trim() ?? '';
  if (input.isEmpty) return 'Informe um valor.';
  final money = Money.tryParse(input);
  if (money == null) return 'Valor inválido.';
  if (money.cents < 0) return 'O valor não pode ser negativo.';
  return null;
}

String? validatePositiveMoney(String? value) {
  final input = value?.trim() ?? '';
  if (input.isEmpty) return 'Informe um valor.';
  final money = Money.tryParse(input);
  if (money == null) return 'Valor inválido.';
  if (money.cents <= 0) return 'O valor deve ser maior que zero.';
  return null;
}

String? validateCashReason(String? value) {
  final reason = value?.trim() ?? '';
  if (reason.isEmpty) return 'Informe o motivo.';
  return null;
}
