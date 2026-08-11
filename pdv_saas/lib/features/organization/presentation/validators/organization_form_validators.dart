/// Validadores puros do formulário de criação de organização — sem
/// `BuildContext`, testáveis isoladamente.
String? validateOrganizationName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Informe o nome da organização.';
  return null;
}
