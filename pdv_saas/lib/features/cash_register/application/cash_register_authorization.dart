import '../../organization/domain/entities/organization_membership.dart';
import '../domain/entities/cash_register.dart';

/// Regra de negócio (CLAUDE.md seção 9, decisão da Fase 5): `owner` fecha
/// qualquer caixa da própria organização; `employee` só fecha o caixa que
/// ele mesmo abriu. A autoridade real está na função `close_cash_register`
/// no banco — isto é só a réplica client-side exigida pela seção 7 (nenhuma
/// das duas camadas sozinha é suficiente). Usada tanto pelo notifier de
/// fechamento quanto pela UI, para não duplicar a regra.
bool canCloseCashRegister({
  required CashRegister register,
  required OrgRole role,
  required String userId,
}) => role == OrgRole.owner || register.openedBy == userId;
