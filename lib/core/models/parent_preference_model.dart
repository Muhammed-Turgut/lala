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

  Map<String, dynamic> toMap() {
    return {
      'smartBagNotification': smartBagNotification,
      'attendanceInstantAlert': attendanceInstantAlert,
      'quietHoursEnabled': quietHoursEnabled,
      'quietHoursStart': quietHoursStart,
      'quietHoursEnd': quietHoursEnd,
      'biometricLockEnabled': biometricLockEnabled,
    };
  }

  factory ParentPreferenceModel.fromMap(Map<String, dynamic> map) {
    return ParentPreferenceModel(
      smartBagNotification: map['smartBagNotification'] as bool? ?? true,
      attendanceInstantAlert: map['attendanceInstantAlert'] as bool? ?? true,
      quietHoursEnabled: map['quietHoursEnabled'] as bool? ?? true,
      quietHoursStart: map['quietHoursStart'] as String? ?? '21:00',
      quietHoursEnd: map['quietHoursEnd'] as String? ?? '07:00',
      biometricLockEnabled: map['biometricLockEnabled'] as bool? ?? false,
    );
  }
}
