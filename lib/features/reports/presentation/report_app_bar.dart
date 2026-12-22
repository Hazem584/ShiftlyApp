import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/hub_section_navigation.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

PreferredSizeWidget reportAppBar(BuildContext context, bool exporting) =>
    AppBar(
      leading: HubSectionNavigation.backButtonOf(context),
      title: Text(context.tr('Reports & payroll')),
      actions: [
        BlocBuilder<AttendanceReportsCubit, AttendanceReportsState>(
          builder: (context, s) => IconButton(
            tooltip: context.tr('Refresh'),
            onPressed: s.loading || exporting
                ? null
                : () => context.read<AttendanceReportsCubit>().load(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ),
      ],
    );
