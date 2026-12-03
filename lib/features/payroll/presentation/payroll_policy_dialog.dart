import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

class PayrollPolicyDialog extends StatefulWidget {
  const PayrollPolicyDialog({
    required this.workspaceId,
    required this.initial,
    super.key,
  });

  final String workspaceId;
  final WorkspacePayrollPolicy initial;

  @override
  State<PayrollPolicyDialog> createState() => _PayrollPolicyDialogState();
}

class _PayrollPolicyDialogState extends State<PayrollPolicyDialog> {
  late String _mode = widget.initial.latePolicyMode;
  late final _multiplier = TextEditingController(
    text: widget.initial.lateDeductionMultiplier.toStringAsFixed(2),
  );
  late final _threshold = TextEditingController(
    text: widget.initial.lateThresholdCount.toString(),
  );
  late double _penaltyDays = widget.initial.latePenaltyDays;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _multiplier.dispose();
    _threshold.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final mult = double.tryParse(_multiplier.text.trim()) ?? 1.0;
    final thresh = int.tryParse(_threshold.text.trim()) ?? 3;
    if (mult < 0 || mult > 5 || thresh < 1 || thresh > 31) {
      setState(() => _error = 'Enter valid policy numbers.');
      return;
    }
    if (!getIt.isRegistered<PayrollRepository>()) return;
    setState(() => (_saving = true, _error = null));
    try {
      await getIt<PayrollRepository>().updatePolicy(
        widget.workspaceId,
        latePolicyMode: _mode,
        lateDeductionMultiplier: mult,
        lateThresholdCount: thresh,
        latePenaltyDays: _penaltyDays,
      );
      if (!mounted) return;
      context.read<AttendanceReportsCubit?>()?.invalidate();
      context.read<DashboardCubit?>()?.invalidate();
      ToastService.success(context, message: 'Lateness policy updated.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(
          () => (_saving = false, _error = ApiErrorParser.parse(e).message),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const modes = [
      ('OVERTIME_ONLY', 'Offset from overtime only'),
      ('HOURLY_RATE', 'Deduct late minutes at hourly rate'),
      ('TIERED_DAYS', 'Deduct fraction of day after late count'),
    ];
    return AlertDialog(
      title: Text(context.tr('Lateness policy')),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RadioGroup<String>(
                groupValue: _mode,
                onChanged: (v) {
                  if (!_saving && v != null) setState(() => _mode = v);
                },
                child: Column(
                  children: [
                    for (final m in modes)
                      RadioListTile<String>(
                        contentPadding: EdgeInsets.zero,
                        value: m.$1,
                        title: Text(context.tr(m.$2)),
                      ),
                  ],
                ),
              ),
              if (_mode == 'HOURLY_RATE') ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _multiplier,
                  enabled: !_saving,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: context.tr(
                      'Lateness multiplier (e.g. 1.0 or 1.5)',
                    ),
                  ),
                ),
              ],
              if (_mode == 'TIERED_DAYS') ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _threshold,
                  enabled: !_saving,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.tr('Every N late arrivals in month'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(context.tr('Deduct from daily rate:')),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final d in [
                      (0.25, '0.25 day'),
                      (0.50, '0.5 day'),
                      (1.00, '1 full day'),
                    ])
                      ChoiceChip(
                        label: Text(context.tr(d.$2)),
                        selected: (_penaltyDays - d.$1).abs() < 0.01,
                        onSelected: _saving
                            ? null
                            : (_) => setState(() => _penaltyDays = d.$1),
                      ),
                  ],
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  context.tr(_error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          key: const Key('save-lateness-policy'),
          onPressed: _saving ? null : _save,
          child: Text(context.tr(_saving ? 'Saving…' : 'Save')),
        ),
      ],
    );
  }
}
