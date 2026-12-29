import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/busy_indicator.dart';
import 'package:shiftly/features/attendance/presentation/cubit/leave_requests_cubit.dart';

Widget loadMoreRequests(BuildContext context, bool busy) => OutlinedButton(
  onPressed: busy ? null : context.read<LeaveRequestsCubit>().loadMore,
  child: busy
      ? const SizedBox.square(dimension: 20, child: BusyIndicator())
      : Text(context.tr('Load more')),
);
