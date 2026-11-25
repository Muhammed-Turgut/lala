import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/parent_model.dart';
import 'package:lala/core/models/parent_preference_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/core/models/teacher_model.dart';

abstract interface class ProfileRepository {
  Future<ParentModel?> getParentProfile(String uid);
  Stream<ParentModel?> streamParentProfile(String uid);
  Future<void> updateParentProfile(ParentModel parent);

  Future<TeacherModel?> getTeacherProfile(String uid);
  Stream<TeacherModel?> streamTeacherProfile(String uid);
  Future<void> updateTeacherProfile(TeacherModel teacher);

  Future<ParentPreferenceModel> getParentPreferences(String parentUid);
  Future<void> saveParentPreferences(
    String parentUid,
    ParentPreferenceModel preferences,
  );

  Future<List<StudentModel>> getStudentsForParent(List<String> childUids);
  Future<List<StudentModel>> getStudentsByClass(String classId);
  Future<StudentModel?> getStudent(String studentId);
  Future<void> saveStudent(StudentModel student);
}

class FirebaseProfileRepository implements ProfileRepository {
  static const _requestTimeout = Duration(seconds: 15);

  FirebaseProfileRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _parentsRef =>
      _firestore.collection('parents');

  CollectionReference<Map<String, dynamic>> get _teachersRef =>
      _firestore.collection('teachers');

  CollectionReference<Map<String, dynamic>> get _studentsRef =>
      _firestore.collection('students');

  @override
  Future<ParentModel?> getParentProfile(String uid) async {
    try {
      final doc = await _parentsRef.doc(uid).get().timeout(_requestTimeout);
      if (!doc.exists || doc.data() == null) return null;
      return ParentModel.fromMap(doc.data()!);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<ParentModel?> streamParentProfile(String uid) {
    return _parentsRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return ParentModel.fromMap(doc.data()!);
    });
  }

  @override
  Future<void> updateParentProfile(ParentModel parent) async {
    try {
      await _parentsRef
          .doc(parent.uid)
          .set(parent.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<TeacherModel?> getTeacherProfile(String uid) async {
    try {
      final doc = await _teachersRef.doc(uid).get().timeout(_requestTimeout);
      if (!doc.exists || doc.data() == null) return null;
      return TeacherModel.fromMap(doc.data()!);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<TeacherModel?> streamTeacherProfile(String uid) {
    return _teachersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return TeacherModel.fromMap(doc.data()!);
    });
  }

  @override
  Future<void> updateTeacherProfile(TeacherModel teacher) async {
    try {
      await _teachersRef
          .doc(teacher.uid)
          .set(teacher.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<ParentPreferenceModel> getParentPreferences(String parentUid) async {
    try {
      final doc = await _parentsRef
          .doc(parentUid)
          .collection('settings')
          .doc('preferences')
          .get()
          .timeout(_requestTimeout);
      if (!doc.exists || doc.data() == null) {
        return const ParentPreferenceModel();
      }
      return ParentPreferenceModel.fromMap(doc.data()!);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> saveParentPreferences(
    String parentUid,
    ParentPreferenceModel preferences,
  ) async {
    try {
      await _parentsRef
          .doc(parentUid)
          .collection('settings')
          .doc('preferences')
          .set(preferences.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<List<StudentModel>> getStudentsForParent(
    List<String> childUids,
  ) async {
    if (childUids.isEmpty) return const [];
    try {
      // If <= 30 items, can use whereIn
      final chunks = <List<String>>[];
      for (var i = 0; i < childUids.length; i += 30) {
        chunks.add(
          childUids.sublist(
            i,
            i + 30 > childUids.length ? childUids.length : i + 30,
          ),
        );
      }

      final results = <StudentModel>[];
      for (final chunk in chunks) {
        final snapshot = await _studentsRef
            .where(FieldPath.documentId, whereIn: chunk)
            .get()
            .timeout(_requestTimeout);
        results.addAll(
          snapshot.docs.map((doc) => StudentModel.fromMap(doc.data())),
        );
      }
      return results;
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<List<StudentModel>> getStudentsByClass(String classId) async {
    try {
      final snapshot = await _studentsRef
          .where('className', isEqualTo: classId)
          .get()
          .timeout(_requestTimeout);
      return snapshot.docs
          .map((doc) => StudentModel.fromMap(doc.data()))
          .toList();
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<StudentModel?> getStudent(String studentId) async {
    try {
      final doc = await _studentsRef.doc(studentId).get().timeout(_requestTimeout);
      if (!doc.exists || doc.data() == null) return null;
      return StudentModel.fromMap(doc.data()!);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> saveStudent(StudentModel student) async {
    try {
      await _studentsRef
          .doc(student.uid)
          .set(student.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }
}
