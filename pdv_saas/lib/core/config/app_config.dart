/// Configuração de ambiente do app, lida em tempo de compilação via
/// `--dart-define-from-file`. Nunca contém segredos hardcoded — ver
/// `config/env.example.json` e o README para como rodar localmente.
abstract final class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Falha alto e cedo se o app foi iniciado sem `--dart-define-from-file`.
  /// Isto é um erro de configuração de ambiente do desenvolvedor/ops, nunca
  /// algo visível a um funcionário do restaurante.
  static void assertValid() {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw StateError(
        'SUPABASE_URL/SUPABASE_ANON_KEY ausentes. Rode o app com '
        '--dart-define-from-file=config/env.local.json '
        '(veja config/env.example.json).',
      );
    }
  }
}
