import 'package:flutter/material.dart';

class ManagerActionLinkHeader extends StatelessWidget {
  const ManagerActionLinkHeader({
    required this.icon,
    required this.accent,
    required this.count,
    super.key,
  });

  final IconData icon;
  final Color accent;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 20, color: accent),
        ),
        const Spacer(),
        if (count > 0)
          Container(
            margin: const EdgeInsetsDirectional.only(end: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: text.labelSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        Icon(
          Icons.chevron_right_rounded,
          size: 19,
          color: colors.onSurfaceVariant,
        ),
      ],
    );
  }
}
