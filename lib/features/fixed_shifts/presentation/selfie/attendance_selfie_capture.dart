import 'package:flutter/material.dart';

import 'attendance_selfie_capture_native.dart'
    if (dart.library.js_interop) 'attendance_selfie_capture_web.dart'
    as platform;

Future<String?> showAttendanceSelfieCamera(BuildContext context) =>
    platform.showFrontCamera(context);
