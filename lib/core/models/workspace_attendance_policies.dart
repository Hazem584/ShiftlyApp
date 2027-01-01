class WorkspaceAttendancePolicies {
  const WorkspaceAttendancePolicies({
    this.geofenceMode = 'OFF',
    this.selfieMode = 'OFF',
    this.deviceBindingEnabled = false,
    this.selfieLivenessRequired = false,
  });

  final String geofenceMode;
  final String selfieMode;
  final bool deviceBindingEnabled;
  final bool selfieLivenessRequired;

  WorkspaceAttendancePolicies copyWith({
    String? geofenceMode,
    String? selfieMode,
    bool? deviceBindingEnabled,
    bool? selfieLivenessRequired,
  }) => WorkspaceAttendancePolicies(
    geofenceMode: geofenceMode ?? this.geofenceMode,
    selfieMode: selfieMode ?? this.selfieMode,
    deviceBindingEnabled: deviceBindingEnabled ?? this.deviceBindingEnabled,
    selfieLivenessRequired:
        selfieLivenessRequired ?? this.selfieLivenessRequired,
  );
}
