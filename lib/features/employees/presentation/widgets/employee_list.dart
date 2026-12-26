import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_list_row.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_master_detail.dart';
import 'package:shiftly/features/employees/presentation/widgets/employees_data_table.dart';

class EmployeeList extends StatelessWidget {
  const EmployeeList({
    required this.employees,
    required this.onRefresh,
    this.hasMore = false,
    this.loadingMore = false,
    this.onLoadMore,
    super.key,
  });
  final List<Employee> employees;
  final RefreshCallback onRefresh;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback? onLoadMore;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    color: AppPalette.of(context).ink,
    onRefresh: onRefresh,
    child: LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1080 &&
            constraints.maxHeight >= 460 &&
            employees.isNotEmpty) {
          return EmployeeMasterDetail(
            employees: employees,
            hasMore: hasMore,
            loadingMore: loadingMore,
            onLoadMore: onLoadMore,
          );
        }
        if (constraints.maxWidth >= 900) {
          return ListView(
            key: const Key('employee-list'),
            padding: const EdgeInsets.only(bottom: 30),
            children: [
              EmployeesDataTable(employees: employees),
              if (hasMore || loadingMore)
                Center(
                  child: loadingMore
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(),
                        )
                      : TextButton.icon(
                          key: const Key('load-more-employees'),
                          onPressed: onLoadMore,
                          icon: const Icon(Icons.expand_more_rounded),
                          label: Text(context.tr('Load more')),
                        ),
                ),
            ],
          );
        }
        final columns =
            constraints.maxWidth >= 1000 &&
                MediaQuery.textScalerOf(context).scale(14) < 22
            ? 2
            : 1;
        final rows = (employees.length / columns).ceil();
        return ListView.separated(
          key: const Key('employee-list'),
          padding: const EdgeInsets.fromLTRB(18, 2, 18, 30),
          itemCount: rows + ((hasMore || loadingMore) ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, index) {
            if (index < rows) {
              return buildEmployeeListRow(employees, index, columns);
            }
            return Center(
              child: loadingMore
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(),
                    )
                  : TextButton.icon(
                      key: const Key('load-more-employees'),
                      onPressed: onLoadMore,
                      icon: const Icon(Icons.expand_more_rounded),
                      label: Text(context.tr('Load more')),
                    ),
            );
          },
        );
      },
    ),
  );
}
