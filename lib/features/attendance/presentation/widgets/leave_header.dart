import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../cubit/employee_leave_requests_cubit.dart';
import 'leave_request_form_dialog.dart';

Widget leaveHeader(BuildContext context, String timezone) => Row(
  children: [
    Expanded(
      child: Text(
        context.tr('My leave requests'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
    ),
    FilledButton.icon(
      key: const Key('request-leave'),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (_) => BlocProvider.value(
          value: context.read<EmployeeLeaveRequestsCubit>(),
          child: LeaveRequestFormDialog(timezone: timezone),
        ),
      ),
      icon: const Icon(Icons.add_rounded),
      label: Text(context.tr('Request leave')),
    ),
  ],
);
