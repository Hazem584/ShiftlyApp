import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';

Widget dayList(BuildContext d, BookCubit c, PayData r, VoidCallback close) {
  final mid = r['memberId'];
  return ExpansionTile(
    title: Text(d.tr('Daily breakdown')),
    children: [
      for (final day in payRows(r['days']))
        ListTile(
          title: Text('${day["date"]} • ${d.tr(day["status"])}'),
          subtitle: Text(
            '${day["minutes"]} ${d.tr("minutes")} • ${d.tr("Overtime")} +${cash(day["overtime"] / 100)}\n${d.tr("Base pay")} ${cash(day["base"] / 100)}',
          ),
          trailing:
              c.manager && (day['issues'] as List).contains('Approve overtime')
              ? IconButton(
                  tooltip: d.tr('Approve overtime'),
                  icon: const Icon(Icons.more_time),
                  onPressed: () {
                    close();
                    c.save('$mid/overtime', {
                      'date': day['date'],
                      'minutes': day['extra'],
                    });
                  },
                )
              : null,
        ),
    ],
  );
}
