import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/location/selfie_capture.dart';

class AttendanceSelfieCameraView extends StatelessWidget {
  const AttendanceSelfieCameraView({
    required this.camera,
    required this.loading,
    required this.taking,
    required this.error,
    required this.onCapture,
    super.key,
  });

  final CameraController? camera;
  final bool loading, taking;
  final String? error;
  final ValueChanged<CameraController> onCapture;

  @override
  Widget build(BuildContext context) {
    final camera = this.camera;
    final message =
        error ??
        (!loading && camera == null
            ? 'No front camera is available on this device.'
            : null);
    return Scaffold(
      appBar: AppBar(title: const Text(attendanceSelfieTitle)),
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (camera != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CameraPreview(camera),
                      )
                    else if (loading)
                      const SizedBox(
                        height: 160,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    const SizedBox(height: 16),
                    const Text(attendanceSelfieInstructions),
                    if (message != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(message),
                      ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: camera == null || taking
                          ? null
                          : () => onCapture(camera),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: Text(
                        taking ? 'Taking photo…' : attendanceSelfieButtonLabel,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
