import 'package:flutter/material.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';

import 'correction_diff_banner.dart';
import 'correction_time_panel.dart';

class CorrectionRequestTimesSection extends StatelessWidget {
  const CorrectionRequestTimesSection({
    super.key,
    required this.request,
    required this.timezone,
  });

  final CorrectionRequest request;
  final String timezone;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final sections = [
        ('Original times', request.originalIn, request.originalOut, false),
        ('Requested times', request.requestedIn, request.requestedOut, true),
        if (request.approvedIn != null && request.approvedOut != null)
          ('Approved times', request.approvedIn, request.approvedOut, true),
      ];
      const gap = 12.0;
      final canCompare =
          constraints.maxWidth >= 600 &&
          MediaQuery.textScalerOf(context).scale(14) <= 21;
      final width = canCompare
          ? (constraints.maxWidth - gap * (sections.length - 1)) /
                sections.length
          : constraints.maxWidth;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final (title, start, end, showDuration) in sections)
                SizedBox(
                  width: width,
                  child: CorrectionTimePanel(
                    request: request,
                    timezone: timezone,
                    label: title,
                    start: start,
                    end: end,
                    showDuration: showDuration,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          CorrectionDiffBanner(request: request),
        ],
      );
    },
  );
}
