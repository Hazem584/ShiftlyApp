import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'animated_band.dart';

class PayrollBands extends StatelessWidget {
  const PayrollBands({
    required this.base,
    required this.overtime,
    required this.bonus,
    required this.deductions,
    this.onHero = false,
    super.key,
  });
  final double base, overtime, bonus, deductions;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final income = base + overtime + bonus;
    final scale = max(income, deductions);
    if (scale <= 0 ||
        [base, overtime, bonus, deductions].any((v) => v < 0 || !v.isFinite)) {
      return const SizedBox.shrink();
    }
    final lightInk = onHero || Theme.of(context).brightness == Brightness.dark;
    final track = lightInk ? Colors.white12 : Colors.black12;
    final items = [
      (
        'Base pay',
        base,
        lightInk ? Colors.indigo.shade200 : Colors.indigo.shade600,
      ),
      (
        'Overtime pay',
        overtime,
        lightInk ? Colors.teal.shade200 : Colors.teal.shade700,
      ),
      (
        'Bonuses',
        bonus,
        lightInk ? Colors.amber.shade200 : Colors.orange.shade900,
      ),
      (
        'Total deductions',
        deductions,
        lightInk ? Colors.red.shade200 : Colors.red.shade800,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          AnimatedBand([
            for (final (_, v, c) in items.take(3)) (v / scale, c),
          ], track: track),
          if (deductions > 0) ...[
            const SizedBox(height: 5),
            AnimatedBand([(deductions / scale, items.last.$3)], track: track),
          ],
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              for (final (label, v, c) in items)
                if (v > 0)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '● ',
                          style: TextStyle(color: c),
                        ),
                        TextSpan(text: context.tr(label)),
                      ],
                    ),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: onHero ? Colors.white : null),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}
