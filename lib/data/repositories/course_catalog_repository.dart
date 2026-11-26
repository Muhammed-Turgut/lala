import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:lala/core/constants/meb_curriculum_data.dart';
import 'package:lala/core/models/course_catalog_entry.dart';

abstract interface class CourseCatalogRepository {
  Future<void> ensureSeeded({String academicYear});
  Future<List<CourseCatalogEntry>> getAllCourses({String academicYear});
  Future<List<CourseCatalogEntry>> getCoursesForGrade(
    int gradeLevel, {
    String academicYear,
  });
  Future<List<CurriculumTemplateUnit>> getTemplateUnits({
    required int gradeLevel,
    required String courseKey,
    String academicYear,
  });
}

class FirebaseCourseCatalogRepository implements CourseCatalogRepository {
  static const _requestTimeout = Duration(seconds: 15);

  FirebaseCourseCatalogRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  bool _seedAttempted = false;

  DocumentReference<Map<String, dynamic>> _yearDoc(String academicYear) =>
      _firestore.collection('courseCatalog').doc(academicYear);

  CollectionReference<Map<String, dynamic>> _coursesRef(String academicYear) =>
      _yearDoc(academicYear).collection('courses');

  CollectionReference<Map<String, dynamic>> _templatesRef(
    String academicYear,
  ) =>
      _firestore
          .collection('curriculumTemplates')
          .doc(academicYear)
          .collection('items');

  @override
  Future<void> ensureSeeded({
    String academicYear = MebCurriculumData.currentAcademicYear,
  }) async {
    if (_seedAttempted) return;
    _seedAttempted = true;

    try {
      final metaSnapshot =
          await _yearDoc(academicYear).get().timeout(_requestTimeout);
      final currentVersion =
          (metaSnapshot.data()?['seededVersion'] as num?)?.toInt() ?? 0;

      if (currentVersion >= MebCurriculumData.catalogVersion) {
        return;
      }

      final batch = _firestore.batch();
      for (final course in MebCurriculumData.defaultCatalog) {
        batch.set(
          _coursesRef(academicYear).doc(course.key),
          course.copyWith(academicYear: academicYear).toMap(),
          SetOptions(merge: true),
        );

        if (course.hasCurriculumTemplate) {
          for (final grade in course.gradeLevels) {
            final units = MebCurriculumData.getTemplateUnits(
              gradeLevel: grade,
              courseKey: course.key,
            );
            if (units.isNotEmpty) {
              batch.set(
                _templatesRef(academicYear).doc('${grade}_${course.key}'),
                {
                  'gradeLevel': grade,
                  'courseKey': course.key,
                  'academicYear': academicYear,
                  'units': units.map((u) => u.toMap()).toList(),
                  'updatedAt': DateTime.now().toIso8601String(),
                },
                SetOptions(merge: true),
              );
            }
          }
        }
      }

      batch.set(
        _yearDoc(academicYear),
        {
          'academicYear': academicYear,
          'seededVersion': MebCurriculumData.catalogVersion,
          'source': 'MEB TTKB 2025-2026 Haftalık Ders Çizelgesi',
          'updatedAt': DateTime.now().toIso8601String(),
        },
        SetOptions(merge: true),
      );

      await batch.commit().timeout(_requestTimeout);
    } catch (e) {
      debugPrint('CourseCatalog seed skipped/fallback: $e');
    }
  }

  @override
  Future<List<CourseCatalogEntry>> getAllCourses({
    String academicYear = MebCurriculumData.currentAcademicYear,
  }) async {
    await ensureSeeded(academicYear: academicYear);
    try {
      final snapshot =
          await _coursesRef(academicYear).get().timeout(_requestTimeout);
      if (snapshot.docs.isEmpty) {
        return MebCurriculumData.defaultCatalog;
      }
      return snapshot.docs
          .map((doc) => CourseCatalogEntry.fromMap(doc.data(), doc.id))
          .toList();
    } catch (_) {
      return MebCurriculumData.defaultCatalog;
    }
  }

  @override
  Future<List<CourseCatalogEntry>> getCoursesForGrade(
    int gradeLevel, {
    String academicYear = MebCurriculumData.currentAcademicYear,
  }) async {
    await ensureSeeded(academicYear: academicYear);
    try {
      final snapshot = await _coursesRef(academicYear)
          .where('gradeLevels', arrayContains: gradeLevel)
          .get()
          .timeout(_requestTimeout);
      if (snapshot.docs.isEmpty) {
        return MebCurriculumData.coursesForGrade(gradeLevel);
      }
      final list = snapshot.docs
          .map((doc) => CourseCatalogEntry.fromMap(doc.data(), doc.id))
          .toList();
      final orderMap = {
        for (var i = 0; i < MebCurriculumData.defaultCatalog.length; i++)
          MebCurriculumData.defaultCatalog[i].key: i,
      };
      list.sort(
        (a, b) => (orderMap[a.key] ?? 999).compareTo(orderMap[b.key] ?? 999),
      );
      return list;
    } catch (_) {
      return MebCurriculumData.coursesForGrade(gradeLevel);
    }
  }

  @override
  Future<List<CurriculumTemplateUnit>> getTemplateUnits({
    required int gradeLevel,
    required String courseKey,
    String academicYear = MebCurriculumData.currentAcademicYear,
  }) async {
    await ensureSeeded(academicYear: academicYear);
    try {
      final doc = await _templatesRef(academicYear)
          .doc('${gradeLevel}_$courseKey')
          .get()
          .timeout(_requestTimeout);
      final rawUnits = doc.data()?['units'] as List?;
      if (rawUnits != null && rawUnits.isNotEmpty) {
        return rawUnits
            .whereType<Map>()
            .map(
              (m) => CurriculumTemplateUnit.fromMap(
                Map<String, dynamic>.from(m),
              ),
            )
            .toList();
      }
    } catch (_) {
      // Çevrimdışı veya erişim hatasında yerel MEB şablonuna düş
    }
    return MebCurriculumData.getTemplateUnits(
      gradeLevel: gradeLevel,
      courseKey: courseKey,
    );
  }
}
