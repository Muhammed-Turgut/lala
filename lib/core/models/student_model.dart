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
    this.emergencyPhone,
    this.emergencyContactName,
    this.allergies,
    this.chronicDiseases,
    this.birthDate,
    this.address,
    this.bloodType,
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

  final String? emergencyPhone;
  final String? emergencyContactName;
  final String? allergies;
  final String? chronicDiseases;
  final DateTime? birthDate;
  final String? address;
  final String? bloodType;

  String get fullName => '$firstName $lastName'.trim();

  int? get calculatedAge {
    if (birthDate == null) return null;
    final now = DateTime.now();
    int age = now.year - birthDate!.year;
    if (now.month < birthDate!.month ||
        (now.month == birthDate!.month && now.day < birthDate!.day)) {
      age--;
    }
    return age >= 0 ? age : null;
  }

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
    String? emergencyPhone,
    String? emergencyContactName,
    String? allergies,
    String? chronicDiseases,
    DateTime? birthDate,
    String? address,
    String? bloodType,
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
      emergencyPhone: emergencyPhone ?? this.emergencyPhone,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      allergies: allergies ?? this.allergies,
      chronicDiseases: chronicDiseases ?? this.chronicDiseases,
      birthDate: birthDate ?? this.birthDate,
      address: address ?? this.address,
      bloodType: bloodType ?? this.bloodType,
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
      if (emergencyPhone != null) 'emergencyPhone': emergencyPhone,
      if (emergencyContactName != null)
        'emergencyContactName': emergencyContactName,
      if (allergies != null) 'allergies': allergies,
      if (chronicDiseases != null) 'chronicDiseases': chronicDiseases,
      if (birthDate != null) 'birthDate': birthDate!.toIso8601String(),
      if (address != null) 'address': address,
      if (bloodType != null) 'bloodType': bloodType,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    DateTime? parsedBirthDate;
    if (map['birthDate'] != null) {
      if (map['birthDate'] is String) {
        parsedBirthDate = DateTime.tryParse(map['birthDate'] as String);
      } else if (map['birthDate']?.runtimeType.toString() == 'Timestamp') {
        parsedBirthDate = (map['birthDate'] as dynamic).toDate();
      }
    }

    return StudentModel(
      uid: docId ?? (map['uid']?.toString() ?? ''),
      firstName: map['firstName']?.toString() ?? '',
      lastName: map['lastName']?.toString() ?? '',
      schoolName: map['schoolName']?.toString(),
      className: map['className']?.toString(),
      classId: map['classId']?.toString(),
      studentNo: map['studentNo']?.toString(),
      parentUids: List<String>.from(map['parentUids'] as List? ?? const []),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is String
              ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
              : (map['createdAt']?.runtimeType.toString() == 'Timestamp'
                  ? (map['createdAt'] as dynamic).toDate()
                  : DateTime.now()))
          : DateTime.now(),
      emergencyPhone: map['emergencyPhone']?.toString(),
      emergencyContactName: map['emergencyContactName']?.toString(),
      allergies: map['allergies']?.toString(),
      chronicDiseases: map['chronicDiseases']?.toString(),
      birthDate: parsedBirthDate,
      address: map['address']?.toString(),
      bloodType: map['bloodType']?.toString(),
    );
  }
}
