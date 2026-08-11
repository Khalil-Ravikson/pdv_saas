import '../entities/app_session.dart';

/// Contrato de autenticação. Implementado em `data/repositories` contra o
/// Supabase Auth; `application`/`presentation` só conhecem esta interface.
abstract interface class AuthRepository {
  /// Sessão atual, se houver, lida de forma síncrona (sem chamada de rede).
  AppSession? get currentSession;

  /// Emite a sessão atual sempre que o estado de autenticação mudar
  /// (login, logout, expiração/renovação de token).
  Stream<AppSession?> authStateChanges();

  Future<void> signInWithPassword({
    required String email,
    required String password,
  });

  Future<void> signOut();

  /// Envia e-mail de recuperação de senha. Por design do Supabase, não
  /// revela se o e-mail existe na base — sempre "sucede" silenciosamente.
  Future<void> sendPasswordResetEmail({required String email});
}
