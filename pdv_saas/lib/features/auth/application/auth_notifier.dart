import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/app_session.dart';
import 'auth_providers.dart';

/// Estado de sessão do app inteiro — usado pelo guard de rotas e por
/// qualquer feature que precise saber se há um usuário autenticado.
final authNotifierProvider =
    NotifierProvider<AuthNotifier, AsyncValue<AppSession?>>(AuthNotifier.new);

class AuthNotifier extends Notifier<AsyncValue<AppSession?>> {
  StreamSubscription<AppSession?>? _subscription;

  @override
  AsyncValue<AppSession?> build() {
    final repository = ref.watch(authRepositoryProvider);
    _subscription = repository.authStateChanges().listen(
      (session) => state = AsyncData(session),
      onError: (Object error, StackTrace stackTrace) {
        state = AsyncError(error, stackTrace);
      },
    );
    ref.onDispose(() {
      unawaited(_subscription?.cancel() ?? Future<void>.value());
    });
    return AsyncData(repository.currentSession);
  }
}
