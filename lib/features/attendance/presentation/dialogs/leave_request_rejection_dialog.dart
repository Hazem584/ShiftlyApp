import 'package:flutter/material.dart';

import 'leave_request_rejection_dialog_state.dart';

class LeaveRequestRejectionDialog extends StatefulWidget {
  const LeaveRequestRejectionDialog({super.key, required this.employeeName});
  final String employeeName;

  @override
  State<LeaveRequestRejectionDialog> createState() => RejectionDialogState();
}
