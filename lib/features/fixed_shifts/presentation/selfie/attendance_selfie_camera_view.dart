import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/location/selfie_capture.dart';

import 'attendance_selfie_prompt_banner.dart';

class AttendanceSelfieCameraView extends StatelessWidget {
  const AttendanceSelfieCameraView({
    required this.camera,
    required this.loading,
    required this.taking,
    required this.error,
    required this.onCapture,
    this.livenessPrompt,
    super.key,
  });

  final CameraController? camera;
  final bool loading, taking;
  final String? error, livenessPrompt;
  final ValueChanged<CameraController> onCapture;

  @override
  Widget build(BuildContext context) {
    final cam = camera;
    final msg =
        error ??
        (!loading && cam == null
            ? 'No front camera is available on this device.'
            : null);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(attendanceSelfieTitle))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (cam != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CameraPreview(cam),
                    )
                  else if (loading)
                    const SizedBox(
                      height: 160,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  if (livenessPrompt != null) ...[
                    const SizedBox(height: 14),
                    selfieLivenessPromptBanner(context, livenessPrompt!),
                  ],
                  const SizedBox(height: 12),
                  Text(context.tr(attendanceSelfieInstructions)),
                  if (msg != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(context.tr(msg)),
                    ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: cam == null || taking
                        ? null
                        : () => onCapture(cam),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: Text(
                      context.tr(
                        taking
                            ? 'Verifying live check…'
                            : attendanceSelfieButtonLabel,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
