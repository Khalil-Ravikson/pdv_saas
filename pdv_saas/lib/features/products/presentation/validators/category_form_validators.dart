/// Validadores puros do formulário de categoria — sem `BuildContext`.
String? validateCategoryName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Informe o nome da categoria.';
  return null;
}
