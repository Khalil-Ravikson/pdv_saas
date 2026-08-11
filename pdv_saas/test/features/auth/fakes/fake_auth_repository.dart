import 'dart:async';

import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/auth/domain/repositories/auth_repository.dart';

/// Fake de [AuthRepository] para testes — sem rede, com stream e exceções
/// controláveis pelo teste.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppSession? initialSession})
    : currentSession = initialSession;

  @override
  AppSession? currentSession;

  AppException? signInException;
  AppException? signOutException;
  AppException? sendPasswordResetEmailException;

  final _controller = StreamController<AppSession?>.broadcast();

  static const _signedInSession = AppSession(
    userId: 'fake-user-id',
    email: 'fake@example.com',
  );

  @override
  Stream<AppSession?> authStateChanges() => _controller.stream;

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final exception = signInException;
    if (exception != null) throw exception;
    emit(_signedInSession);
  }

  @override
  Future<void> signOut() async {
    final exception = signOutException;
    if (exception != null) throw exception;
    emit(null);
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    final exception = sendPasswordResetEmailException;
    if (exception != null) throw exception;
  }

  /// Simula um evento de mudança de sessão (ex.: emitido pelo Supabase).
  void emit(AppSession? session) {
    currentSession = session;
    _controller.add(session);
  }

  void dispose() => unawaited(_controller.close());
}
