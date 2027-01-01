import 'package:shared_preferences/shared_preferences.dart';

import 'activity.dart';

abstract final class LaunchArt {
  static SharedPreferences? _prefs;
  static bool? role;
  static Activity? scene;
  static bool finished = false;
  static final elapsed = Stopwatch();
  static void start(SharedPreferences prefs) {
    _prefs = prefs;
    role = prefs.getBool('launch.manager');
    if (role != null) {
      scene = chooseScene(
        role!,
        DateTime.now().hour,
        last: prefs.getString('launch.last'),
      );
    }
  }

  static void confirm(bool manager) {
    if (role != manager || scene == null) {
      scene = chooseScene(
        manager,
        DateTime.now().hour,
        last: _prefs?.getString('launch.last'),
      );
      elapsed.reset();
    }
    role = manager;
    _prefs?.setBool('launch.manager', manager);
    _prefs?.setString('launch.last', scene!.name);
  }

  static void clear() {
    if (role == null) return;
    role = null;
    scene = null;
    _prefs?.remove('launch.manager');
  }
}
