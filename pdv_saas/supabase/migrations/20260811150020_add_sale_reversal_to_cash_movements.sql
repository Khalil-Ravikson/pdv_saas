-- Adiciona o tipo 'sale_reversal' a cash_movements.type: estorno de dinheiro
-- em caixa gerado por cancel_sale (Fase 7/sales) quando a venda cancelada
-- tinha pagamento em dinheiro. Decisão confirmada com o usuário: tipo
-- dedicado em vez de reaproveitar 'adjustment', para manter o histórico do
-- caixa auditável e distinguir estornos automáticos de ajustes manuais
-- (CLAUDE.md seção 9/Caixa).
alter table cash_movements
  drop constraint cash_movements_type_check;

alter table cash_movements
  add constraint cash_movements_type_check
  check (type in ('withdrawal', 'supply', 'sale', 'sale_reversal', 'adjustment'));

alter table cash_movements
  drop constraint cash_movements_amount_sign_chk;

alter table cash_movements
  add constraint cash_movements_amount_sign_chk check (
    (type = 'withdrawal' and amount < 0)
    or (type in ('supply', 'sale') and amount > 0)
    or (type = 'sale_reversal' and amount < 0)
    or (type = 'adjustment')
  );
