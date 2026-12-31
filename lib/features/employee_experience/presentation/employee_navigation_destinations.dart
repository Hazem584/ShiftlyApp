import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/core/widgets/unread_badge.dart';

List<NavigationDestination> buildEmployeeDestinations(
  BuildContext context,
  int unreadCount,
  int selectedIndex,
) {
  Widget selected(int index, Widget icon) => AnimatedScale(
    scale: index == selectedIndex ? 1.1 : .9,
    curve: Curves.easeOutBack,
    duration: motionDuration(context, 200),
    child: icon,
  );
  Widget chatBadge(IconData icon) =>
      UnreadBadge(count: unreadCount, child: Icon(icon));
  return [
    NavigationDestination(
      icon: const Icon(Icons.home_outlined),
      selectedIcon: selected(0, const Icon(Icons.home_rounded)),
      label: context.tr('Home'),
    ),
    NavigationDestination(
      icon: const Icon(Icons.calendar_month_outlined),
      selectedIcon: selected(1, const Icon(Icons.calendar_month_rounded)),
      label: context.tr('My Shifts'),
    ),
    NavigationDestination(
      icon: const Icon(Icons.check_outlined),
      selectedIcon: selected(2, const Icon(Icons.check)),
      label: context.tr('Tasks'),
    ),
    NavigationDestination(
      icon: chatBadge(Icons.chat_bubble_outline_rounded),
      selectedIcon: selected(3, chatBadge(Icons.chat_bubble_rounded)),
      label: context.tr('Chat'),
    ),
    NavigationDestination(
      icon: const Icon(Icons.person_outline_rounded),
      selectedIcon: selected(4, const Icon(Icons.person_rounded)),
      label: context.tr('Profile'),
    ),
  ];
}
