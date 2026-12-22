import 'package:flutter/material.dart';
import 'package:shiftly/features/profile/domain/repositories/profile_image_picker.dart';

import '../domain/support_repository.dart';
import 'support_inbox_state.dart';

class SupportInboxScreen extends StatefulWidget {
  const SupportInboxScreen({
    required this.repository,
    required this.workspaceId,
    required this.picker,
    super.key,
  });
  final SupportRepository repository;
  final String workspaceId;
  final ProfileImagePicker picker;
  @override
  State<SupportInboxScreen> createState() => SupportInboxScreenState();
}
