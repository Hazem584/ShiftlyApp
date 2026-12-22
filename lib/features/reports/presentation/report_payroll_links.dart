import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/payroll/presentation/manager_payroll_entries_screen.dart';
import 'package:shiftly/features/payroll/presentation/payroll_policy_dialog.dart';
import 'package:shiftly/features/reports/domain/attendance_report.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

Widget reportPayrollLinks(
  BuildContext context,
  AttendanceReport report,
  AttendanceReportsState state,
  bool busy,
) {
  final cubit = context.read<AttendanceReportsCubit>();
  return Card(
    margin: EdgeInsets.zero,
    child: Column(
      children: [
        ListTile(
          key: const Key('open-payroll-entries'),
          onTap: busy
              ? null
              : () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ManagerPayrollEntriesScreen(
                        workspaceId: report.workspaceId,
                        employeeId: state.employeeId,
                        from: report.range.startKey,
                        to: report.range.endKey,
                      ),
                    ),
                  );
                  if (context.mounted &&
                      cubit.state.report == null &&
                      cubit.state.range != null &&
                      !cubit.state.loading) {
                    await cubit.load();
                  }
                },
          trailing: const Icon(Icons.chevron_right),
          leading: const Icon(Icons.account_balance_wallet_outlined),
          title: Text(context.tr('Advances, bonuses & penalties')),
        ),
        const Divider(height: 1, indent: 52),
        ListTile(
          key: const Key('open-lateness-policy'),
          onTap: busy
              ? null
              : () async {
                  final saved = await showDialog<bool>(
                    context: context,
                    builder: (_) => PayrollPolicyDialog(
                      workspaceId: report.workspaceId,
                      initial: report.policy,
                    ),
                  );
                  if (saved == true && context.mounted) await cubit.load();
                },
          trailing: const Icon(Icons.chevron_right),
          leading: const Icon(Icons.policy_outlined),
          title: Text(context.tr('Lateness policy')),
        ),
      ],
    ),
  );
}
