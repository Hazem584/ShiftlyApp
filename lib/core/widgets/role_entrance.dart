import 'package:flutter/material.dart';
import 'package:shiftly/core/session/session_state.dart';
import 'package:shiftly/core/widgets/role_entrance_state.dart';

class RoleEntrance extends StatefulWidget {
  const RoleEntrance({required this.status, required this.child, super.key});
  final SessionStatus? status;
  final Widget child;

  @override
  State<RoleEntrance> createState() => RoleEntranceState();
}
