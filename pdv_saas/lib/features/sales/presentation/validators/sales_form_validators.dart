import '../../../../core/utils/money.dart';

/// Validadores puros do formulário de vendas — sem `BuildContext`.
String? validateDiscountAmount(String? value) {
  final input = value?.trim() ?? '';
  if (input.isEmpty) return null; // desconto é opcional, padrão zero.
  final money = Money.tryParse(input);
  if (money == null) return 'Valor inválido.';
  if (money.cents < 0) return 'O desconto não pode ser negativo.';
  return null;
}

String? validatePaymentAmount(String? value) {
  final input = value?.trim() ?? '';
  if (input.isEmpty) return 'Informe um valor.';
  final money = Money.tryParse(input);
  if (money == null) return 'Valor inválido.';
  if (money.cents <= 0) return 'O valor deve ser maior que zero.';
  return null;
}

String? validateCancelReason(String? value) {
  final reason = value?.trim() ?? '';
  if (reason.isEmpty) return 'Informe o motivo do cancelamento.';
  return null;
}
