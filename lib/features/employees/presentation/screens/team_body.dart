import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/widgets/empty_state.dart';
import 'package:shiftly/features/employees/presentation/cubit/employees_cubit.dart';
import 'package:shiftly/features/employees/presentation/screens/employees_loaded_body.dart';
import 'package:shiftly/features/employees/presentation/widgets/employees_loading.dart';

Widget teamBody(
  BuildContext context,
  EmployeesState state,
  VoidCallback invite,
) => switch (state) {
  EmployeesLoading() => const EmployeesLoadingView(),
  EmployeesError(:final message) => EmptyState(
    icon: Icons.cloud_off_outlined,
    title: context.tr('Could not load employees'),
    message: message,
    action: FilledButton(
      onPressed: context.read<EmployeesCubit>().load,
      child: Text(context.tr('Retry')),
    ),
  ),
  EmployeesLoaded() => EmployeesLoadedBody(state: state, onInvite: invite),
  _ => const SizedBox.shrink(),
};

Future<void> openAddEmployee(BuildContext context) async {
  final added = await context.push<bool>('/employees/add');
  if (added == true && context.mounted) {
    ToastService.success(context, message: 'Invitation created successfully');
  }
}
