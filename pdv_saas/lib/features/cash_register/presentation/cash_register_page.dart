import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failure.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_checker.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../../auth/application/auth_notifier.dart';
import '../../organization/application/organization_membership_notifier.dart';
import '../application/cash_movement_list_notifier.dart';
import '../application/cash_register_authorization.dart';
import '../application/current_cash_register_notifier.dart';
import '../domain/entities/cash_movement.dart';
import '../domain/entities/cash_register.dart';

class CashRegisterPage extends ConsumerWidget {
  const CashRegisterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registerAsync = ref.watch(currentCashRegisterNotifierProvider);
    final checker = ref.watch(permissionCheckerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Caixa')),
      body: registerAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, stackTrace) => AppErrorView(
          message: failureFromError(error).message,
          onRetry: () => ref.invalidate(currentCashRegisterNotifierProvider),
        ),
        data: (register) {
          if (register == null) {
            return _NoRegisterView(canOpen: checker.can(Permission.cashOpen));
          }
          return _OpenRegisterView(register: register, checker: checker);
        },
      ),
    );
  }
}

class _NoRegisterView extends StatelessWidget {
  const _NoRegisterView({required this.canOpen});

  final bool canOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Expanded(
          child: AppEmptyView(
            message: 'Nenhum caixa aberto nesta unidade.',
            icon: Icons.point_of_sale_outlined,
          ),
        ),
        if (canOpen)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: FilledButton(
              onPressed: () => context.push(AppRoutes.openCashRegister),
              child: const Text('Abrir caixa'),
            ),
          ),
      ],
    );
  }
}

class _OpenRegisterView extends ConsumerWidget {
  const _OpenRegisterView({required this.register, required this.checker});

  final CashRegister register;
  final PermissionChecker checker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movementsAsync = ref.watch(cashMovementListNotifierProvider);
    final membership = ref.watch(organizationMembershipNotifierProvider).value;
    final userId = ref.watch(authNotifierProvider).value?.userId;
    final canClose =
        checker.can(Permission.cashClose) &&
        membership != null &&
        userId != null &&
        canCloseCashRegister(
          register: register,
          role: membership.role,
          userId: userId,
        );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Aberto em ${register.openedAt.toLocal()}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                'Valor de abertura: ${register.openingBalance.format()}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            if (checker.can(Permission.cashWithdraw))
              OutlinedButton(
                onPressed: () => context.push(AppRoutes.cashWithdrawal),
                child: const Text('Sangria'),
              ),
            if (checker.can(Permission.cashSupply))
              OutlinedButton(
                onPressed: () => context.push(AppRoutes.cashSupply),
                child: const Text('Suprimento'),
              ),
            if (canClose)
              FilledButton(
                onPressed: () => context.push(AppRoutes.closeCashRegister),
                child: const Text('Fechar caixa'),
              ),
          ],
        ),
        const Divider(),
        Expanded(
          child: movementsAsync.when(
            loading: () => const AppLoadingView(),
            error: (error, stackTrace) => AppErrorView(
              message: failureFromError(error).message,
              onRetry: () => ref.invalidate(cashMovementListNotifierProvider),
            ),
            data: (movements) {
              if (movements.isEmpty) {
                return const AppEmptyView(
                  message: 'Nenhuma movimentação registrada ainda.',
                );
              }
              return ListView.builder(
                itemCount: movements.length,
                itemBuilder: (context, index) =>
                    _MovementTile(movement: movements[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MovementTile extends StatelessWidget {
  const _MovementTile({required this.movement});

  final CashMovement movement;

  @override
  Widget build(BuildContext context) {
    final isNegative = movement.amount.cents < 0;
    return ListTile(
      leading: Icon(
        isNegative ? Icons.arrow_downward : Icons.arrow_upward,
        color: isNegative ? Theme.of(context).colorScheme.error : Colors.green,
      ),
      title: Text(movement.amount.format()),
      subtitle: Text(movement.reason ?? _labelFor(movement.type)),
    );
  }

  String _labelFor(CashMovementType type) => switch (type) {
    CashMovementType.withdrawal => 'Sangria',
    CashMovementType.supply => 'Suprimento',
    CashMovementType.sale => 'Venda',
    CashMovementType.saleReversal => 'Estorno de venda',
    CashMovementType.adjustment => 'Ajuste',
  };
}
