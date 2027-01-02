import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/features/field_tracking/domain/repositories/field_tracking_repository.dart';

import 'log_client_visit_sheet_state.dart';

class LogClientVisitSheet extends StatefulWidget {
  const LogClientVisitSheet({required this.attendanceId, super.key});

  final String attendanceId;

  @override
  State<LogClientVisitSheet> createState() => LogClientVisitSheetState();
}

Future<void> showLogClientVisitSheet(
  BuildContext context,
  String attendanceId,
) {
  final repo = context.read<FieldTrackingRepository>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => RepositoryProvider<FieldTrackingRepository>.value(
      value: repo,
      child: LogClientVisitSheet(attendanceId: attendanceId),
    ),
  );
}
