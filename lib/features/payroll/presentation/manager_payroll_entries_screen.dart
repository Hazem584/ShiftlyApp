import 'package:flutter/material.dart';
import 'package:shiftly/features/payroll/presentation/manager_payroll_entries_state.dart';

class ManagerPayrollEntriesScreen extends StatefulWidget {
  const ManagerPayrollEntriesScreen({
    required this.workspaceId,
    this.employeeId,
    this.employeeName,
    this.from,
    this.to,
    super.key,
  });

  final String workspaceId;
  final String? employeeId;
  final String? employeeName;
  final String? from;
  final String? to;

  @override
  State<ManagerPayrollEntriesScreen> createState() =>
      ManagerPayrollEntriesState();
}
