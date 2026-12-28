import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/employees/presentation/screens/employee_details_screen.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_master_detail.dart';
import 'package:shiftly/features/employees/presentation/widgets/employees_data_table.dart';

class EmployeeMasterDetailState extends State<EmployeeMasterDetail> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final employees = widget.employees;
    final selectedId = employees.any((e) => e.id == _selectedId)
        ? _selectedId!
        : employees.first.id;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 5,
          child: ListView(
            key: const Key('employee-list'),
            padding: const EdgeInsets.only(bottom: 30),
            children: [
              EmployeesDataTable(
                employees: employees,
                selectedEmployeeId: selectedId,
                onSelect: (e) => setState(() => _selectedId = e.id),
              ),
              if (widget.hasMore || widget.loadingMore)
                Center(
                  child: widget.loadingMore
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(),
                        )
                      : TextButton.icon(
                          key: const Key('load-more-employees'),
                          onPressed: widget.onLoadMore,
                          icon: const Icon(Icons.expand_more_rounded),
                          label: Text(context.tr('Load more')),
                        ),
                ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 4,
          child: HeroMode(
            enabled: false,
            child: AnimatedSwitcher(
              duration: motionDuration(context, 200),
              child: EmployeeDetailsScreen(
                key: ValueKey(selectedId),
                employeeId: selectedId,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
