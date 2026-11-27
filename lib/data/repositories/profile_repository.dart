import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/parent_model.dart';
import 'package:lala/core/models/parent_preference_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/core/models/teacher_preference_model.dart';

abstract interface class ProfileRepository {
  Future<ParentModel?> getParentProfile(String uid);
  Stream<ParentModel?> streamParentProfile(String uid);
  Future<void> updateParentProfile(ParentModel parent);
  Future<String> uploadParentAvatar({
    required String parentUid,
    required File imageFile,
  });

  Future<TeacherModel?> getTeacherProfile(String uid);
  Stream<TeacherModel?> streamTeacherProfile(String uid);
  Future<void> updateTeacherProfile(TeacherModel teacher);

  Future<ParentPreferenceModel> getParentPreferences(String parentUid);
  Future<void> saveParentPreferences(
    String parentUid,
    ParentPreferenceModel preferences,
  );

  Future<TeacherPreferenceModel> getTeacherPreferences(String teacherUid);
  Future<void> saveTeacherPreferences(
    String teacherUid,
    TeacherPreferenceModel preferences,
  );

  Future<List<StudentModel>> getStudentsForParent(List<String> childUids);
  Future<List<StudentModel>> resolveChildrenForParent(ParentModel parent);
  Future<List<StudentModel>> getStudentsByClass(String classId);
  Future<StudentModel?> getStudent(String studentId);
  Future<void> saveStudent(StudentModel student);
}

class FirebaseProfileRepository implements ProfileRepository {
  static const _requestTimeout = Duration(seconds: 15);

  FirebaseProfileRepository({
    FirebaseFirestore? firestore,
    this._storage,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage? _storage;

  FirebaseStorage get _storageInstance => _storage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _parentsRef =>
      _firestore.collection('parents');

  CollectionReference<Map<String, dynamic>> get _teachersRef =>
      _firestore.collection('teachers');

  CollectionReference<Map<String, dynamic>> get _studentsRef =>
      _firestore.collection('students');

  CollectionReference<Map<String, dynamic>> get _classesRef =>
      _firestore.collection('classes');

  @override
  Future<ParentModel?> getParentProfile(String uid) async {
    try {
      final doc = await _parentsRef.doc(uid).get().timeout(_requestTimeout);
      if (!doc.exists || doc.data() == null) return null;
      return ParentModel.fromMap(doc.data()!);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        debugPrint('getParentProfile permission-denied for $uid: returning null fallback');
        return null;
      }
      rethrow;
    } on TimeoutException {
      return null;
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
  Future<String> uploadParentAvatar({
    required String parentUid,
    required File imageFile,
  }) async {
    try {
      final ref = _storageInstance
          .ref()
          .child('parents')
          .child(parentUid)
          .child('avatar.jpg');
      final task = await ref
          .putFile(imageFile)
          .timeout(const Duration(seconds: 45));
      return await task.ref.getDownloadURL();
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
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        debugPrint('getTeacherProfile permission-denied for $uid: returning null fallback');
        return null;
      }
      rethrow;
    } on TimeoutException {
      return null;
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
  Future<TeacherPreferenceModel> getTeacherPreferences(
    String teacherUid,
  ) async {
    try {
      final doc = await _teachersRef
          .doc(teacherUid)
          .collection('settings')
          .doc('preferences')
          .get()
          .timeout(_requestTimeout);
      if (!doc.exists || doc.data() == null) {
        return const TeacherPreferenceModel();
      }
      return TeacherPreferenceModel.fromMap(doc.data()!);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> saveTeacherPreferences(
    String teacherUid,
    TeacherPreferenceModel preferences,
  ) async {
    try {
      await _teachersRef
          .doc(teacherUid)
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
          snapshot.docs.map((doc) => StudentModel.fromMap(doc.data(), doc.id)),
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
  Future<List<StudentModel>> resolveChildrenForParent(ParentModel parent) async {
    if (parent.childUids.isEmpty) return const [];
    try {
      final resolvedByUid = <String, StudentModel>{};

      // 1. Öncelikle childClassMap üzerinden classes/{classId}/students/{uid} belgelerini oku
      for (final studentUid in parent.childUids) {
        final mappedClassId = parent.childClassMap[studentUid];
        if (mappedClassId != null && mappedClassId.isNotEmpty) {
          final snap = await _classesRef
              .doc(mappedClassId)
              .collection('students')
              .doc(studentUid)
              .get()
              .timeout(_requestTimeout);
          if (snap.exists && snap.data() != null) {
            final parsed = StudentModel.fromMap(snap.data()!, snap.id);
            resolvedByUid[studentUid] = parsed.copyWith(
              classId: parsed.classId ?? mappedClassId,
            );
          }
        }
      }

      // 2. Eksik kalan öğrencileri kök students koleksiyonundan tamamla
      final remainingAfterClassMap = parent.childUids
          .where((uid) => !resolvedByUid.containsKey(uid))
          .toList();
      if (remainingAfterClassMap.isNotEmpty) {
        final rootStudents = await getStudentsForParent(remainingAfterClassMap);
        for (final st in rootStudents) {
          resolvedByUid[st.uid] = st;
        }
      }

      // 3. Hâlâ bulunamayan (eski bağlantılı) öğrenciler varsa classes.studentUids üzerinden bul ve iyileştir
      final stillUnresolved = parent.childUids
          .where((uid) => !resolvedByUid.containsKey(uid))
          .toList();
      for (final unresolvedUid in stillUnresolved) {
        final classQuery = await _classesRef
            .where('studentUids', arrayContains: unresolvedUid)
            .limit(1)
            .get()
            .timeout(_requestTimeout);
        if (classQuery.docs.isNotEmpty) {
          final classDoc = classQuery.docs.first;
          final stSnap = await classDoc.reference
              .collection('students')
              .doc(unresolvedUid)
              .get()
              .timeout(_requestTimeout);
          if (stSnap.exists && stSnap.data() != null) {
            final parsed = StudentModel.fromMap(stSnap.data()!, stSnap.id);
            final healed = parsed.copyWith(
              classId: classDoc.id,
              className:
                  parsed.className ?? (classDoc.data()['name'] as String?),
              schoolName: parsed.schoolName ??
                  (classDoc.data()['schoolName'] as String?),
            );
            resolvedByUid[unresolvedUid] = healed;
            await _studentsRef
                .doc(unresolvedUid)
                .set(healed.toMap(), SetOptions(merge: true))
                .timeout(_requestTimeout);
          }
        }
      }

      // 4. classId alanı eksik olan öğrenciler için de sınıf eşlemesini tamamla
      for (final entry in resolvedByUid.entries.toList()) {
        final st = entry.value;
        if (st.classId == null || st.classId!.isEmpty) {
          final classQuery = await _classesRef
              .where('studentUids', arrayContains: st.uid)
              .limit(1)
              .get()
              .timeout(_requestTimeout);
          if (classQuery.docs.isNotEmpty) {
            final classDoc = classQuery.docs.first;
            resolvedByUid[entry.key] = st.copyWith(
              classId: classDoc.id,
              className: st.className ?? (classDoc.data()['name'] as String?),
            );
          }
        }
      }

      return parent.childUids
          .where(resolvedByUid.containsKey)
          .map((uid) => resolvedByUid[uid]!)
          .toList();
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
          .map((doc) => StudentModel.fromMap(doc.data(), doc.id))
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
      final doc =
          await _studentsRef.doc(studentId).get().timeout(_requestTimeout);
      if (!doc.exists || doc.data() == null) return null;
      return StudentModel.fromMap(doc.data()!, doc.id);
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
