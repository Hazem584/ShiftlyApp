import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/theme/manager_design.dart';
import 'package:shiftly/core/widgets/surface_card.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';

import 'correction_request_card_helpers.dart';
import 'correction_request_summary.dart';
import 'correction_request_times_section.dart';

class CorrectionRequestCard extends StatelessWidget {
  const CorrectionRequestCard({
    super.key,
    required this.request,
    required this.timezone,
    this.onApprove,
    this.onDecline,
    this.busy = false,
    this.detailed = false,
  });

  final CorrectionRequest request;
  final String timezone;
  final VoidCallback? onApprove, onDecline;
  final bool busy, detailed;

  @override
  Widget build(BuildContext context) {
    if (EmployeeDesign.applies(context) &&
        !ManagerDesign.applies(context) &&
        !detailed) {
      return buildEmployeeCorrectionTile(context, request, timezone);
    }
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          buildCorrectionRequestHeader(context, request, timezone),
          CorrectionRequestTimesSection(request: request, timezone: timezone),
          buildCorrectionRequestNotes(context, request, timezone),
          if (request.status == 'PENDING' && onApprove != null)
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: busy ? null : onApprove,
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(context.tr('Approve')),
                ),
                OutlinedButton.icon(
                  onPressed: busy ? null : onDecline,
                  icon: const Icon(Icons.close, size: 18),
                  label: Text(context.tr('Decline')),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
