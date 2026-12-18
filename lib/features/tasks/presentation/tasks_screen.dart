import 'package:flutter/material.dart';

import 'tasks_screen_state.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({this.taskId, super.key});
  final String? taskId;
  @override
  State<TasksScreen> createState() => TasksScreenState();
}
