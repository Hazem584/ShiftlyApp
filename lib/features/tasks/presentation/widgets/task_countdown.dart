import 'package:flutter/material.dart';

import '../../domain/personal_task.dart';
import 'task_countdown_state.dart';

class TaskCountdown extends StatefulWidget {
  const TaskCountdown({
    required this.task,
    this.now,
    this.compact = false,
    super.key,
  });
  final PersonalTask task;
  final bool compact;
  final DateTime Function()? now;

  @override
  State<TaskCountdown> createState() => TaskCountdownState();
}
