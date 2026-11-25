import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/schedule_item_model.dart';

abstract interface class ScheduleRepository {
  Future<List<ScheduleItemModel>> getSchedule({required String classId});
  Stream<List<ScheduleItemModel>> streamSchedule({required String classId});

  Future<List<ScheduleItemModel>> getTeacherSchedule({
    required String teacherUid,
  });
  Stream<List<ScheduleItemModel>> streamTeacherSchedule({
    required String teacherUid,
  });

  Future<void> saveScheduleItem({
    required ScheduleItemModel item,
    String? classId,
  });

  Future<void> deleteScheduleItem({
    required String itemId,
    String? teacherUid,
    String? classId,
  });

  Future<void> batchSaveSchedule({
    required List<ScheduleItemModel> items,
    String? classId,
    String? teacherUid,
  });
}

class FirebaseScheduleRepository implements ScheduleRepository {
  static const _requestTimeout = Duration(seconds: 15);

  FirebaseScheduleRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _classScheduleRef(String classId) =>
      _firestore.collection('classes').doc(classId).collection('schedule');

  CollectionReference<Map<String, dynamic>> _teacherScheduleRef(
          String teacherUid) =>
      _firestore.collection('teachers').doc(teacherUid).collection('schedule');

  List<ScheduleItemModel> _sortItems(List<ScheduleItemModel> items) {
    return items..sort((a, b) {
      final dayCompare = a.dayIndex.compareTo(b.dayIndex);
      if (dayCompare != 0) return dayCompare;
      return a.startTime.compareTo(b.startTime);
    });
  }

  @override
  Future<List<ScheduleItemModel>> getSchedule({
    required String classId,
  }) async {
    try {
      final snapshot = await _classScheduleRef(classId)
          .get()
          .timeout(_requestTimeout);
      final items = snapshot.docs
          .map((doc) => ScheduleItemModel.fromMap(doc.data(), doc.id))
          .toList();
      return _sortItems(items);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<List<ScheduleItemModel>> streamSchedule({
    required String classId,
  }) {
    return _classScheduleRef(classId)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map((doc) => ScheduleItemModel.fromMap(doc.data(), doc.id))
              .toList();
          return _sortItems(items);
        });
  }

  @override
  Future<List<ScheduleItemModel>> getTeacherSchedule({
    required String teacherUid,
  }) async {
    try {
      final snapshot = await _teacherScheduleRef(teacherUid)
          .get()
          .timeout(_requestTimeout);
      final items = snapshot.docs
          .map((doc) => ScheduleItemModel.fromMap(doc.data(), doc.id))
          .toList();
      return _sortItems(items);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<List<ScheduleItemModel>> streamTeacherSchedule({
    required String teacherUid,
  }) {
    return _teacherScheduleRef(teacherUid)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map((doc) => ScheduleItemModel.fromMap(doc.data(), doc.id))
              .toList();
          return _sortItems(items);
        });
  }

  @override
  Future<void> saveScheduleItem({
    required ScheduleItemModel item,
    String? classId,
  }) async {
    try {
      final effectiveClassId = classId ?? item.classId;
      final docId = item.id.isNotEmpty
          ? item.id
          : (item.teacherUid != null && item.teacherUid!.isNotEmpty
              ? _teacherScheduleRef(item.teacherUid!).doc().id
              : (effectiveClassId != null
                  ? _classScheduleRef(effectiveClassId).doc().id
                  : _firestore.collection('tmp').doc().id));

      final savedItem = item.copyWith(id: docId, classId: effectiveClassId);
      final data = savedItem.toMap();

      // 1. Öğretmenin kendi programı altına kaydet
      if (savedItem.teacherUid != null && savedItem.teacherUid!.isNotEmpty) {
        await _teacherScheduleRef(savedItem.teacherUid!)
            .doc(docId)
            .set(data, SetOptions(merge: true))
            .timeout(_requestTimeout);
      }

      // 2. İlgili sınıf varsa o sınıfın schedule altına da senkronize et
      if (effectiveClassId != null && effectiveClassId.isNotEmpty) {
        await _classScheduleRef(effectiveClassId)
            .doc(docId)
            .set(data, SetOptions(merge: true))
            .timeout(_requestTimeout);
      }
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> deleteScheduleItem({
    required String itemId,
    String? teacherUid,
    String? classId,
  }) async {
    try {
      if (teacherUid != null && teacherUid.isNotEmpty) {
        await _teacherScheduleRef(teacherUid)
            .doc(itemId)
            .delete()
            .timeout(_requestTimeout);
      }
      if (classId != null && classId.isNotEmpty) {
        await _classScheduleRef(classId)
            .doc(itemId)
            .delete()
            .timeout(_requestTimeout);
      }
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> batchSaveSchedule({
    required List<ScheduleItemModel> items,
    String? classId,
    String? teacherUid,
  }) async {
    try {
      final batch = _firestore.batch();

      for (final item in items) {
        final effectiveClassId = classId ?? item.classId;
        final docId = item.id.isNotEmpty
            ? item.id
            : (teacherUid != null
                ? _teacherScheduleRef(teacherUid).doc().id
                : _firestore.collection('tmp').doc().id);

        final savedItem = item.copyWith(id: docId, classId: effectiveClassId);
        final data = savedItem.toMap();

        if (teacherUid != null && teacherUid.isNotEmpty) {
          batch.set(
            _teacherScheduleRef(teacherUid).doc(docId),
            data,
            SetOptions(merge: true),
          );
        }
        if (effectiveClassId != null && effectiveClassId.isNotEmpty) {
          batch.set(
            _classScheduleRef(effectiveClassId).doc(docId),
            data,
            SetOptions(merge: true),
          );
        }
      }
      await batch.commit().timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }
}
