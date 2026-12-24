import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';

bool bookMatch(PayData r, Map<String, String> f) {
  if (!r['name'].toString().toLowerCase().contains(
    (f['q'] ?? '').toLowerCase(),
  )) {
    return false;
  }
  for (final key in ['unit', 'cadence', 'status']) {
    if (f[key] != null &&
        f[key] != (key == 'status' ? r[key] : r['rule']?[key])) {
      return false;
    }
  }
  return f['issues'] == null || (r['issues'] as List).isNotEmpty;
}

Widget bookFilters(
  BuildContext ctx,
  List<PayData> rows,
  Map<String, String> filters,
  VoidCallback update,
) => Column(
  children: [
    TextFormField(
      initialValue: filters['q'],
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        labelText: ctx.tr('Search employees'),
      ),
      onChanged: (v) {
        filters['q'] = v;
        update();
      },
    ),
    Wrap(
      spacing: 8,
      children: [
        for (final key in ['unit', 'cadence', 'status'])
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'All') {
                filters.remove(key);
              } else {
                filters[key] = v;
              }
              update();
            },
            itemBuilder: (_) => [
              for (final v in {
                'All',
                for (final r in rows)
                  if (key == 'status')
                    r[key]
                  else if (r['rule'] != null)
                    r['rule'][key],
              })
                PopupMenuItem(value: v, child: Text(ctx.tr(v))),
            ],
            child: Chip(
              label: Text(ctx.tr(filters[key] ?? key)),
              avatar: const Icon(Icons.expand_more),
            ),
          ),
        FilterChip(
          label: Text(ctx.tr('Needs review')),
          selected: filters.containsKey('issues'),
          onSelected: (v) {
            if (v) {
              filters['issues'] = 'yes';
            } else {
              filters.remove('issues');
            }
            update();
          },
        ),
      ],
    ),
  ],
);
