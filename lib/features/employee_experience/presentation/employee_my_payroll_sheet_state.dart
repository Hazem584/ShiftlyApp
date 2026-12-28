import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_my_payroll_header.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_my_payroll_hero.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_my_payroll_sheet.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_actions.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_breakdown_sheet.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_row.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_row_tile.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_rows.dart';
import 'package:shiftly/features/payroll/presentation/employee_payroll_history_sheet.dart';

class EmployeeMyPayrollSheetState extends State<EmployeeMyPayrollSheet> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    final daily = s.effectiveDailyRate;
    final wsId = context
        .read<SessionCoordinator?>()
        ?.state
        .activeMembership
        ?.workspace
        .id;
    final monthDate =
        DateTime.tryParse(widget.dashboard?.date ?? '') ?? DateTime.now();
    String money(double v) =>
        _hidden ? '••••••' : '${v.toStringAsFixed(2)} ${s.currency}';
    final rows = payrollRows(context, s, daily, hidden: _hidden);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EmployeeMyPayrollHeader(
              payType: s.payType,
              hidden: _hidden,
              onToggleHidden: () {
                hapticSelection();
                setState(() => _hidden = !_hidden);
              },
            ),
            const SizedBox(height: 12),
            EmployeeMyPayrollHero(summary: s, money: money, hidden: _hidden),
            const SizedBox(height: 12),
            for (final r in rows)
              EmployeePayrollRowTile(
                row: r,
                onTap: r.breakdown == null
                    ? null
                    : () => _open(r.breakdown!, wsId, monthDate, daily),
              ),
            const SizedBox(height: 14),
            payrollActions(context, s, widget.dashboard, daily),
          ],
        ),
      ),
    );
  }

  void _open(
    PayrollBreakdownKind kind,
    String? wsId,
    DateTime monthDate,
    double daily,
  ) {
    hapticSelection();
    if (kind == PayrollBreakdownKind.entries && wsId != null) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => EmployeePayrollHistorySheet(workspaceId: wsId),
      );
      return;
    }
    showEmployeePayrollBreakdownSheet(
      context,
      kind: kind,
      summary: widget.summary,
      workspaceId: wsId,
      monthDate: monthDate,
      dailyRate: daily,
      hidden: _hidden,
    );
  }
}
