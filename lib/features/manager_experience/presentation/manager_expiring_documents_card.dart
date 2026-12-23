import 'package:flutter/material.dart';

import 'manager_expiring_documents_card_state.dart';

class ManagerExpiringDocumentsCard extends StatefulWidget {
  const ManagerExpiringDocumentsCard({required this.workspaceId, super.key});
  final String workspaceId;

  @override
  State<ManagerExpiringDocumentsCard> createState() =>
      ManagerExpiringDocumentsCardState();
}
