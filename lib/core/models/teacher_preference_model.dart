class TeacherPreferenceModel {
  const TeacherPreferenceModel({
    this.quietHoursEnabled = true,
    this.quietHoursStart = '21:00',
    this.quietHoursEnd = '07:00',
    this.lessonReminderEnabled = true,
    this.smartBagAlertEnabled = true,
  });

  final bool quietHoursEnabled;
  final String quietHoursStart;
  final String quietHoursEnd;
  final bool lessonReminderEnabled;
  final bool smartBagAlertEnabled;

  TeacherPreferenceModel copyWith({
    bool? quietHoursEnabled,
    String? quietHoursStart,
    String? quietHoursEnd,
    bool? lessonReminderEnabled,
    bool? smartBagAlertEnabled,
  }) {
    return TeacherPreferenceModel(
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
      lessonReminderEnabled:
          lessonReminderEnabled ?? this.lessonReminderEnabled,
      smartBagAlertEnabled: smartBagAlertEnabled ?? this.smartBagAlertEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'quietHoursEnabled': quietHoursEnabled,
      'quietHoursStart': quietHoursStart,
      'quietHoursEnd': quietHoursEnd,
      'lessonReminderEnabled': lessonReminderEnabled,
      'smartBagAlertEnabled': smartBagAlertEnabled,
    };
  }

  factory TeacherPreferenceModel.fromMap(Map<String, dynamic> map) {
    return TeacherPreferenceModel(
      quietHoursEnabled: map['quietHoursEnabled'] as bool? ?? true,
      quietHoursStart: map['quietHoursStart'] as String? ?? '21:00',
      quietHoursEnd: map['quietHoursEnd'] as String? ?? '07:00',
      lessonReminderEnabled: map['lessonReminderEnabled'] as bool? ?? true,
      smartBagAlertEnabled: map['smartBagAlertEnabled'] as bool? ?? true,
    );
  }
}
