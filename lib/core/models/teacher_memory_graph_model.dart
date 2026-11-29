class TeacherMemoryGraphModel {
  TeacherMemoryGraphModel({
    required this.teacherId,
    this.summary = '',
    this.studentInsights = const {},
    this.courseInsights = const {},
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  final String teacherId;
  final String summary;
  final Map<String, List<String>> studentInsights;
  final Map<String, List<String>> courseInsights;
  final DateTime updatedAt;

  TeacherMemoryGraphModel copyWith({
    String? teacherId,
    String? summary,
    Map<String, List<String>>? studentInsights,
    Map<String, List<String>>? courseInsights,
    DateTime? updatedAt,
  }) {
    return TeacherMemoryGraphModel(
      teacherId: teacherId ?? this.teacherId,
      summary: summary ?? this.summary,
      studentInsights: studentInsights ?? this.studentInsights,
      courseInsights: courseInsights ?? this.courseInsights,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'teacherId': teacherId,
      'summary': summary,
      'studentInsights': studentInsights,
      'courseInsights': courseInsights,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory TeacherMemoryGraphModel.fromMap(
    Map<String, dynamic> map, [
    String? docId,
  ]) {
    final rawStudentMap = map['studentInsights'];
    final parsedStudentInsights = <String, List<String>>{};
    if (rawStudentMap is Map) {
      rawStudentMap.forEach((key, value) {
        if (key != null && value is List) {
          parsedStudentInsights[key.toString()] =
              value.map((e) => e.toString()).toList();
        }
      });
    }

    final rawCourseMap = map['courseInsights'];
    final parsedCourseInsights = <String, List<String>>{};
    if (rawCourseMap is Map) {
      rawCourseMap.forEach((key, value) {
        if (key != null && value is List) {
          parsedCourseInsights[key.toString()] =
              value.map((e) => e.toString()).toList();
        }
      });
    }

    return TeacherMemoryGraphModel(
      teacherId: docId ?? (map['teacherId']?.toString() ?? ''),
      summary: map['summary']?.toString() ?? '',
      studentInsights: parsedStudentInsights,
      courseInsights: parsedCourseInsights,
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] is String
              ? DateTime.tryParse(map['updatedAt'] as String) ?? DateTime.now()
              : (map['updatedAt']?.runtimeType.toString() == 'Timestamp'
                  ? (map['updatedAt'] as dynamic).toDate()
                  : DateTime.now()))
          : DateTime.now(),
    );
  }

  String toFormattedPromptContext() {
    final sb = StringBuffer();
    if (summary.trim().isNotEmpty) {
      sb.writeln('Öğretmen Genel Hafıza Özeti: $summary');
    }
    if (studentInsights.isNotEmpty) {
      sb.writeln('Öğrenci Hafıza Düğümleri:');
      studentInsights.forEach((student, insights) {
        sb.writeln('  - $student: ${insights.join("; ")}');
      });
    }
    if (courseInsights.isNotEmpty) {
      sb.writeln('Ders ve Kazanım Düğümleri:');
      courseInsights.forEach((course, insights) {
        sb.writeln('  - $course: ${insights.join("; ")}');
      });
    }
    return sb.toString();
  }
}
