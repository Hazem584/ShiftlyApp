import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/widgets/hub_section_navigation.dart';
import 'package:shiftly/core/widgets/keep_alive_tab.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/screens/shift_templates_actions.dart';
import 'package:shiftly/features/fixed_shifts/presentation/screens/shift_templates_body.dart';
import 'package:shiftly/features/fixed_shifts/presentation/screens/shift_templates_screen.dart';
import 'package:shiftly/features/fixed_shifts/presentation/utils/shift_templates_formatters.dart';

import 'shift_templates_filter_tab.dart';

class ShiftTemplatesScreenState extends State<ShiftTemplatesScreen>
    with SingleTickerProviderStateMixin<ShiftTemplatesScreen> {
  late final TabController _tabController =
      TabController(length: 2, vsync: this)..addListener(() {
        if (mounted) setState(() {});
      });

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: HubSectionNavigation.backButtonOf(context),
      title: Text(context.tr('Shift templates')),
      actions: [
        IconButton(
          tooltip: context.tr('Refresh'),
          onPressed: () =>
              context.read<ManagerTemplatesCubit>().load(refresh: true),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
      bottom: TabBar(
        controller: _tabController,
        tabs: [
          Tab(text: context.tr('Shifts')),
          Tab(text: context.tr('Locations & GPS')),
        ],
      ),
    ),
    body: BlocConsumer<ManagerTemplatesCubit, ManagerTemplatesState>(
      listenWhen: (a, b) => a.failure != b.failure && b.failure != null,
      listener: (context, state) => ToastService.error(
        context,
        message: shiftTemplatesScreenSupportMessage(
          state.failure!.message,
          state.failure!.requestId,
        ),
      ),
      builder: (context, state) => ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {
            ...ScrollConfiguration.of(context).dragDevices,
            PointerDeviceKind.mouse,
          },
        ),
        child: TabBarView(
          physics: const PageScrollPhysics(),
          controller: _tabController,
          children: [
            KeepAliveTab(child: buildShiftsTab(context, state)),
            KeepAliveTab(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                child: buildWorkspaceLocationsView(context),
              ),
            ),
          ],
        ),
      ),
    ),
    bottomNavigationBar: _tabController.index == 0
        ? SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: FilledButton.icon(
                key: const Key('create-shift-template'),
                onPressed: () => openShiftTemplateEditor(context),
                icon: const Icon(Icons.add_rounded),
                label: Text(context.tr('Create template')),
              ),
            ),
          )
        : null,
  );
}
