class CapturedSelfie {
  const CapturedSelfie({required this.base64, this.livenessVerified = false});

  final String base64;
  final bool livenessVerified;
}
