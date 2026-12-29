import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';

import 'task_people.dart';

class TaskPeopleState extends State<TaskPeople> {
  late final people = {for (final e in widget.initial) e.id: e};
  int page = 0;
  bool loading = false, failed = false, more = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (loading || !more) return;
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final result = await getIt<EmployeeRepository>().listEmployees(
        workspaceId: widget.ws,
        status: EmployeeStatusFilter.active,
        page: page + 1,
        limit: 50,
      );
      if (!mounted) return;
      for (final e in result.data.where(
        (e) => e.role == EmployeeRole.employee,
      )) {
        people[e.id] = e;
      }
      page++;
      more = page < result.totalPages && result.data.isNotEmpty;
    } catch (_) {
      failed = true;
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final e in people.values)
        FilterChip(
          label: Text(e.displayName),
          selected: widget.selected.contains(e.id),
          onSelected:
              widget.saving ||
                  (!widget.selected.contains(e.id) &&
                      widget.selected.length >= 50)
              ? null
              : (v) {
                  if (v) {
                    widget.selected.add(e.id);
                  } else {
                    widget.selected.remove(e.id);
                  }
                  widget.refresh();
                },
        ),
      if (loading)
        const CircularProgressIndicator()
      else if (more)
        TextButton(
          onPressed: load,
          child: Text(context.tr(failed ? 'Retry' : 'Load more')),
        )
      else if (people.isEmpty)
        Text(context.tr('No active employees.')),
    ],
  );
}
