class ClassModel {
  const ClassModel({
    required this.id,
    required this.name,
    required this.grade,
    this.gradeLevel = 4,
    this.branchLetter = 'A',
    this.courses = const [],
    this.schoolName,
    this.inviteCode,
    this.classTeacherUid,
    this.teacherUids = const [],
    this.studentUids = const [],
    this.studentCount = 0,
  });

  final String id;
  final String name;
  final String grade;
  final int gradeLevel;
  final String branchLetter;
  final List<String> courses;
  final String? schoolName;
  final String? inviteCode;
  final String? classTeacherUid;
  final List<String> teacherUids;
  final List<String> studentUids;
  final int studentCount;

  bool get isMiddleSchool => gradeLevel >= 5;
  bool get isPrimarySchool => gradeLevel < 5;

  /// Geriye uyumlulukla sınıf öğretmeninin UID'sini döndürür.
  String? get effectiveClassTeacherUid {
    if (classTeacherUid != null && classTeacherUid!.isNotEmpty) {
      return classTeacherUid;
    }
    return teacherUids.isNotEmpty ? teacherUids.first : null;
  }

  bool isClassTeacher(String? uid) {
    if (uid == null || uid.isEmpty) return false;
    return effectiveClassTeacherUid == uid;
  }

  ClassModel copyWith({
    String? id,
    String? name,
    String? grade,
    int? gradeLevel,
    String? branchLetter,
    List<String>? courses,
    String? schoolName,
    String? inviteCode,
    String? classTeacherUid,
    List<String>? teacherUids,
    List<String>? studentUids,
    int? studentCount,
  }) {
    return ClassModel(
      id: id ?? this.id,
      name: name ?? this.name,
      grade: grade ?? this.grade,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      branchLetter: branchLetter ?? this.branchLetter,
      courses: courses ?? this.courses,
      schoolName: schoolName ?? this.schoolName,
      inviteCode: inviteCode ?? this.inviteCode,
      classTeacherUid: classTeacherUid ?? this.classTeacherUid,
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
      'gradeLevel': gradeLevel,
      'branchLetter': branchLetter,
      'courses': courses,
      'schoolName': schoolName,
      'inviteCode': inviteCode,
      'classTeacherUid': classTeacherUid,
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
      gradeLevel: (map['gradeLevel'] as num?)?.toInt() ?? 4,
      branchLetter: map['branchLetter'] as String? ?? 'A',
      courses: List<String>.from(map['courses'] as List? ?? const []),
      schoolName: map['schoolName'] as String?,
      inviteCode: map['inviteCode'] as String?,
      classTeacherUid: map['classTeacherUid'] as String?,
      teacherUids: List<String>.from(map['teacherUids'] as List? ?? const []),
      studentUids: List<String>.from(map['studentUids'] as List? ?? const []),
      studentCount: (map['studentCount'] as num?)?.toInt() ?? 0,
    );
  }
}
