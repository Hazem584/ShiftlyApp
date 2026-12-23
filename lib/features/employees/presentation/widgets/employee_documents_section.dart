import 'package:flutter/material.dart';

import 'employee_documents_section_state.dart';

class EmployeeDocumentsSection extends StatefulWidget {
  const EmployeeDocumentsSection({
    required this.workspaceId,
    required this.membershipId,
    super.key,
  });
  final String workspaceId, membershipId;

  @override
  State<EmployeeDocumentsSection> createState() =>
      EmployeeDocumentsSectionState();
}
