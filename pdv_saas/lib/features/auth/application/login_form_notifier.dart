import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_providers.dart';

/// Estado de submissão do formulário de login — independente do estado de
/// sessão em [authNotifierProvider] (esse reage ao stream do Supabase,
/// disparado automaticamente após um login bem-sucedido).
final loginFormNotifierProvider =
    NotifierProvider.autoDispose<LoginFormNotifier, AsyncValue<void>>(
      LoginFormNotifier.new,
    );

class LoginFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .signInWithPassword(email: email, password: password),
    );
  }
}
