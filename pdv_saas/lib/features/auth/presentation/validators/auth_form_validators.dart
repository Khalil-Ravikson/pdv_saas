/// Validadores puros para os formulários de `auth` — sem `BuildContext`,
/// testáveis isoladamente.
final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Informe o e-mail.';
  if (!_emailPattern.hasMatch(email)) return 'E-mail inválido.';
  return null;
}

String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'Informe a senha.';
  if (password.length < 6) return 'A senha deve ter ao menos 6 caracteres.';
  return null;
}
