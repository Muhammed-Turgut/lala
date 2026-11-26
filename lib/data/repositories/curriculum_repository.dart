import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/curriculum_progress_model.dart';
import 'package:lala/core/models/curriculum_unit_model.dart';

abstract interface class CurriculumRepository {
  Stream<List<CurriculumUnitModel>> streamUnits({
    required String classId,
    required String courseKey,
  });
  Future<List<CurriculumUnitModel>> getUnits({
    required String classId,
    required String courseKey,
  });

  Stream<CurriculumProgressModel?> streamProgress({
    required String classId,
    required String courseKey,
  });
  Future<CurriculumProgressModel?> getProgress({
    required String classId,
    required String courseKey,
  });

  Future<CurriculumUnitModel> saveUnit(CurriculumUnitModel unit);
  Future<void> deleteUnit({
    required String classId,
    required String courseKey,
    required String unitId,
  });
  Future<void> reorderUnits({
    required String classId,
    required String courseKey,
    required List<CurriculumUnitModel> orderedUnits,
  });

  Future<void> saveProgress(CurriculumProgressModel progress);
  Future<void> replaceUnitsFromTemplate({
    required String classId,
    required String courseKey,
    required List<CurriculumUnitModel> units,
    required CurriculumProgressModel initialProgress,
  });
}

class FirebaseCurriculumRepository implements CurriculumRepository {
  static const _requestTimeout = Duration(seconds: 15);

  FirebaseCurriculumRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _courseDoc(
    String classId,
    String courseKey,
  ) =>
      _firestore
          .collection('classes')
          .doc(classId)
          .collection('curriculum')
          .doc(courseKey);

  CollectionReference<Map<String, dynamic>> _unitsRef(
    String classId,
    String courseKey,
  ) =>
      _courseDoc(classId, courseKey).collection('units');

  @override
  Stream<List<CurriculumUnitModel>> streamUnits({
    required String classId,
    required String courseKey,
  }) {
    return _unitsRef(classId, courseKey)
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CurriculumUnitModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<List<CurriculumUnitModel>> getUnits({
    required String classId,
    required String courseKey,
  }) async {
    try {
      final snapshot = await _unitsRef(classId, courseKey)
          .orderBy('order')
          .get()
          .timeout(_requestTimeout);
      return snapshot.docs
          .map((doc) => CurriculumUnitModel.fromMap(doc.data(), doc.id))
          .toList();
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<CurriculumProgressModel?> streamProgress({
    required String classId,
    required String courseKey,
  }) {
    return _courseDoc(classId, courseKey).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return CurriculumProgressModel.fromMap(doc.data()!, doc.id);
    });
  }

  @override
  Future<CurriculumProgressModel?> getProgress({
    required String classId,
    required String courseKey,
  }) async {
    try {
      final doc = await _courseDoc(classId, courseKey)
          .get()
          .timeout(_requestTimeout);
      if (!doc.exists || doc.data() == null) return null;
      return CurriculumProgressModel.fromMap(doc.data()!, doc.id);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<CurriculumUnitModel> saveUnit(CurriculumUnitModel unit) async {
    try {
      final col = _unitsRef(unit.classId, unit.courseKey);
      final docRef = unit.id.isNotEmpty ? col.doc(unit.id) : col.doc();
      final saved = unit.copyWith(id: docRef.id);
      await docRef
          .set(saved.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
      return saved;
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> deleteUnit({
    required String classId,
    required String courseKey,
    required String unitId,
  }) async {
    try {
      await _unitsRef(classId, courseKey)
          .doc(unitId)
          .delete()
          .timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> reorderUnits({
    required String classId,
    required String courseKey,
    required List<CurriculumUnitModel> orderedUnits,
  }) async {
    try {
      final batch = _firestore.batch();
      final col = _unitsRef(classId, courseKey);
      for (var i = 0; i < orderedUnits.length; i++) {
        final u = orderedUnits[i].copyWith(order: i);
        batch.set(col.doc(u.id), u.toMap(), SetOptions(merge: true));
      }
      await batch.commit().timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> saveProgress(CurriculumProgressModel progress) async {
    try {
      await _courseDoc(progress.classId, progress.courseKey)
          .set(progress.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> replaceUnitsFromTemplate({
    required String classId,
    required String courseKey,
    required List<CurriculumUnitModel> units,
    required CurriculumProgressModel initialProgress,
  }) async {
    try {
      final existing = await getUnits(classId: classId, courseKey: courseKey);
      final batch = _firestore.batch();
      final col = _unitsRef(classId, courseKey);

      for (final old in existing) {
        batch.delete(col.doc(old.id));
      }

      String? firstId;
      for (var i = 0; i < units.length; i++) {
        final u = units[i];
        final docRef = u.id.isNotEmpty ? col.doc(u.id) : col.doc();
        firstId ??= docRef.id;
        batch.set(
          docRef,
          u
              .copyWith(
                id: docRef.id,
                classId: classId,
                courseKey: courseKey,
                order: i,
              )
              .toMap(),
        );
      }

      final progressToSave = initialProgress.copyWith(
        classId: classId,
        courseKey: courseKey,
        currentUnitId: firstId,
        completedUnitIds: const [],
      );

      batch.set(
        _courseDoc(classId, courseKey),
        progressToSave.toMap(),
        SetOptions(merge: true),
      );

      await batch.commit().timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }
}
