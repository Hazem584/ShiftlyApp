import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';

Widget trendChart(BuildContext ctx, PayData data) {
  final theme = Theme.of(ctx);
  final peak = data.values.fold<num>(1, (a, b) => a > b ? a : b);
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text(
            ctx.tr('Disbursements • six months'),
            style: theme.textTheme.titleMedium,
          ),
          for (final e in data.entries)
            Row(
              children: [
                Text(e.key),
                const SizedBox(width: 10),
                Expanded(
                  child: LinearProgressIndicator(
                    value: e.value / peak,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 10),
                Text(cash(e.value / 100)),
              ],
            ),
        ],
      ),
    ),
  );
}
