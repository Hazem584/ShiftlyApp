import 'package:flutter/material.dart';
import 'package:shiftly/features/employees/presentation/screens/employees_screen_state.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({this.embedded = false, super.key});
  final bool embedded;

  @override
  State<EmployeesScreen> createState() => EmployeesScreenState();
}
