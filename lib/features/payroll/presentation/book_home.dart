import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';
import 'book_panel.dart';

Widget bookHome(
  BuildContext context,
  String ws,
  String name,
  String date, {
  Widget? attendance,
}) {
  final manager = attendance != null;
  final titles = manager
      ? ['Overview', 'Payroll', 'Attendance', 'Payments']
      : ['My pay periods'];
  return BlocProvider(
    key: ValueKey((ws, date, manager)),
    create: (_) =>
        BookCubit(getIt<BookRepository>(), ws, name, date, manager: manager)
          ..load(),
    child: DefaultTabController(
      length: titles.length,
      child: Column(
        children: [
          if (manager)
            TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [for (final label in titles) Tab(text: context.tr(label))],
            ),
          Expanded(
            child: TabBarView(
              children: [
                for (var i = 0; i < titles.length; i++)
                  if (i == 2) attendance! else BookPanel(i),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget employeeBookButton(BuildContext ctx, String ws, String name) =>
    OutlinedButton.icon(
      icon: const Icon(Icons.payments_outlined),
      label: Text(ctx.tr('My pay periods')),
      onPressed: () => Navigator.push(
        ctx,
        MaterialPageRoute<void>(
          builder: (context) => Scaffold(
            appBar: AppBar(title: Text(context.tr('My pay periods'))),
            body: bookHome(context, ws, name, dayKey(DateTime.now())),
          ),
        ),
      ),
    );
