import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';

class EmployeePayrollHistorySheet extends StatefulWidget {
  const EmployeePayrollHistorySheet({required this.workspaceId, super.key});
  final String workspaceId;

  @override
  State<EmployeePayrollHistorySheet> createState() =>
      _EmployeePayrollHistorySheetState();
}

class _EmployeePayrollHistorySheetState
    extends State<EmployeePayrollHistorySheet> {
  PayrollEntriesBundle? _bundle;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!getIt.isRegistered<PayrollRepository>()) {
      setState(() => _loading = false);
      return;
    }
    setState(() => (_loading = true, _error = null));
    try {
      final res = await getIt<PayrollRepository>().listEntries(
        widget.workspaceId,
      );
      if (mounted) setState(() => (_bundle = res, _loading = false));
    } catch (e) {
      if (mounted) {
        setState(
          () => (_loading = false, _error = ApiErrorParser.parse(e).message),
        );
      }
    }
  }

  Future<void> _cancel(String id) async {
    try {
      await getIt<PayrollRepository>().cancelEntry(widget.workspaceId, id);
      if (!mounted) return;
      context.read<DashboardCubit?>()?.invalidate();
      await _load();
    } catch (e) {
      if (mounted) setState(() => _error = ApiErrorParser.parse(e).message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = _bundle?.policy.currency ?? 'EGP';
    final items = _bundle?.entries ?? const [];
    return SafeArea(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 540),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('Advances, bonuses & penalties'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (_loading) const AppContentLoading(rows: 2),
              if (_error != null)
                Text(
                  context.tr(_error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              if (!_loading && items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(context.tr('No payroll entries recorded yet.')),
                ),
              if (items.isNotEmpty)
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final e = items[index];
                      final sign = e.kind == 'BONUS' ? '+' : '-';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${context.tr(_kindLabel(e.kind))} · $sign${e.amount.toStringAsFixed(2)} $currency',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${e.effectiveDate} · ${context.tr(_statusLabel(e.status))}\n${e.reason}',
                        ),
                        trailing: e.status == 'PENDING'
                            ? TextButton(
                                onPressed: () => _cancel(e.id),
                                child: Text(context.tr('Cancel')),
                              )
                            : null,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _kindLabel(String k) => switch (k) {
    'BONUS' => 'Bonus',
    'PENALTY' => 'Administrative penalty',
    _ => 'Salary advance',
  };

  String _statusLabel(String s) => switch (s) {
    'APPROVED' => 'Approved',
    'REJECTED' => 'Rejected',
    _ => 'Pending',
  };
}
