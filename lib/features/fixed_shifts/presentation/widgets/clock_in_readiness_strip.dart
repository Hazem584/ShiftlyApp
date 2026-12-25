import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/template_eligibility.dart';

class ClockInReadinessStrip extends StatelessWidget {
  const ClockInReadinessStrip({required this.eligibility, super.key});

  final TemplateEligibility eligibility;

  Widget _pill(BuildContext context, IconData icon, String label, Color tone) =>
      MergeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: tone),
              const SizedBox(width: 5),
              Text(
                context.tr(label),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: tone, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ready = eligibility.authorizedOccurrences.any((e) => e.canClockIn);
    final hasGeo = eligibility.geofenceMode != 'OFF';
    final hasSelfie = eligibility.selfieMode != 'OFF';
    return Wrap(
      key: const Key('clock-in-readiness-strip'),
      spacing: 8,
      runSpacing: 6,
      children: [
        _pill(
          context,
          ready ? Icons.check_circle_outline_rounded : Icons.schedule_outlined,
          ready ? 'Ready to clock in' : 'Window closed',
          ready ? const Color(0xFF34D399) : colors.onSurfaceVariant,
        ),
        _pill(
          context,
          hasGeo ? Icons.location_on_outlined : Icons.public_outlined,
          hasGeo ? 'Location check' : 'Any location',
          hasGeo ? const Color(0xFFF59E0B) : colors.onSurfaceVariant,
        ),
        if (hasSelfie)
          _pill(
            context,
            Icons.camera_alt_outlined,
            'Selfie required',
            const Color(0xFF818CF8),
          ),
      ],
    );
  }
}
