class TeacherModel {
  const TeacherModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.createdAt,
    this.phoneNumber,
    this.schoolName,
    this.subject,
  });

  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final String? schoolName;
  final String? subject;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'schoolName': schoolName,
      'subject': subject,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TeacherModel.fromMap(Map<String, dynamic> map) {
    return TeacherModel(
      uid: map['uid'] as String,
      firstName: map['firstName'] as String,
      lastName: map['lastName'] as String,
      email: map['email'] as String,
      phoneNumber: map['phoneNumber'] as String?,
      schoolName: map['schoolName'] as String?,
      subject: map['subject'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
