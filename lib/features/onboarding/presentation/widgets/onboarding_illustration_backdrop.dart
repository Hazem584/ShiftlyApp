import 'package:flutter/material.dart';

Widget onboardingIllustrationBackdrop(
  BuildContext context, {
  required Widget medallion,
}) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final dark = theme.brightness == Brightness.dark;
  final height = (MediaQuery.sizeOf(context).height * 0.32).clamp(145.0, 276.0);
  return ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: colors.primary.withValues(alpha: dark ? 0.28 : 0.14),
        ),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            colors.primaryContainer,
            colors.primary.withValues(alpha: dark ? 0.28 : 0.16),
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          PositionedDirectional(
            top: -28,
            end: -20,
            child: _orb(126, colors.primary.withValues(alpha: 0.14)),
          ),
          PositionedDirectional(
            bottom: -36,
            start: -24,
            child: _orb(150, colors.surface.withValues(alpha: 0.22)),
          ),
          medallion,
        ],
      ),
    ),
  );
}

Widget onboardingIllustrationMedallion(BuildContext context, IconData icon) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final dark = theme.brightness == Brightness.dark;
  return Container(
    width: 108,
    height: 108,
    decoration: BoxDecoration(
      color: colors.surface.withValues(alpha: dark ? 0.88 : 0.92),
      shape: BoxShape.circle,
      border: Border.all(
        color: colors.primary.withValues(alpha: 0.22),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: colors.primary.withValues(alpha: dark ? 0.24 : 0.14),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: Icon(icon, size: 54, color: colors.primary),
  );
}

Widget _orb(double size, Color color) => Container(
  width: size,
  height: size,
  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
);
