typedef AttendanceSelfieReader = Future<String?> Function({
  required bool requiredForPunch,
});

const attendanceSelfieTitle = 'Take a verification selfie';
const attendanceSelfieInstructions =
    '• Remove any glasses.\n'
    '• Use bright, even lighting on your face.\n'
    '• Center your face and look straight at the camera.';
const attendanceSelfieButtonLabel = 'Take selfie';
