import 'package:flutter/material.dart';

bool canRunAmbientAnimation(BuildContext context) {
  final bindingName = WidgetsBinding.instance.runtimeType.toString();
  final isWidgetTest = bindingName.contains('TestWidgetsFlutterBinding');
  return !isWidgetTest &&
      TickerMode.valuesOf(context).enabled &&
      !MediaQuery.disableAnimationsOf(context);
}

Duration motionDuration(BuildContext context, int ms) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

AnimationStyle sheetMotion(BuildContext context) => AnimationStyle(
  duration: motionDuration(context, 280),
  reverseDuration: motionDuration(context, 210),
);
