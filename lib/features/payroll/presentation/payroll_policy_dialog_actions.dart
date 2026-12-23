import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

import 'payroll_policy_dialog.dart';

abstract class PayrollPolicyDialogActions extends State<PayrollPolicyDialog> {
  late String mode = widget.initial.latePolicyMode;
  late final multiplier = TextEditingController(
    text: widget.initial.lateDeductionMultiplier.toStringAsFixed(2),
  );
  late final threshold = TextEditingController(
    text: widget.initial.lateThresholdCount.toString(),
  );
  late double penaltyDays = widget.initial.latePenaltyDays;
  bool saving = false;
  String? error;

  @override
  void dispose() {
    multiplier.dispose();
    threshold.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final mult = double.tryParse(multiplier.text.trim()) ?? 1.0;
    final thresh = int.tryParse(threshold.text.trim()) ?? 3;
    if (mult < 0 || mult > 5 || thresh < 1 || thresh > 31) {
      setState(() => error = 'Enter valid policy numbers.');
      return;
    }
    if (!getIt.isRegistered<PayrollRepository>()) return;
    setState(() => (saving = true, error = null));
    try {
      await getIt<PayrollRepository>().updatePolicy(
        widget.workspaceId,
        latePolicyMode: mode,
        lateDeductionMultiplier: mult,
        lateThresholdCount: thresh,
        latePenaltyDays: penaltyDays,
      );
      if (!mounted) return;
      context.read<AttendanceReportsCubit?>()?.invalidate();
      context.read<DashboardCubit?>()?.invalidate();
      ToastService.success(context, message: 'Lateness policy updated.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(
          () => (saving = false, error = ApiErrorParser.parse(e).message),
        );
      }
    }
  }

  List<Widget> options(BuildContext context) {
    const modes = [
      ('OVERTIME_ONLY', 'Offset from overtime only'),
      ('HOURLY_RATE', 'Deduct late minutes at hourly rate'),
      ('TIERED_DAYS', 'Deduct fraction of day after late count'),
    ];
    return [
      RadioGroup<String>(
        groupValue: mode,
        onChanged: (v) {
          if (!saving && v != null) setState(() => mode = v);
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
    ];
  }
}
