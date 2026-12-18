import 'package:flutter/material.dart';
import 'package:shiftly/features/fixed_shifts/presentation/screens/shift_templates_screen_state.dart';

class ShiftTemplatesScreen extends StatefulWidget {
  const ShiftTemplatesScreen({this.workspaceName, this.timezone, super.key});

  final String? workspaceName;
  final String? timezone;

  @override
  State<ShiftTemplatesScreen> createState() => ShiftTemplatesScreenState();
}
