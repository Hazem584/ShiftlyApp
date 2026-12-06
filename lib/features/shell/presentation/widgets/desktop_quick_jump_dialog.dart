import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

Future<void> showDesktopQuickJumpDialog(BuildContext context) async {
  final destinations = [
    ('Dashboard', '/dashboard', Icons.dashboard_outlined),
    ('Employees', '/employees', Icons.groups_outlined),
    ('Invite employee', '/employees?tab=invite', Icons.person_add_outlined),
    ('Work hub', '/work', Icons.work_outline_rounded),
    ('Attendance records', '/work?tab=attendance', Icons.fact_check_outlined),
    ('Shift templates', '/work?tab=shifts', Icons.schedule_outlined),
    ('Attendance reports', '/attendance/reports', Icons.bar_chart_rounded),
    ('Chat', '/chat', Icons.chat_bubble_outline_rounded),
    ('Profile', '/profile', Icons.person_outline_rounded),
  ];

  await showDialog<void>(
    context: context,
    builder: (ctx) {
      var query = '';
      return StatefulBuilder(
        builder: (ctx, setState) {
          final filtered = destinations.where((d) {
            if (query.trim().isEmpty) return true;
            final q = query.trim().toLowerCase();
            return d.$1.toLowerCase().contains(q) ||
                ctx.tr(d.$1).toLowerCase().contains(q);
          }).toList();
          return AlertDialog(
            title: Text(ctx.tr('Quick jump')),
            content: SizedBox(
              width: 420,
              height: 360,
              child: Column(
                children: [
                  TextField(
                    autofocus: true,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: ctx.tr('Search screens...'),
                    ),
                    onChanged: (v) => setState(() => query = v),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final item = filtered[i];
                        return ListTile(
                          leading: Icon(item.$3),
                          title: Text(ctx.tr(item.$1)),
                          onTap: () {
                            Navigator.of(ctx).pop();
                            context.go(item.$2);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(ctx.tr('Close')),
              ),
            ],
          );
        },
      );
    },
  );
}
