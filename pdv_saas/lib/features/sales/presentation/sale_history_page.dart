import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../application/sale_history_notifier.dart';
import '../domain/entities/sale.dart';
import 'sale_detail_page.dart';

class SaleHistoryPage extends ConsumerWidget {
  const SaleHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesAsync = ref.watch(saleHistoryNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico de vendas')),
      body: salesAsync.when(
        loading: () => const AppLoadingView(),
        error: (error, stackTrace) => AppErrorView(
          message: failureFromError(error).message,
          onRetry: () => ref.invalidate(saleHistoryNotifierProvider),
        ),
        data: (sales) {
          if (sales.isEmpty) {
            return const AppEmptyView(
              message: 'Nenhuma venda registrada ainda.',
              icon: Icons.receipt_long_outlined,
            );
          }
          return ListView.builder(
            itemCount: sales.length,
            itemBuilder: (context, index) => _SaleTile(sale: sales[index]),
          );
        },
      ),
    );
  }
}

class _SaleTile extends StatelessWidget {
  const _SaleTile({required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) {
    final isCancelled = sale.status == SaleStatus.cancelled;
    return ListTile(
      leading: Icon(
        isCancelled ? Icons.cancel_outlined : Icons.check_circle_outline,
        color: isCancelled ? Theme.of(context).colorScheme.error : Colors.green,
      ),
      title: Text(sale.total.format()),
      subtitle: Text(sale.createdAt.toLocal().toString()),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => SaleDetailPage(sale: sale)),
      ),
    );
  }
}
