import 'package:flutter_local_notifications/flutter_local_notifications.dart';

Future<bool> requestBudgetAlerts() async {
  try {
    final plugin = FlutterLocalNotificationsPlugin();
    final a = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (a != null) return await a.requestNotificationsPermission() == true;
    return await plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true) ==
        true;
  } catch (_) {
    return false;
  }
}
