import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/app_session.dart';
import '../../domain/repositories/auth_repository.dart';

/// Implementação de [AuthRepository] sobre o Supabase Auth. Traduz
/// `AuthException`/erros de rede para as exceções tipadas de `core/errors`
/// — `presentation` nunca vê um erro cru do SDK.
final class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  AppSession? get currentSession => _toAppSession(_client.auth.currentUser);

  @override
  Stream<AppSession?> authStateChanges() {
    return _client.auth.onAuthStateChange.map(
      (state) => _toAppSession(state.session?.user),
    );
  }

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) => _run(
    () => _client.auth.signInWithPassword(email: email, password: password),
  );

  @override
  Future<void> signOut() => _run(() => _client.auth.signOut());

  @override
  Future<void> sendPasswordResetEmail({required String email}) =>
      _run(() => _client.auth.resetPasswordForEmail(email));

  AppSession? _toAppSession(User? user) {
    if (user == null) return null;
    return AppSession(userId: user.id, email: user.email);
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on AuthRetryableFetchException catch (e) {
      throw NetworkException(
        'Falha de conexão. Verifique sua internet e tente novamente.',
        e,
      );
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } on SocketException catch (e) {
      throw NetworkException(
        'Falha de conexão. Verifique sua internet e tente novamente.',
        e,
      );
    } catch (e) {
      throw UnknownException('Ocorreu um erro inesperado.', e);
    }
  }

  AppException _mapAuthException(AuthException e) {
    switch (e.code) {
      case 'invalid_credentials':
        return ValidationException('E-mail ou senha inválidos.', cause: e);
      case 'email_not_confirmed':
        return ValidationException(
          'Confirme seu e-mail antes de entrar.',
          cause: e,
        );
      case 'weak_password':
        return ValidationException('Senha muito fraca.', cause: e);
      case 'user_banned':
        return PermissionException('Acesso não autorizado.', e);
      case 'over_request_rate_limit':
      case 'over_email_send_rate_limit':
        return ServerException(
          'Muitas tentativas. Tente novamente em instantes.',
          e,
        );
      default:
        return ServerException(e.message, e);
    }
  }
}
