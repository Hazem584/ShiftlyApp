import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';
import 'book_filters.dart';
import 'book_heading.dart';
import 'book_overview.dart';
import 'book_panel.dart';
import 'book_rows.dart';
import 'bulk_bar.dart';

class BookPanelState extends State<BookPanel> {
  final filters = <String, String>{};
  final selected = <String>{};
  @override
  Widget build(BuildContext context) => BlocBuilder<BookCubit, BookState>(
    builder: (ctx, s) {
      final c = ctx.read<BookCubit>();
      final rows = s.rows.where((r) => bookMatch(r, filters)).toList();
      final payments = widget.tab == 3;
      return RefreshIndicator(
        onRefresh: c.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    ...bookHeading(ctx, c, s, payments, selected),
                    if (!s.busy && s.rows.isNotEmpty) ...[
                      if (c.manager && widget.tab == 0)
                        ...bookOverview(ctx, s)
                      else ...[
                        if (c.manager)
                          bookFilters(
                            ctx,
                            s.rows,
                            filters,
                            () => setState(() {
                              selected.clear();
                            }),
                          ),
                        if (c.manager && !payments)
                          bulkBar(
                            ctx,
                            c,
                            selected,
                            rows,
                            () => setState(selected.clear),
                          ),
                        if (rows.isEmpty) Text(ctx.tr('No matching employees')),
                        ...bookRows(
                          ctx,
                          c,
                          rows,
                          payments,
                          selected,
                          (id) => setState(() {
                            if (!selected.add(id)) selected.remove(id);
                          }),
                        ),
                      ],
                    ],
                    if (!s.busy && s.error == null && s.rows.isEmpty)
                      Text(ctx.tr('No employees')),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
