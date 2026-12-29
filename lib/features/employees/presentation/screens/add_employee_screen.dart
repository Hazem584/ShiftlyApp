import 'package:flutter/material.dart';

import 'add_employee_state.dart';

class AddEmployeeScreen extends StatefulWidget {
  const AddEmployeeScreen({this.onDone, super.key});
  final VoidCallback? onDone;
  @override
  State<AddEmployeeScreen> createState() => AddEmployeeState();
}
