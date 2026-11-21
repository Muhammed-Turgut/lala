class StudentModel {
  const StudentModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.createdAt,
    this.schoolName,
    this.className,
    this.parentUids = const [],
  });

  final String uid;
  final String firstName;
  final String lastName;
  final String? schoolName;
  final String? className;
  final List<String> parentUids;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'schoolName': schoolName,
      'className': className,
      'parentUids': parentUids,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      uid: map['uid'] as String,
      firstName: map['firstName'] as String,
      lastName: map['lastName'] as String,
      schoolName: map['schoolName'] as String?,
      className: map['className'] as String?,
      parentUids: List<String>.from(map['parentUids'] as List? ?? const []),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
