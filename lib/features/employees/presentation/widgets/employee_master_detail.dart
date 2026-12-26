import 'package:flutter/material.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_master_detail_state.dart';

class EmployeeMasterDetail extends StatefulWidget {
  const EmployeeMasterDetail({
    super.key,
    required this.employees,
    required this.hasMore,
    required this.loadingMore,
    this.onLoadMore,
  });

  final List<Employee> employees;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback? onLoadMore;

  @override
  State<EmployeeMasterDetail> createState() => EmployeeMasterDetailState();
}
