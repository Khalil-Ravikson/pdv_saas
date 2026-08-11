import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_providers.dart';

/// Estado de submissão do formulário de recuperação de senha.
final forgotPasswordFormNotifierProvider =
    NotifierProvider.autoDispose<ForgotPasswordFormNotifier, AsyncValue<void>>(
      ForgotPasswordFormNotifier.new,
    );

class ForgotPasswordFormNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({required String email}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () =>
          ref.read(authRepositoryProvider).sendPasswordResetEmail(email: email),
    );
  }
}
