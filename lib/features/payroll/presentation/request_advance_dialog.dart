import 'package:flutter/material.dart';

import 'request_advance_dialog_state.dart';

class RequestAdvanceDialog extends StatefulWidget {
  const RequestAdvanceDialog({
    required this.workspaceId,
    required this.currency,
    super.key,
  });

  final String workspaceId;
  final String currency;

  @override
  State<RequestAdvanceDialog> createState() => RequestAdvanceDialogState();
}
