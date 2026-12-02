import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/features/dashboard/domain/entities/manager_dashboard_summary.dart';
import 'package:shiftly/features/workspaces/presentation/widgets/workspace_quick_invite_sheet.dart';

class ManagerSetupWizardCard extends StatefulWidget {
  const ManagerSetupWizardCard({
    required this.workspaceId,
    required this.summary,
    super.key,
  });

  final String workspaceId;
  final ManagerDashboardSummary summary;

  @override
  State<ManagerSetupWizardCard> createState() => _ManagerSetupWizardCardState();
}

class _ManagerSetupWizardCardState extends State<ManagerSetupWizardCard> {
  bool _dismissed = false;
  bool _loaded = false;

  String get _prefKey => 'shiftly_setup_wizard_dismissed_${widget.workspaceId}';

  @override
  void initState() {
    super.initState();
    _loadDismissed();
  }

  @override
  void didUpdateWidget(covariant ManagerSetupWizardCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.workspaceId != widget.workspaceId) {
      _loadDismissed();
    }
  }

  Future<void> _loadDismissed() async {
    if (widget.workspaceId.isEmpty) {
      if (mounted) setState(() => _loaded = true);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final dismissed = prefs.getBool(_prefKey) ?? false;
    if (mounted) {
      setState(() {
        _dismissed = dismissed;
        _loaded = true;
      });
    }
  }

  Future<void> _dismiss() async {
    setState(() => _dismissed = true);
    if (widget.workspaceId.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, true);
  }

  @override
  Widget build(BuildContext context) {
    final locationDone = widget.summary.workLocationsCount > 0;
    final templateDone = widget.summary.shiftTemplatesCount > 0;
    final teamDone = widget.summary.totalEmployees > 0;
    final completedCount =
        (locationDone ? 1 : 0) + (templateDone ? 1 : 0) + (teamDone ? 1 : 0);

    if (!_loaded || _dismissed || completedCount == 3) {
      return const SizedBox.shrink();
    }

    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    return Card(
      key: const Key('manager-setup-wizard-card'),
      margin: const EdgeInsets.only(bottom: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.rocket_launch_outlined,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('Setup guide'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$completedCount / 3',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: context.tr('Hide'),
                  onPressed: _dismiss,
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: completedCount / 3,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 12),
            _buildWizardStepTile(
              context,
              done: locationDone,
              icon: Icons.location_on_outlined,
              title: context.tr('Add workplace location'),
              subtitle: context.tr('Set GPS radius for employee clock-in'),
              onTap: () => context.go('/work?tab=shifts'),
            ),
            _buildWizardStepTile(
              context,
              done: templateDone,
              icon: Icons.schedule_outlined,
              title: context.tr('Create first shift template'),
              subtitle: context.tr('Define working hours and break times'),
              onTap: () => context.go('/work?tab=shifts'),
            ),
            _buildWizardStepTile(
              context,
              done: teamDone,
              icon: Icons.qr_code_2_rounded,
              title: context.tr('Invite your team'),
              subtitle: context.tr('Share WhatsApp invite link or QR code'),
              onTap: () => showWorkspaceQuickInviteSheet(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWizardStepTile(
    BuildContext context, {
    required bool done,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(
        done ? Icons.check_circle_rounded : icon,
        color: done ? Colors.green : theme.colorScheme.primary,
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          decoration: done ? TextDecoration.lineThrough : null,
          color: done ? palette.textSecondary : null,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: palette.textSecondary,
        ),
      ),
      trailing: done ? null : const Icon(Icons.chevron_right_rounded, size: 18),
      onTap: done ? null : onTap,
    );
  }
}
