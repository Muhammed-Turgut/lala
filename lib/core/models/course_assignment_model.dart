class CourseAssignmentModel {
  const CourseAssignmentModel({
    required this.id,
    required this.classId,
    required this.courseKey,
    required this.displayName,
    this.category = 'temel',
    this.colorKey = 'default',
    this.weeklyHours,
    this.isCustom = false,
    this.teacherUid,
    this.teacherName,
    this.assignedByUid,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String classId;
  final String courseKey;
  final String displayName;
  final String category;
  final String colorKey;
  final int? weeklyHours;
  final bool isCustom;
  final String? teacherUid; // null => "Öğretmen bekleniyor"
  final String? teacherName;
  final String? assignedByUid;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasTeacher => teacherUid != null && teacherUid!.isNotEmpty;

  CourseAssignmentModel copyWith({
    String? id,
    String? classId,
    String? courseKey,
    String? displayName,
    String? category,
    String? colorKey,
    int? weeklyHours,
    bool? isCustom,
    String? teacherUid,
    String? teacherName,
    bool clearTeacher = false,
    String? assignedByUid,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CourseAssignmentModel(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      courseKey: courseKey ?? this.courseKey,
      displayName: displayName ?? this.displayName,
      category: category ?? this.category,
      colorKey: colorKey ?? this.colorKey,
      weeklyHours: weeklyHours ?? this.weeklyHours,
      isCustom: isCustom ?? this.isCustom,
      teacherUid: clearTeacher ? null : (teacherUid ?? this.teacherUid),
      teacherName: clearTeacher ? null : (teacherName ?? this.teacherName),
      assignedByUid: assignedByUid ?? this.assignedByUid,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'classId': classId,
      'courseKey': courseKey,
      'displayName': displayName,
      'category': category,
      'colorKey': colorKey,
      'weeklyHours': weeklyHours,
      'isCustom': isCustom,
      'teacherUid': teacherUid,
      'teacherName': teacherName,
      'assignedByUid': assignedByUid,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CourseAssignmentModel.fromMap(
    Map<String, dynamic> map, [
    String? docId,
  ]) {
    final now = DateTime.now();
    final key = docId ?? (map['courseKey'] as String? ?? map['id'] as String? ?? '');
    return CourseAssignmentModel(
      id: docId ?? (map['id'] as String? ?? key),
      classId: map['classId'] as String? ?? '',
      courseKey: map['courseKey'] as String? ?? key,
      displayName: map['displayName'] as String? ?? key,
      category: map['category'] as String? ?? 'temel',
      colorKey: map['colorKey'] as String? ?? 'default',
      weeklyHours: (map['weeklyHours'] as num?)?.toInt(),
      isCustom: map['isCustom'] as bool? ?? false,
      teacherUid: map['teacherUid'] as String?,
      teacherName: map['teacherName'] as String?,
      assignedByUid: map['assignedByUid'] as String?,
      createdAt: map['createdAt'] != null
          ? (DateTime.tryParse(map['createdAt'] as String) ?? now)
          : now,
      updatedAt: map['updatedAt'] != null
          ? (DateTime.tryParse(map['updatedAt'] as String) ?? now)
          : now,
    );
  }
}
