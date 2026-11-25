class ClassHomeworkModel {
  const ClassHomeworkModel({
    required this.id,
    required this.courseName,
    required this.description,
    required this.dueDate,
    this.isCompleted = false,
    this.classId,
    this.teacherUid,
    this.createdAt,
  });

  final String id;
  final String courseName;
  final String description;
  final String dueDate;
  final bool isCompleted;
  final String? classId;
  final String? teacherUid;
  final DateTime? createdAt;

  ClassHomeworkModel copyWith({
    String? id,
    String? courseName,
    String? description,
    String? dueDate,
    bool? isCompleted,
    String? classId,
    String? teacherUid,
    DateTime? createdAt,
  }) {
    return ClassHomeworkModel(
      id: id ?? this.id,
      courseName: courseName ?? this.courseName,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      classId: classId ?? this.classId,
      teacherUid: teacherUid ?? this.teacherUid,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseName': courseName,
      'description': description,
      'dueDate': dueDate,
      'isCompleted': isCompleted,
      if (classId != null) 'classId': classId,
      if (teacherUid != null) 'teacherUid': teacherUid,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory ClassHomeworkModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return ClassHomeworkModel(
      id: docId ?? (map['id'] as String? ?? ''),
      courseName: map['courseName'] as String? ?? '',
      description: map['description'] as String? ?? '',
      dueDate: map['dueDate'] as String? ?? '',
      isCompleted: map['isCompleted'] as bool? ?? false,
      classId: map['classId'] as String?,
      teacherUid: map['teacherUid'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }
}
