/// Regra de negócio (CLAUDE.md seção 9): `owner` cancela qualquer venda da
/// própria organização; quem não é `owner` só cancela a venda que ele mesmo
/// criou. A autoridade real está na função `cancel_sale` no banco — isto é
/// só a réplica client-side exigida pela seção 7 (nenhuma das duas camadas
/// sozinha é suficiente). Mesmo padrão de
/// `cash_register/application/cash_register_authorization.dart`.
bool canCancelSale({
  required bool isOwner,
  required String currentUserId,
  required String saleCreatedBy,
}) => isOwner || saleCreatedBy == currentUserId;
