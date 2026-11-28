import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'attendance_selfie_camera.dart';

Future<String?> showFrontCamera(BuildContext context) {
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
      return Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const AttendanceSelfieCamera()),
      );
    default:
      return showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Front camera unavailable'),
          content: const Text('Use a supported device to take your selfie.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
  }
}
