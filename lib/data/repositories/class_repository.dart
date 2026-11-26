import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_gallery_item_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/student_model.dart';

abstract interface class ClassRepository {
  Future<List<ClassHomeworkModel>> getHomeworks({required String classId});
  Stream<List<ClassHomeworkModel>> streamHomeworks({required String classId});
  Future<void> addHomework({
    required String classId,
    required ClassHomeworkModel homework,
  });
  Future<void> updateHomework({
    required String classId,
    required ClassHomeworkModel homework,
  });
  Future<void> deleteHomework({
    required String classId,
    required String homeworkId,
  });
  Future<void> toggleHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required bool isCompleted,
  });
  Future<void> toggleStudentHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required String studentUid,
    required bool isCompleted,
  });

  Future<List<ClassFeedModel>> getFeeds({required String classId});
  Stream<List<ClassFeedModel>> streamFeeds({required String classId});
  Future<void> addFeed({
    required String classId,
    required ClassFeedModel feed,
  });
  Future<void> deleteFeed({
    required String classId,
    required String feedId,
  });

  Future<List<ClassGalleryItemModel>> getGallery({required String classId});
  Stream<List<ClassGalleryItemModel>> streamGallery({required String classId});
  Future<void> addGalleryItem({
    required String classId,
    required ClassGalleryItemModel item,
  });
  Future<void> deleteGalleryItem({
    required String classId,
    required String itemId,
  });
  Future<String> uploadGalleryImage({
    required String classId,
    required File imageFile,
  });
  Future<void> toggleGalleryItemLike({
    required String classId,
    required String itemId,
    required String userUid,
    required bool isLiked,
  });
  Future<void> addGalleryComment({
    required String classId,
    required String itemId,
    required GalleryCommentModel comment,
  });
  Stream<List<GalleryCommentModel>> streamGalleryComments({
    required String classId,
    required String itemId,
  });
  Future<void> addCourseToClass({
    required String classId,
    required String courseName,
  });

  Future<ClassModel?> getClass({required String classId});
  Future<ClassModel?> getClassByInviteCode(String inviteCode);
  Future<List<ClassModel>> getClassesForTeacher({required String teacherUid});
  Future<ClassModel> saveClass(ClassModel classModel);

  Future<void> addStudentToClass({
    required String classId,
    required StudentModel student,
  });
  Future<List<StudentModel>> getStudentsForClass({required String classId});
  Stream<List<StudentModel>> streamStudentsForClass({required String classId});
  Future<void> linkParentToStudent({
    required String parentUid,
    required String classId,
    required String studentUid,
  });
}

class FirebaseClassRepository implements ClassRepository {
  static const _requestTimeout = Duration(seconds: 25);

  FirebaseClassRepository({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> _homeworksRef(String classId) =>
      _firestore.collection('classes').doc(classId).collection('homeworks');

  CollectionReference<Map<String, dynamic>> _feedsRef(String classId) =>
      _firestore.collection('classes').doc(classId).collection('feeds');

  CollectionReference<Map<String, dynamic>> _galleryRef(String classId) =>
      _firestore.collection('classes').doc(classId).collection('gallery');

  CollectionReference<Map<String, dynamic>> _commentsRef(String classId, String itemId) =>
      _galleryRef(classId).doc(itemId).collection('comments');

  CollectionReference<Map<String, dynamic>> _studentsRef(String classId) =>
      _firestore.collection('classes').doc(classId).collection('students');

  CollectionReference<Map<String, dynamic>> get _classesRef =>
      _firestore.collection('classes');

  @override
  Future<List<ClassGalleryItemModel>> getGallery({
    required String classId,
  }) async {
    try {
      final snapshot = await _galleryRef(classId)
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(_requestTimeout);
      return snapshot.docs
          .map((doc) => ClassGalleryItemModel.fromMap(doc.data(), doc.id))
          .toList();
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<List<ClassGalleryItemModel>> streamGallery({
    required String classId,
  }) {
    return _galleryRef(classId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ClassGalleryItemModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<void> addGalleryItem({
    required String classId,
    required ClassGalleryItemModel item,
  }) async {
    try {
      final docRef = item.id.isNotEmpty
          ? _galleryRef(classId).doc(item.id)
          : _galleryRef(classId).doc();
      final savedItem = item.copyWith(id: docRef.id, classId: classId);
      await docRef
          .set(savedItem.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> deleteGalleryItem({
    required String classId,
    required String itemId,
  }) async {
    try {
      await _galleryRef(classId).doc(itemId).delete().timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<String> uploadGalleryImage({
    required String classId,
    required File imageFile,
  }) async {
    try {
      final effectiveClassId = classId.isNotEmpty ? classId : 'general';
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('classes/$effectiveClassId/gallery/$fileName');
      final uploadTask = await ref.putFile(imageFile).timeout(const Duration(seconds: 60));
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } on FirebaseException catch (e) {
      debugPrint('FirebaseStorage upload error: ${e.code} - ${e.message}');
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    } catch (e) {
      debugPrint('uploadGalleryImage generic error: $e');
      throw const AppException(AppError.unknown);
    }
  }

  @override
  Future<void> toggleGalleryItemLike({
    required String classId,
    required String itemId,
    required String userUid,
    required bool isLiked,
  }) async {
    try {
      final docRef = _galleryRef(classId).doc(itemId);
      if (isLiked) {
        await docRef.update({
          'likeUids': FieldValue.arrayUnion([userUid]),
        }).timeout(_requestTimeout);
      } else {
        await docRef.update({
          'likeUids': FieldValue.arrayRemove([userUid]),
        }).timeout(_requestTimeout);
      }
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> addGalleryComment({
    required String classId,
    required String itemId,
    required GalleryCommentModel comment,
  }) async {
    try {
      final docRef = _commentsRef(classId, itemId).doc();
      final saved = GalleryCommentModel(
        id: docRef.id,
        authorName: comment.authorName,
        content: comment.content,
        createdAt: comment.createdAt,
      );
      await docRef.set(saved.toMap()).timeout(_requestTimeout);

      await _galleryRef(classId).doc(itemId).update({
        'commentCount': FieldValue.increment(1),
      }).timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<List<GalleryCommentModel>> streamGalleryComments({
    required String classId,
    required String itemId,
  }) {
    return _commentsRef(classId, itemId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => GalleryCommentModel.fromMap(doc.data(), doc.id))
              .toList();
          list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
          return list;
        });
  }

  @override
  Future<void> addCourseToClass({
    required String classId,
    required String courseName,
  }) async {
    try {
      await _classesRef.doc(classId).update({
        'courses': FieldValue.arrayUnion([courseName.trim()]),
      }).timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<List<ClassHomeworkModel>> getHomeworks({
    required String classId,
  }) async {
    try {
      final snapshot = await _homeworksRef(classId)
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(_requestTimeout);
      return snapshot.docs
          .map((doc) => ClassHomeworkModel.fromMap(doc.data(), doc.id))
          .toList();
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<List<ClassHomeworkModel>> streamHomeworks({
    required String classId,
  }) {
    return _homeworksRef(classId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ClassHomeworkModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<void> addHomework({
    required String classId,
    required ClassHomeworkModel homework,
  }) async {
    try {
      final docRef = homework.id.isNotEmpty
          ? _homeworksRef(classId).doc(homework.id)
          : _homeworksRef(classId).doc();
      final data = homework.copyWith(id: docRef.id, classId: classId).toMap();
      await docRef.set(data).timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> updateHomework({
    required String classId,
    required ClassHomeworkModel homework,
  }) async {
    try {
      await _homeworksRef(classId)
          .doc(homework.id)
          .set(homework.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> deleteHomework({
    required String classId,
    required String homeworkId,
  }) async {
    try {
      await _homeworksRef(classId).doc(homeworkId).delete().timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> toggleHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required bool isCompleted,
  }) async {
    try {
      await _homeworksRef(classId).doc(homeworkId).update({
        'isCompleted': isCompleted,
      }).timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> toggleStudentHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required String studentUid,
    required bool isCompleted,
  }) async {
    try {
      final docRef = _homeworksRef(classId).doc(homeworkId);
      if (isCompleted) {
        await docRef.update({
          'completedStudentUids': FieldValue.arrayUnion([studentUid]),
        }).timeout(_requestTimeout);
      } else {
        await docRef.update({
          'completedStudentUids': FieldValue.arrayRemove([studentUid]),
        }).timeout(_requestTimeout);
      }
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<List<ClassFeedModel>> getFeeds({required String classId}) async {
    try {
      final snapshot = await _feedsRef(classId)
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(_requestTimeout);
      return snapshot.docs
          .map((doc) => ClassFeedModel.fromMap(doc.data(), doc.id))
          .toList();
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<List<ClassFeedModel>> streamFeeds({required String classId}) {
    return _feedsRef(classId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ClassFeedModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<void> addFeed({
    required String classId,
    required ClassFeedModel feed,
  }) async {
    try {
      final docRef = feed.id.isNotEmpty
          ? _feedsRef(classId).doc(feed.id)
          : _feedsRef(classId).doc();
      final data = feed.copyWith(id: docRef.id, classId: classId).toMap();
      await docRef.set(data).timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> deleteFeed({
    required String classId,
    required String feedId,
  }) async {
    try {
      await _feedsRef(classId).doc(feedId).delete().timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<ClassModel?> getClass({required String classId}) async {
    try {
      final doc = await _classesRef.doc(classId).get().timeout(_requestTimeout);
      if (!doc.exists || doc.data() == null) return null;
      return ClassModel.fromMap(doc.data()!, doc.id);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<List<ClassModel>> getClassesForTeacher({
    required String teacherUid,
  }) async {
    try {
      final snapshot = await _classesRef
          .where('teacherUids', arrayContains: teacherUid)
          .get()
          .timeout(_requestTimeout);
      return snapshot.docs
          .map((doc) => ClassModel.fromMap(doc.data(), doc.id))
          .toList();
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<ClassModel> saveClass(ClassModel classModel) async {
    try {
      final docRef = (classModel.id.isNotEmpty && !classModel.id.contains('/'))
          ? _classesRef.doc(classModel.id)
          : _classesRef.doc();
      final savedClass = classModel.copyWith(id: docRef.id);
      await docRef
          .set(savedClass.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
      return savedClass;
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<ClassModel?> getClassByInviteCode(String inviteCode) async {
    try {
      final snapshot = await _classesRef
          .where('inviteCode', isEqualTo: inviteCode.trim().toUpperCase())
          .limit(1)
          .get()
          .timeout(_requestTimeout);
      if (snapshot.docs.isEmpty) return null;
      return ClassModel.fromMap(snapshot.docs.first.data(), snapshot.docs.first.id);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> addStudentToClass({
    required String classId,
    required StudentModel student,
  }) async {
    try {
      final docRef = student.uid.isNotEmpty
          ? _studentsRef(classId).doc(student.uid)
          : _studentsRef(classId).doc();

      String? className = student.className;
      String? schoolName = student.schoolName;
      if (className == null || schoolName == null) {
        final classSnap =
            await _classesRef.doc(classId).get().timeout(_requestTimeout);
        final classData = classSnap.data();
        if (classData != null) {
          className ??= classData['name'] as String?;
          schoolName ??= classData['schoolName'] as String?;
        }
      }

      final savedStudent = student.copyWith(
        uid: docRef.id,
        classId: classId,
        className: className,
        schoolName: schoolName,
      );
      await docRef
          .set(savedStudent.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);

      // Veli tarafı sorguları için kök students koleksiyonuna da aynala
      await _firestore
          .collection('students')
          .doc(docRef.id)
          .set(savedStudent.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);

      // Increment student count in class doc
      await _classesRef.doc(classId).update({
        'studentCount': FieldValue.increment(1),
        'studentUids': FieldValue.arrayUnion([docRef.id]),
      }).timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<List<StudentModel>> getStudentsForClass({
    required String classId,
  }) async {
    try {
      final snapshot = await _studentsRef(classId)
          .orderBy('firstName')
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
  Stream<List<StudentModel>> streamStudentsForClass({
    required String classId,
  }) {
    return _studentsRef(classId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => StudentModel.fromMap(doc.data(), doc.id))
              .toList();
          list.sort((a, b) => a.firstName.compareTo(b.firstName));
          return list;
        });
  }

  @override
  Future<void> linkParentToStudent({
    required String parentUid,
    required String classId,
    required String studentUid,
  }) async {
    try {
      // 1. Veli belgesine hem childUids hem childClassMap kaydını ekle (Veli kendi belgesine kesinlikle yazabilir)
      await _firestore.collection('parents').doc(parentUid).set({
        'uid': parentUid,
        'childUids': FieldValue.arrayUnion([studentUid]),
        'childClassMap': {studentUid: classId},
      }, SetOptions(merge: true)).timeout(_requestTimeout);

      // 2. Sınıf ve öğrenci belgesine parentUids eklemeyi dene (yetki varsa yazılır, yetki yoksa ana veli bağlama işlemini engellemez)
      try {
        final classStudentRef = _studentsRef(classId).doc(studentUid);
        await classStudentRef.set({
          'classId': classId,
          'parentUids': FieldValue.arrayUnion([parentUid]),
        }, SetOptions(merge: true)).timeout(_requestTimeout);

        final studentSnap = await classStudentRef.get().timeout(_requestTimeout);
        if (studentSnap.exists && studentSnap.data() != null) {
          final classSnap =
              await _classesRef.doc(classId).get().timeout(_requestTimeout);
          final classData = classSnap.data();
          final currentStudent =
              StudentModel.fromMap(studentSnap.data()!, studentSnap.id);
          final syncedStudent = currentStudent.copyWith(
            classId: classId,
            className:
                currentStudent.className ?? (classData?['name'] as String?),
            schoolName: currentStudent.schoolName ??
                (classData?['schoolName'] as String?),
            parentUids: {
              ...currentStudent.parentUids,
              parentUid,
            }.toList(),
          );
          await _firestore
              .collection('students')
              .doc(studentUid)
              .set(syncedStudent.toMap(), SetOptions(merge: true))
              .timeout(_requestTimeout);
        }
      } catch (e) {
        debugPrint('Class/Student mirror write skipped due to rules: $e');
      }
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }
}
