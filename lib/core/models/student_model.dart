class StudentModel {
  const StudentModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.createdAt,
    this.schoolName,
    this.className,
    this.classId,
    this.studentNo,
    this.parentUids = const [],
  });

  final String uid;
  final String firstName;
  final String lastName;
  final String? schoolName;
  final String? className;
  final String? classId;
  final String? studentNo;
  final List<String> parentUids;
  final DateTime createdAt;

  String get fullName => '$firstName $lastName'.trim();

  StudentModel copyWith({
    String? uid,
    String? firstName,
    String? lastName,
    String? schoolName,
    String? className,
    String? classId,
    String? studentNo,
    List<String>? parentUids,
    DateTime? createdAt,
  }) {
    return StudentModel(
      uid: uid ?? this.uid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      schoolName: schoolName ?? this.schoolName,
      className: className ?? this.className,
      classId: classId ?? this.classId,
      studentNo: studentNo ?? this.studentNo,
      parentUids: parentUids ?? this.parentUids,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'schoolName': schoolName,
      'className': className,
      'classId': classId,
      'studentNo': studentNo,
      'parentUids': parentUids,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return StudentModel(
      uid: docId ?? (map['uid'] as String? ?? ''),
      firstName: map['firstName'] as String? ?? '',
      lastName: map['lastName'] as String? ?? '',
      schoolName: map['schoolName'] as String?,
      className: map['className'] as String?,
      classId: map['classId'] as String?,
      studentNo: map['studentNo'] as String?,
      parentUids: List<String>.from(map['parentUids'] as List? ?? const []),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
    );
  }
}
