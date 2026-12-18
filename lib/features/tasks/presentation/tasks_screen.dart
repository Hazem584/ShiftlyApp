import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/collaboration_appearance.dart';

import '../application/tasks_cubit.dart';
import 'task_detail_screen.dart';
import 'widgets/tasks_screen_body.dart';

part 'tasks_screen_state.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({this.taskId, super.key});
  final String? taskId;
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}
