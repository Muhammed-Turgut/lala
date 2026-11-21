class ParentModel {
  const ParentModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.createdAt,
    this.phoneNumber,
    this.childUids = const [],
  });

  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final List<String> childUids;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'childUids': childUids,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ParentModel.fromMap(Map<String, dynamic> map) {
    return ParentModel(
      uid: map['uid'] as String,
      firstName: map['firstName'] as String,
      lastName: map['lastName'] as String,
      email: map['email'] as String,
      phoneNumber: map['phoneNumber'] as String?,
      childUids: List<String>.from(map['childUids'] as List? ?? const []),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
