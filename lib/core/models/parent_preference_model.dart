class ParentPreferenceModel {
  const ParentPreferenceModel({
    this.smartBagNotification = true,
    this.attendanceInstantAlert = true,
    this.quietHoursEnabled = true,
    this.quietHoursStart = '21:00',
    this.quietHoursEnd = '07:00',
    this.biometricLockEnabled = false,
  });

  final bool smartBagNotification;
  final bool attendanceInstantAlert;
  final bool quietHoursEnabled;
  final String quietHoursStart;
  final String quietHoursEnd;
  final bool biometricLockEnabled;

  ParentPreferenceModel copyWith({
    bool? smartBagNotification,
    bool? attendanceInstantAlert,
    bool? quietHoursEnabled,
    String? quietHoursStart,
    String? quietHoursEnd,
    bool? biometricLockEnabled,
  }) {
    return ParentPreferenceModel(
      smartBagNotification: smartBagNotification ?? this.smartBagNotification,
      attendanceInstantAlert:
          attendanceInstantAlert ?? this.attendanceInstantAlert,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
    );
  }
}
