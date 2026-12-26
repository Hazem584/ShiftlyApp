import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

class ManagerTasksBulkBar extends StatelessWidget {
  const ManagerTasksBulkBar({
    super.key,
    required this.count,
    required this.busy,
    required this.onApproveAll,
  });

  final int count;
  final bool busy;
  final VoidCallback onApproveAll;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.done_all_rounded, size: 20, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$count ${context.tr('Pending')}',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          FilledButton.tonalIcon(
            key: const Key('manager-inbox-approve-all'),
            onPressed: busy ? null : onApproveAll,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: Text(context.tr('Approve all')),
          ),
        ],
      ),
    );
  }
}
