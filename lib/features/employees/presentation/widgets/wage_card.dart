import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/payroll/domain/book_repository.dart';

import 'employee_detail.dart';
import 'employee_information_section.dart';

Widget wageCard(
  BuildContext context,
  Employee employee,
  String workspaceId,
  String membershipId,
) {
  final monthly = employee.monthlySalary, rate = employee.hourlyRate;
  final legacy = EmployeeInformationSection(
    title: context.tr('Salary & hourly rate'),
    rows: [
      EmployeeDetail(
        icon: Icons.payments_outlined,
        title: context.tr('Monthly salary'),
        value: monthly != null
            ? monthly.toStringAsFixed(2)
            : context.tr('Not set'),
      ),
      EmployeeDetail(
        icon: Icons.timer_outlined,
        title: context.tr('Overtime hourly rate'),
        value: rate?.toStringAsFixed(2) ?? context.tr('Not set'),
      ),
      EmployeeDetail(
        icon: Icons.calendar_today_outlined,
        title: context.tr('Payroll workdays per month'),
        value: employee.payrollWorkDays.toString(),
      ),
      EmployeeDetail(
        icon: Icons.payments_outlined,
        title: context.tr('Daily rate'),
        value: employee.dailyRate?.toStringAsFixed(2) ?? context.tr('Not set'),
      ),
    ],
  );
  if (!getIt.isRegistered<BookRepository>()) return legacy;
  return FutureBuilder(
    future: getIt<BookRepository>().read(workspaceId, '/history/$membershipId'),
    builder: (ctx, snap) {
      if (snap.hasError) return Text(ctx.tr('Unable to load payroll'));
      if (!snap.hasData) return const LinearProgressIndicator();
      final changes = payRows(snap.data!['changes'])
        ..sort((a, b) => b['reference'].compareTo(a['reference']));
      final record = changes
          .where(
            (e) =>
                e['reference'].toString().compareTo(dayKey(DateTime.now())) <=
                0,
          )
          .firstOrNull;
      if (record == null) return legacy;
      final r = record['data']['rule'];
      return EmployeeInformationSection(
        title: ctx.tr('Salary and work policy'),
        rows: [
          EmployeeDetail(
            icon: Icons.payments_outlined,
            title: ctx.tr(r['unit']),
            value: cash(r['rate']),
          ),
          EmployeeDetail(
            icon: Icons.schedule,
            title: ctx.tr('Standard shift minutes'),
            value: r['minutes'].toString(),
          ),
          EmployeeDetail(
            icon: Icons.calendar_today,
            title: ctx.tr('Pay frequency'),
            value: ctx.tr(r['cadence']),
          ),
          EmployeeDetail(
            icon: Icons.more_time,
            title: ctx.tr('Overtime method'),
            value: '${ctx.tr(r["overtime"])} • ${r["extra"]}',
          ),
        ],
      );
    },
  );
}
