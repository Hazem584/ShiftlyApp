import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/departments/domain/entities/department_analytics_item.dart';
import 'package:shiftly/features/departments/domain/repositories/departments_repository.dart';

import 'manager_departments_overview_card.dart';

class ManagerDepartmentsOverviewCardState
    extends State<ManagerDepartmentsOverviewCard> {
  List<DepartmentAnalyticsItem> _items = const [];
  String? _selectedDeptId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ManagerDepartmentsOverviewCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.workspaceId != widget.workspaceId) {
      _selectedDeptId = null;
      _load();
    }
  }

  Future<void> _load() async {
    if (!getIt.isRegistered<DepartmentsRepository>()) return;
    try {
      final list = await getIt<DepartmentsRepository>().getAnalytics(widget.workspaceId);
      if (mounted) setState(() => _items = list);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final visible = _selectedDeptId == null
        ? _items
        : _items.where((d) => d.departmentId == _selectedDeptId).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Department punctuality (30d)'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(label: Text(context.tr('All')), selected: _selectedDeptId == null, onSelected: (_) => setState(() => _selectedDeptId = null)),
                  ..._items.map((d) => Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8),
                    child: FilterChip(label: Text(d.name), selected: _selectedDeptId == d.departmentId, onSelected: (_) => setState(() => _selectedDeptId = d.departmentId)),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ...visible.map((d) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text('${d.name} (${d.memberCount})', style: const TextStyle(fontWeight: FontWeight.w600))),
                    Text('${d.punctualityRate}% · ${d.lateCheckIns} ${context.tr('Late')}'),
                  ]),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(value: d.punctualityRate / 100),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}
