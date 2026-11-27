import 'package:lala/core/models/course_catalog_entry.dart';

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
    this.branchKey,
    this.title,
    this.photoUrl,
    this.consultationDays,
    this.consultationHours,
    this.classIds = const [],
    this.fcmTokens = const [],
  });

  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final String? schoolName;
  final String? subject;
  final String? branchKey;
  final String? title;
  final String? photoUrl;
  final String? consultationDays;
  final String? consultationHours;
  final List<String> classIds;
  final List<String> fcmTokens;
  final DateTime createdAt;

  String get fullName => '$firstName $lastName'.trim();

  String get effectiveBranchKey {
    if (branchKey != null && branchKey!.isNotEmpty) {
      return branchKey!;
    }
    return CourseCatalogEntry.normalizeKey(subject ?? title);
  }

  TeacherModel copyWith({
    String? uid,
    String? firstName,
    String? lastName,
    String? email,
    DateTime? createdAt,
    String? phoneNumber,
    String? schoolName,
    String? subject,
    String? branchKey,
    String? title,
    String? photoUrl,
    String? consultationDays,
    String? consultationHours,
    List<String>? classIds,
    List<String>? fcmTokens,
  }) {
    return TeacherModel(
      uid: uid ?? this.uid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      schoolName: schoolName ?? this.schoolName,
      subject: subject ?? this.subject,
      branchKey: branchKey ?? this.branchKey,
      title: title ?? this.title,
      photoUrl: photoUrl ?? this.photoUrl,
      consultationDays: consultationDays ?? this.consultationDays,
      consultationHours: consultationHours ?? this.consultationHours,
      classIds: classIds ?? this.classIds,
      fcmTokens: fcmTokens ?? this.fcmTokens,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'schoolName': schoolName,
      'subject': subject,
      'branchKey': branchKey,
      'title': title,
      'photoUrl': photoUrl,
      'consultationDays': consultationDays,
      'consultationHours': consultationHours,
      'classIds': classIds,
      'fcmTokens': fcmTokens,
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
      branchKey: map['branchKey'] as String?,
      title: map['title'] as String?,
      photoUrl: map['photoUrl'] as String?,
      consultationDays: map['consultationDays'] as String?,
      consultationHours: map['consultationHours'] as String?,
      classIds: List<String>.from(map['classIds'] as List? ?? const []),
      fcmTokens: List<String>.from(map['fcmTokens'] as List? ?? const []),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
