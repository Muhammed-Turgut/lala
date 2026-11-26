class ParentModel {
  const ParentModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.createdAt,
    this.phoneNumber,
    this.photoUrl,
    this.childUids = const [],
    this.childClassMap = const {},
  });

  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final String? photoUrl;
  final List<String> childUids;

  /// studentUid -> classId eşlemesi (sınıf alt koleksiyonundan doğrudan öğrenci çözümlemek için)
  final Map<String, String> childClassMap;
  final DateTime createdAt;

  String get fullName => '$firstName $lastName'.trim();

  ParentModel copyWith({
    String? uid,
    String? firstName,
    String? lastName,
    String? email,
    DateTime? createdAt,
    String? phoneNumber,
    String? photoUrl,
    List<String>? childUids,
    Map<String, String>? childClassMap,
  }) {
    return ParentModel(
      uid: uid ?? this.uid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      childUids: childUids ?? this.childUids,
      childClassMap: childClassMap ?? this.childClassMap,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'childUids': childUids,
      'childClassMap': childClassMap,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ParentModel.fromMap(Map<String, dynamic> map) {
    final rawClassMap = map['childClassMap'] as Map?;
    final parsedClassMap = rawClassMap != null
        ? rawClassMap.map(
            (key, value) => MapEntry(key.toString(), value.toString()),
          )
        : const <String, String>{};

    return ParentModel(
      uid: map['uid'] as String? ?? '',
      firstName: map['firstName'] as String? ?? '',
      lastName: map['lastName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phoneNumber: map['phoneNumber'] as String?,
      photoUrl: map['photoUrl'] as String?,
      childUids: List<String>.from(map['childUids'] as List? ?? const []),
      childClassMap: parsedClassMap,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is String
              ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
              : (map['createdAt']?.runtimeType.toString() == 'Timestamp'
                  ? (map['createdAt'] as dynamic).toDate()
                  : DateTime.now()))
          : DateTime.now(),
    );
  }
}
