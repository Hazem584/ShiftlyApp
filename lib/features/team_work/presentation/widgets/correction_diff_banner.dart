import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';

class CorrectionDiffBanner extends StatelessWidget {
  const CorrectionDiffBanner({required this.request, super.key});

  final CorrectionRequest request;

  String _fmt(Duration d) {
    final mins = d.inMinutes.abs();
    final h = mins ~/ 60;
    final m = mins % 60;
    final sign = d.isNegative ? '-' : '+';
    return h > 0 ? '$sign${h}h ${m}m' : '$sign${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final orig = request.originalIn != null && request.originalOut != null
        ? request.originalOut!.difference(request.originalIn!)
        : null;
    final req = request.requestedOut.difference(request.requestedIn);
    final diff = orig == null ? null : req - orig;
    final hasChange = diff != null && diff.inMinutes != 0;
    final tone = diff == null
        ? colors.primary
        : !hasChange
        ? colors.onSurfaceVariant
        : diff.isNegative
        ? colors.error
        : const Color(0xFF34D399);
    final valueText = diff == null
        ? _fmt(req)
        : !hasChange
        ? context.tr('No change')
        : _fmt(diff);
    return Container(
      key: const Key('correction-diff-banner'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tone.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.compare_arrows_rounded, size: 18, color: tone),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.tr('Difference'),
              style: theme.textTheme.labelLarge?.copyWith(color: tone),
            ),
          ),
          Text(
            valueText,
            style: theme.textTheme.titleSmall?.copyWith(
              color: tone,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
