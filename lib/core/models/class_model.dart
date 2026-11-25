class ClassModel {
  const ClassModel({
    required this.id,
    required this.name,
    required this.grade,
    this.schoolName,
    this.inviteCode,
    this.teacherUids = const [],
    this.studentUids = const [],
    this.studentCount = 0,
  });

  final String id;
  final String name;
  final String grade;
  final String? schoolName;
  final String? inviteCode;
  final List<String> teacherUids;
  final List<String> studentUids;
  final int studentCount;

  ClassModel copyWith({
    String? id,
    String? name,
    String? grade,
    String? schoolName,
    String? inviteCode,
    List<String>? teacherUids,
    List<String>? studentUids,
    int? studentCount,
  }) {
    return ClassModel(
      id: id ?? this.id,
      name: name ?? this.name,
      grade: grade ?? this.grade,
      schoolName: schoolName ?? this.schoolName,
      inviteCode: inviteCode ?? this.inviteCode,
      teacherUids: teacherUids ?? this.teacherUids,
      studentUids: studentUids ?? this.studentUids,
      studentCount: studentCount ?? this.studentCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'grade': grade,
      'schoolName': schoolName,
      'inviteCode': inviteCode,
      'teacherUids': teacherUids,
      'studentUids': studentUids,
      'studentCount': studentCount,
    };
  }

  factory ClassModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return ClassModel(
      id: docId ?? (map['id'] as String? ?? ''),
      name: map['name'] as String? ?? '',
      grade: map['grade'] as String? ?? '',
      schoolName: map['schoolName'] as String?,
      inviteCode: map['inviteCode'] as String?,
      teacherUids: List<String>.from(map['teacherUids'] as List? ?? const []),
      studentUids: List<String>.from(map['studentUids'] as List? ?? const []),
      studentCount: (map['studentCount'] as num?)?.toInt() ?? 0,
    );
  }
}
