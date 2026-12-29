import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/constants/app_strings.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/chat/presentation/cubit/chat_groups_cubit.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _destinations = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.groups_outlined, Icons.groups_rounded, 'Team'),
    (Icons.work_outline_rounded, Icons.work_rounded, 'Work'),
    (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'Chat'),
    (Icons.person_outline_rounded, Icons.person_rounded, AppStrings.profile),
  ];

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ChatGroupsCubit, ChatGroupsState>(
        buildWhen: (before, after) => before.unreadCount != after.unreadCount,
        builder: (context, chat) => NavigationBar(
          animationDuration: motionDuration(context, 240),
          key: const Key('manager-bottom-navigation'),
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            if (index != selectedIndex) hapticSelection();
            onDestinationSelected(index);
          },
          destinations: [
            for (var index = 0; index < _destinations.length; index++)
              NavigationDestination(
                key: Key('nav-$index'),
                icon: Badge(
                  isLabelVisible: index == 3 && chat.unreadCount > 0,
                  label: Text(
                    chat.unreadCount > 99 ? '99+' : '${chat.unreadCount}',
                  ),
                  child: Icon(_destinations[index].$1),
                ),
                selectedIcon: AnimatedScale(
                  scale: index == selectedIndex ? 1.09 : 1,
                  duration: motionDuration(context, 200),
                  child: Badge(
                    isLabelVisible: index == 3 && chat.unreadCount > 0,
                    label: Text(
                      chat.unreadCount > 99 ? '99+' : '${chat.unreadCount}',
                    ),
                    child: Icon(_destinations[index].$2),
                  ),
                ),
                label: context.tr(_destinations[index].$3),
              ),
          ],
        ),
      );
}
