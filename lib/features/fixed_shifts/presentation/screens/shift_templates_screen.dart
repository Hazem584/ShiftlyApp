import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/hub_section_navigation.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/screens/shift_templates_actions.dart';
import 'package:shiftly/features/fixed_shifts/presentation/screens/shift_templates_body.dart';
import 'package:shiftly/features/fixed_shifts/presentation/utils/shift_templates_formatters.dart';

class ShiftTemplatesScreen extends StatefulWidget {
  const ShiftTemplatesScreen({this.workspaceName, this.timezone, super.key});

  final String? workspaceName;
  final String? timezone;

  @override
  State<ShiftTemplatesScreen> createState() => _ShiftTemplatesScreenState();
}

class _ShiftTemplatesScreenState extends State<ShiftTemplatesScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Scaffold(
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
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: palette.field,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.borderColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTabPill(
                        context,
                        index: 0,
                        icon: Icons.schedule_rounded,
                        label: context.tr('Shifts'),
                      ),
                    ),
                    Expanded(
                      child: _buildTabPill(
                        context,
                        index: 1,
                        icon: Icons.place_outlined,
                        label: context.tr('Locations & GPS'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_tab == 0) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(context.tr('Active')),
                      selected: !state.includeArchived,
                      onSelected: (_) => context
                          .read<ManagerTemplatesCubit>()
                          .load(includeArchived: false),
                    ),
                    ChoiceChip(
                      key: const Key('show-archived-templates'),
                      label: Text(context.tr('Archived')),
                      selected: state.includeArchived,
                      onSelected: (value) => context
                          .read<ManagerTemplatesCubit>()
                          .load(includeArchived: value),
                    ),
                  ],
                ),
              ),
              Expanded(child: buildShiftTemplatesBody(context, state)),
            ] else
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                  child: buildWorkspaceLocationsView(context),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: _tab == 0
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

  Widget _buildTabPill(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String label,
  }) {
    final selected = _tab == index;
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _tab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? palette.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected
                    ? theme.colorScheme.primary
                    : palette.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? theme.colorScheme.primary
                        : palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
