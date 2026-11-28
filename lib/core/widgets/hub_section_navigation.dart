import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HubSectionNavigation extends InheritedWidget {
  const HubSectionNavigation({
    required this.fallback,
    required super.child,
    super.key,
  });

  final String fallback;

  static BackButton? backButtonOf(BuildContext context) {
    final section = context
        .dependOnInheritedWidgetOfExactType<HubSectionNavigation>();
    if (section == null) return null;
    return BackButton(onPressed: () => goBack(context, section.fallback));
  }

  static void goBack(BuildContext context, String fallback) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(fallback);
    }
  }

  @override
  bool updateShouldNotify(HubSectionNavigation oldWidget) =>
      fallback != oldWidget.fallback;
}
