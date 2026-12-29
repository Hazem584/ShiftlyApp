import 'package:flutter/material.dart';

import '../cubit/employees_cubit.dart';
import 'team_directory_state.dart';

class TeamDirectory extends StatefulWidget {
  const TeamDirectory(this.cubit, this.scope, this.query, {super.key});
  final EmployeesCubit cubit;
  final EmployeeSessionScope scope;
  final String query;
  @override
  State<TeamDirectory> createState() => TeamDirectoryState();
}
