import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

class SyncedOfflineBadge extends StatelessWidget {
  const SyncedOfflineBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Colors.indigo.shade700;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_done_outlined, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            context.tr('Synced offline'),
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
