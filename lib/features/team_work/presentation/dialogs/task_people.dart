import 'package:flutter/material.dart';
import 'package:shiftly/core/models/employee.dart';

import 'task_people_state.dart';

class TaskPeople extends StatefulWidget {
  const TaskPeople(
    this.ws,
    this.initial,
    this.selected,
    this.saving,
    this.refresh, {
    super.key,
  });
  final String ws;
  final List<Employee> initial;
  final Set<String> selected;
  final bool saving;
  final VoidCallback refresh;
  @override
  State<TaskPeople> createState() => TaskPeopleState();
}
