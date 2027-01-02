import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/employees/presentation/cubit/employee_details_cubit.dart';

class EmployeeFieldTrackingCard extends StatelessWidget {
  const EmployeeFieldTrackingCard({
    required this.employee,
    required this.workspaceId,
    required this.membershipId,
    this.onChanged,
    super.key,
  });

  final Employee employee;
  final String workspaceId, membershipId;
  final Future<void> Function(bool enabled)? onChanged;

  Future<void> _toggle(BuildContext context, bool enabled) async {
    if (onChanged != null) return onChanged!(enabled);
    await context.read<EmployeeRepository>().setFieldTracking(
      workspaceId: workspaceId,
      membershipId: membershipId,
      enabled: enabled,
    );
    if (!context.mounted) return;
    await context.read<EmployeeDetailsCubit>().load(
      workspaceId: workspaceId,
      membershipId: membershipId,
      retain: true,
    );
  }

  @override
  Widget build(BuildContext context) => SurfaceCard(
    key: const Key('employee-field-tracking-card'),
    child: SwitchListTile.adaptive(
      key: const Key('employee-field-tracking-toggle'),
      contentPadding: EdgeInsets.zero,
      secondary: const Icon(Icons.route_outlined),
      title: Text(context.tr('Field employee tracking')),
      subtitle: Text(
        context.tr('Track live route and client visits during active shifts'),
      ),
      value: employee.fieldTrackingEnabled,
      onChanged: (enabled) => _toggle(context, enabled),
    ),
  );
}
