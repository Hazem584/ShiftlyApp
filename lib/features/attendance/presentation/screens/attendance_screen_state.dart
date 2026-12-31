import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/dashboard_refresh.dart';
import 'package:shiftly/core/widgets/hub_section_navigation.dart';
import 'package:shiftly/features/attendance/presentation/cubit/attendance_calendar_cubit.dart';
import 'package:shiftly/features/attendance/presentation/cubit/leave_requests_cubit.dart';
import 'package:shiftly/features/attendance/presentation/cubit/manager_attendance_cubit.dart';

import 'attendance_screen.dart';
import 'attendance_screen_content.dart';

class AttendanceScreenState extends State<AttendanceScreen> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _activateTab(_selectedTab, postFrame: true);
  }

  @override
  void didUpdateWidget(covariant AttendanceScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _selectedTab = widget.initialTab;
      _activateTab(_selectedTab);
    }
  }

  void _activateTab(int tab, {bool postFrame = false}) {
    if (tab == 0) {
      context.read<ManagerAttendanceCubit>().ensureLoaded();
    } else if (tab == 1) {
      context.read<LeaveRequestsCubit>().ensureLoaded();
    }
    void openCalendar() {
      if (!mounted) return;
      if (tab == 0) {
        context.read<AttendanceCalendarCubit>().showCurrentMonth();
      } else if (tab == 2) {
        context.read<AttendanceCalendarCubit>().open();
      }
    }

    if (postFrame) {
      WidgetsBinding.instance.addPostFrameCallback((_) => openCalendar());
    } else {
      openCalendar();
    }
  }

  Future<void> _refreshAttendance() async => Future.wait([
    context.read<ManagerAttendanceCubit>().load(refresh: true),
    context.read<AttendanceCalendarCubit>().showCurrentMonth(),
  ]);

  Future<void> _refresh() => switch (_selectedTab) {
    0 => _refreshAttendance(),
    1 => context.read<LeaveRequestsCubit>().load(refresh: true),
    _ => context.read<AttendanceCalendarCubit>().load(refresh: true),
  };

  void _selectTab(int tab) {
    setState(() => _selectedTab = tab);
    _activateTab(tab);
  }

  @override
  Widget build(BuildContext context) {
    final back = HubSectionNavigation.backButtonOf(context);
    return Scaffold(
      appBar: back == null
          ? null
          : AppBar(
              leading: back,
              title: Text(context.tr(attendanceSectionTitle(_selectedTab))),
            ),
      body: SafeArea(
        child: DashboardRefresh(
          onRefresh: _refresh,
          child: AttendanceScreenContent(
            selectedTab: _selectedTab,
            timezone: widget.timezone,
            onRefresh: _refresh,
            onSelected: _selectTab,
            showTitle: back == null,
          ),
        ),
      ),
    );
  }
}
