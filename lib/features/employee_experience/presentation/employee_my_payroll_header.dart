import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';

class EmployeeMyPayrollHeader extends StatelessWidget {
  const EmployeeMyPayrollHeader({
    super.key,
    required this.payType,
    required this.hidden,
    required this.onToggleHidden,
  });

  final PayType payType;
  final bool hidden;
  final VoidCallback onToggleHidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = switch (payType) {
      PayType.daily => const Color(0xFFF59E0B),
      PayType.weekly => const Color(0xFF818CF8),
      PayType.monthly => theme.colorScheme.primary,
    };
    return Row(
      children: [
        Expanded(
          child: Text(
            context.tr('My salary & earnings'),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Chip(
          visualDensity: VisualDensity.compact,
          side: BorderSide.none,
          backgroundColor: accent.withValues(alpha: 0.14),
          label: Text(
            context.tr(payTypeLabel(payType)),
            style: theme.textTheme.labelSmall?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        IconButton(
          key: const Key('toggle-salary-visibility'),
          tooltip: context.tr(hidden ? 'Show' : 'Hide'),
          icon: Icon(
            hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: onToggleHidden,
        ),
      ],
    );
  }
}
