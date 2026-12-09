import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';

import 'holiday_policy_card.dart';
import 'public_holiday_card.dart';

class HolidaysPageContent extends StatelessWidget {
  const HolidaysPageContent({
    super.key,
    required this.isManager,
    required this.loading,
    required this.busy,
    required this.error,
    required this.policy,
    required this.holidays,
    required this.onRefresh,
    required this.onCreate,
    required this.onChanged,
    required this.onSave,
    required this.onImport,
    required this.onDelete,
  });

  final bool isManager, loading, busy;
  final String? error;
  final HolidayPolicyModel policy;
  final List<PublicHolidayModel> holidays;
  final Future<void> Function() onRefresh;
  final VoidCallback onCreate, onSave, onImport;
  final ValueChanged<HolidayPolicyModel> onChanged;
  final ValueChanged<PublicHolidayModel> onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Public holidays'))),
      floatingActionButton: isManager
          ? FloatingActionButton.extended(
              onPressed: busy ? null : onCreate,
              icon: const Icon(Icons.event_available_outlined),
              label: Text(context.tr('Add holiday')),
            )
          : null,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Column(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (loading)
                      const AppContentLoading(rows: 4)
                    else if (error case final message?) ...[
                      Text(
                        context.tr(message),
                        style: TextStyle(color: colors.error),
                      ),
                      OutlinedButton(
                        onPressed: onRefresh,
                        child: Text(context.tr('Retry')),
                      ),
                    ] else ...[
                      if (isManager)
                        HolidayPolicyCard(
                          policy: policy,
                          busy: busy,
                          onChanged: onChanged,
                          onSave: onSave,
                          onImport: onImport,
                        ),
                      if (holidays.isEmpty)
                        SurfaceCard(
                          child: Text(context.tr('No public holidays yet.')),
                        ),
                      for (final holiday in holidays)
                        buildPublicHolidayCard(
                          context,
                          holiday,
                          isManager: isManager,
                          onDelete: busy ? null : () => onDelete(holiday),
                        ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
