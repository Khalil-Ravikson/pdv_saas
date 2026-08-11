import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/permission_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_view.dart';
import '../application/organization_settings_notifier.dart';
import 'validators/organization_settings_form_validators.dart';

/// Formulário simples de configurações da organização — só o limite de
/// desconto máximo por ora (CLAUDE.md seção 17). `owner`-only.
class OrganizationSettingsPage extends ConsumerStatefulWidget {
  const OrganizationSettingsPage({super.key});

  @override
  ConsumerState<OrganizationSettingsPage> createState() =>
      _OrganizationSettingsPageState();
}

class _OrganizationSettingsPageState
    extends ConsumerState<OrganizationSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _maxDiscountController = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _maxDiscountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final money = Money.tryParse(_maxDiscountController.text);
    if (money == null) return;
    await ref
        .read(organizationSettingsNotifierProvider.notifier)
        .save(maxDiscountAmount: money);
    if (!mounted) return;
    final error = ref.read(organizationSettingsNotifierProvider).error;
    if (error == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Configurações salvas.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(organizationSettingsNotifierProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureFromError(error).message)),
        );
      }
    });

    final settingsState = ref.watch(organizationSettingsNotifierProvider);
    final checker = ref.watch(permissionCheckerProvider);
    final canEdit = checker.can(Permission.settingsUpdate);

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: settingsState.when(
        loading: () => const AppLoadingView(),
        error: (error, stackTrace) => AppErrorView(
          message: failureFromError(error).message,
          onRetry: () => ref.invalidate(organizationSettingsNotifierProvider),
        ),
        data: (settings) {
          if (settings != null && !_initialized) {
            _maxDiscountController.text = settings.maxDiscountAmount.asDecimal
                .toStringAsFixed(2);
            _initialized = true;
          }
          final isSaving = settingsState.isLoading;
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Desconto máximo permitido para funcionários sem ser'
                        ' o proprietário. O servidor sempre valida este '
                        'limite, independente do que a interface mostrar.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _maxDiscountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Desconto máximo',
                          prefixText: 'R\$ ',
                        ),
                        validator: validateNonNegativeMoney,
                        enabled: canEdit && !isSaving,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (canEdit)
                        FilledButton(
                          onPressed: isSaving ? null : _save,
                          child: Text(isSaving ? 'Salvando...' : 'Salvar'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
