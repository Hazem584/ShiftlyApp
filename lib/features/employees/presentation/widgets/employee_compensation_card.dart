import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/presentation/dialogs/employee_compensation_dialog.dart';
import 'package:shiftly/features/payroll/domain/book_repository.dart';
import 'package:shiftly/features/payroll/presentation/manager_payroll_entries_screen.dart';
import 'package:shiftly/features/payroll/presentation/rule_editor.dart';

import 'wage_card.dart';

class EmployeeCompensationCard extends StatelessWidget {
  const EmployeeCompensationCard({
    super.key,
    required this.employee,
    required this.workspaceId,
    required this.membershipId,
    required this.canEdit,
  });

  final Employee employee;
  final String workspaceId;
  final String membershipId;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, refresh) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          wageCard(context, employee, workspaceId, membershipId),
          if (canEdit)
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                TextButton.icon(
                  key: const Key('employee-payroll-entries'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ManagerPayrollEntriesScreen(
                        workspaceId: workspaceId,
                        employeeId: membershipId,
                        employeeName: employee.displayName,
                      ),
                    ),
                  ),
                  icon: const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 18,
                  ),
                  label: Text(context.tr('Advances, bonuses & penalties')),
                ),
                if (getIt.isRegistered<BookRepository>())
                  FilledButton.tonalIcon(
                    onPressed: () async {
                      final saved = await editRule(
                        context,
                        getIt<BookRepository>(),
                        workspaceId,
                        [membershipId],
                        dayKey(DateTime.now()),
                      );
                      if (saved == true && context.mounted) refresh(() {});
                    },
                    icon: const Icon(Icons.tune),
                    label: Text(context.tr('Salary and work policy')),
                  )
                else
                  TextButton.icon(
                    key: const Key('edit-employee-compensation'),
                    onPressed: () => showEmployeeCompensationDialog(
                      context,
                      workspaceId: workspaceId,
                      membershipId: membershipId,
                      employee: employee,
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(context.tr('Edit salary & rate')),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
