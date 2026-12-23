import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../cubit/salary_expenses_cubit.dart';

Future<void> previewCopy(BuildContext context, SalaryExpensesCubit c) async {
  final s = c.state, prev = DateTime(s.year, s.month - 1);
  if (prev.year < 2020) return;
  final selected = <String>{};
  final source = c.repository.list(c.workspaceId, prev.year, prev.month);
  final ids = await showModalBottomSheet<List<String>>(
    context: context,
    builder: (ctx) => FutureBuilder(
      future: source,
      builder: (ctx, result) {
        if (result.hasError) {
          return Center(child: Text(ctx.tr('Unable to load expenses')));
        }
        if (!result.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final copied = s.items.map((e) => e.copiedFrom).toSet();
        final rows = result.data!.items
            .where((e) => e.seriesId == null && !copied.contains(e.id))
            .toList();
        if (rows.isEmpty) return Center(child: Text(ctx.tr('No new expenses')));
        return StatefulBuilder(
          builder: (ctx, set) {
            final total = rows
                .where((e) => selected.contains(e.id))
                .fold<int>(0, (v, e) => v + cents(e.amount));
            return SafeArea(
              child: Column(
                children: [
                  CheckboxListTile(
                    title: Text(ctx.tr('Copy previous month')),
                    subtitle: Text(ctx.tr('Recurring items excluded')),
                    value: selected.length == rows.length,
                    onChanged: (v) => set(() {
                      selected.clear();
                      if (v == true) selected.addAll(rows.map((e) => e.id));
                    }),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: rows.length,
                      itemBuilder: (_, i) {
                        final e = rows[i];
                        return CheckboxListTile(
                          title: Text(e.title),
                          subtitle: Text(s.money(e.amount)),
                          value: selected.contains(e.id),
                          onChanged: (v) => set(
                            () => v == true
                                ? selected.add(e.id)
                                : selected.remove(e.id),
                          ),
                        );
                      },
                    ),
                  ),
                  FilledButton(
                    onPressed: selected.isEmpty
                        ? null
                        : () => Navigator.pop(ctx, selected.toList()),
                    child: Text(
                      '${ctx.tr("Copy")} (${selected.length}) • ${s.money(total / 100)}',
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  );
  if (ids != null &&
      !c.isClosed &&
      s.year == c.state.year &&
      s.month == c.state.month) {
    await c.copyPreviousMonth(ids);
  }
}
