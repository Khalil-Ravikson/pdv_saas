import 'app_exception.dart';

/// Representação de erro voltada para exibição na UI.
///
/// `application` converte um [AppException] capturado em um [Failure] antes
/// de expor o estado de erro para `presentation` (tipicamente via
/// `AsyncValue.error`, lido através de [failureFromError]).
final class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Converte qualquer erro capturado (idealmente um [AppException] já
/// traduzido pela camada `data`) em um [Failure] com mensagem amigável.
Failure failureFromError(Object error) {
  if (error is AppException) {
    return Failure(error.message);
  }
  return const Failure('Ocorreu um erro inesperado.');
}
