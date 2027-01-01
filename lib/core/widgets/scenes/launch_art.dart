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
    role = prefs.getBool('launch.team') == true
        ? true
        : prefs.getBool('launch.manager');
    if (role != null) {
      scene = chooseScene(
        role!,
        DateTime.now().hour,
        last: prefs.getString('launch.last'),
      );
    }
  }

  static void rememberTeam(bool allowed) {
    if (role != null && _prefs?.getBool('launch.team') != allowed) {
      _prefs?.setBool('launch.team', allowed);
    }
  }

  static void confirm(bool manager) {
    final managementArt = manager || (_prefs?.getBool('launch.team') ?? false);
    if (role != managementArt || scene == null) {
      scene = chooseScene(
        managementArt,
        DateTime.now().hour,
        last: _prefs?.getString('launch.last'),
      );
      elapsed.reset();
    }
    role = managementArt;
    _prefs?.setBool('launch.manager', manager);
    _prefs?.setString('launch.last', scene!.name);
  }

  static void clear() {
    if (role == null) return;
    role = null;
    scene = null;
    _prefs?.remove('launch.manager');
    _prefs?.remove('launch.team');
  }
}
