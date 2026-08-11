/// Exceções tipadas lançadas pelas camadas `data`, `domain` e `application`.
///
/// `presentation` nunca captura exceções cruas do SDK do Supabase — a camada
/// `data` deve traduzi-las para uma destas exceções antes de propagá-las.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Falha de conectividade ou timeout ao acessar o backend.
final class NetworkException extends AppException {
  const NetworkException([
    String message =
        'Falha de conexão. Verifique sua internet e tente novamente.',
    Object? cause,
  ]) : super(message, cause: cause);
}

/// Usuário autenticado não tem permissão para a operação (RLS ou RBAC).
final class PermissionException extends AppException {
  const PermissionException([
    String message = 'Você não tem permissão para realizar esta ação.',
    Object? cause,
  ]) : super(message, cause: cause);
}

/// Dados enviados pelo usuário não passaram na validação de negócio.
final class ValidationException extends AppException {
  const ValidationException(super.message, {super.cause});
}

/// Recurso esperado não foi encontrado (ex.: registro removido por outro usuário).
final class NotFoundException extends AppException {
  const NotFoundException([
    String message = 'Registro não encontrado.',
    Object? cause,
  ]) : super(message, cause: cause);
}

/// Erro inesperado do servidor/backend que não se encaixa nas categorias acima.
final class ServerException extends AppException {
  const ServerException([
    String message =
        'Ocorreu um erro no servidor. Tente novamente em instantes.',
    Object? cause,
  ]) : super(message, cause: cause);
}

/// Erro não classificado — último recurso ao traduzir exceções externas.
final class UnknownException extends AppException {
  const UnknownException([
    String message = 'Ocorreu um erro inesperado.',
    Object? cause,
  ]) : super(message, cause: cause);
}

/// Erro de validação genérico retornado por uma RPC (código `PDV##` ainda
/// não mapeado especificamente pela camada `data`) — carrega a mensagem do
/// servidor. Usado por `sales` enquanto os códigos definitivos das RPCs
/// `complete_sale`/`cancel_sale` não estão disponíveis (ver
/// `SupabaseSalesRepository`).
final class SalesValidationException extends AppException {
  const SalesValidationException(super.message, {super.cause});
}

/// Funcionário tentou aplicar um desconto acima do permitido por
/// `organization_settings.max_discount_amount` sem ser `owner`.
final class InsufficientDiscountAuthorizationException extends AppException {
  const InsufficientDiscountAuthorizationException([
    String message =
        'O desconto informado excede o limite permitido para o seu papel.',
    Object? cause,
  ]) : super(message, cause: cause);
}

/// Soma dos pagamentos informados não bate com o total da venda.
final class PaymentMismatchException extends AppException {
  const PaymentMismatchException([
    String message =
        'A soma das formas de pagamento não corresponde ao total da venda.',
    Object? cause,
  ]) : super(message, cause: cause);
}

/// Venda com pagamento em dinheiro sem caixa aberto vinculado.
final class CashRegisterRequiredException extends AppException {
  const CashRegisterRequiredException([
    String message = 'É necessário um caixa aberto para vendas em dinheiro.',
    Object? cause,
  ]) : super(message, cause: cause);
}

/// Venda já está cancelada ou não pode mais ser cancelada.
final class SaleNotCancellableException extends AppException {
  const SaleNotCancellableException([
    String message = 'Esta venda não pode ser cancelada.',
    Object? cause,
  ]) : super(message, cause: cause);
}

/// Usuário não é o `owner` nem quem criou a venda — sem autoridade para
/// cancelar (CLAUDE.md seção 9, mesmo padrão de `close_cash_register`).
final class SaleCancellationUnauthorizedException extends AppException {
  const SaleCancellationUnauthorizedException([
    String message = 'Você não tem permissão para cancelar esta venda.',
    Object? cause,
  ]) : super(message, cause: cause);
}
