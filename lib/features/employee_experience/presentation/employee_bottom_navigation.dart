import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/chat/presentation/cubit/chat_groups_cubit.dart';

import 'employee_navigation_destinations.dart';

class EmployeeBottomNavigation extends StatelessWidget {
  const EmployeeBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ChatGroupsCubit, ChatGroupsState>(
        buildWhen: (before, after) => before.unreadCount != after.unreadCount,
        builder: (context, chat) => DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: NavigationBar(
            animationDuration: motionDuration(context, 240),
            key: const Key('employee-bottom-navigation'),
            selectedIndex: selectedIndex,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: (index) {
              hapticSelection();
              onSelected(index);
            },
            destinations: buildEmployeeDestinations(
              context,
              chat.unreadCount,
              selectedIndex,
            ),
          ),
        ),
      );
}
