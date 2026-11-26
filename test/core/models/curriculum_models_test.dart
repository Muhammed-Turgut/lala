import 'package:flutter_test/flutter_test.dart';
import 'package:lala/core/constants/meb_curriculum_data.dart';
import 'package:lala/core/models/class_join_request_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/course_assignment_model.dart';
import 'package:lala/core/models/course_catalog_entry.dart';
import 'package:lala/core/models/curriculum_progress_model.dart';
import 'package:lala/core/models/curriculum_unit_model.dart';

void main() {
  group('CourseCatalogEntry & MebCurriculumData', () {
    test('serializes to and from map symmetrically', () {
      const entry = CourseCatalogEntry(
        key: 'matematik',
        displayName: 'Matematik',
        gradeLevels: [1, 2, 3, 4, 5, 6, 7, 8],
        weeklyHoursByGrade: {1: 5, 4: 5, 8: 5},
        category: CourseCategory.temel,
        colorKey: 'math',
        hasCurriculumTemplate: true,
      );

      final restored = CourseCatalogEntry.fromMap(entry.toMap(), 'matematik');
      expect(restored.key, 'matematik');
      expect(restored.displayName, 'Matematik');
      expect(restored.weeklyHoursForGrade(4), 5);
      expect(restored.hasCurriculumTemplate, isTrue);
    });

    test('normalizes free-text branch names accurately', () {
      expect(
        CourseCatalogEntry.normalizeKey('Sınıf Öğretmeni (4-A)'),
        'sinif_ogretmenligi',
      );
      expect(
        CourseCatalogEntry.normalizeKey('📐 Matematik Öğretmeni'),
        'matematik',
      );
      expect(CourseCatalogEntry.normalizeKey('Türkçe'), 'turkce');
      expect(
        CourseCatalogEntry.normalizeKey('T.C. İnkılap Tarihi'),
        'inkilap_tarihi',
      );
    });

    test('MEB TTKB mandatory weekly hours match official totals', () {
      int sumHours(int grade) => MebCurriculumData.coursesForGrade(grade)
          .fold(0, (sum, c) => sum + (c.weeklyHoursForGrade(grade) ?? 0));

      expect(sumHours(1), 26);
      expect(sumHours(2), 28);
      expect(sumHours(3), 28);
      expect(sumHours(4), 30);
      expect(sumHours(5), 30);
      expect(sumHours(6), 30);
      expect(sumHours(7), 30);
      expect(sumHours(8), 29);
    });
  });

  group('ClassModel classTeacherUid', () {
    test('falls back to first teacherUids when classTeacherUid is null', () {
      const legacyClass = ClassModel(
        id: '4-A',
        name: '4-A Sınıfı',
        grade: 'İlkokul',
        teacherUids: ['teacher-legacy'],
      );
      expect(legacyClass.effectiveClassTeacherUid, 'teacher-legacy');
      expect(legacyClass.isClassTeacher('teacher-legacy'), isTrue);
      expect(legacyClass.isClassTeacher('other-teacher'), isFalse);
    });
  });

  group('CourseAssignmentModel & ClassJoinRequestModel', () {
    test('CourseAssignmentModel round-trip and clearTeacher', () {
      final now = DateTime.utc(2026, 11, 26);
      final assignment = CourseAssignmentModel(
        id: 'ingilizce',
        classId: '6-A',
        courseKey: 'ingilizce',
        displayName: 'İngilizce',
        colorKey: 'english',
        weeklyHours: 3,
        teacherUid: 't-eng',
        teacherName: 'John Smith',
        assignedByUid: 't-owner',
        createdAt: now,
        updatedAt: now,
      );

      final fromMap =
          CourseAssignmentModel.fromMap(assignment.toMap(), 'ingilizce');
      expect(fromMap.hasTeacher, isTrue);
      expect(fromMap.teacherName, 'John Smith');

      final cleared = fromMap.copyWith(clearTeacher: true);
      expect(cleared.hasTeacher, isFalse);
      expect(cleared.teacherName, isNull);
    });

    test('ClassJoinRequestModel round-trip', () {
      final req = ClassJoinRequestModel(
        id: 't2_fen_bilimleri',
        classId: '7-B',
        className: '7-B Sınıfı',
        teacherUid: 't2',
        teacherName: 'Mehmet Kaya',
        courseKey: 'fen_bilimleri',
        courseDisplayName: 'Fen Bilimleri',
        status: JoinRequestStatus.pending,
        createdAt: DateTime.utc(2026, 11, 26),
      );

      final parsed = ClassJoinRequestModel.fromMap(req.toMap(), req.id);
      expect(parsed.isPending, isTrue);
      expect(parsed.courseKey, 'fen_bilimleri');
    });
  });

  group('CurriculumUnitModel & CurriculumProgressModel', () {
    test('derives completed, active, and locked statuses accurately', () {
      final now = DateTime.utc(2026, 11, 26);
      final unit = CurriculumUnitModel(
        id: 'u1',
        classId: '4-A',
        courseKey: 'turkce',
        order: 0,
        title: 'Sözcükte Anlam',
        stars: 3,
        updatedByUid: 't1',
        updatedByName: 'Canan Arslan',
        updatedAt: now,
      );
      expect(CurriculumUnitModel.fromMap(unit.toMap(), 'u1').title, unit.title);

      final progress = CurriculumProgressModel(
        classId: '4-A',
        courseKey: 'turkce',
        currentUnitId: 'u2',
        completedUnitIds: const ['u1'],
        updatedByUid: 't1',
        updatedByName: 'Canan Arslan',
        updatedAt: now,
      );

      expect(progress.statusForUnit('u1'), CurriculumNodeStatus.completed);
      expect(progress.statusForUnit('u2'), CurriculumNodeStatus.active);
      expect(progress.statusForUnit('u3'), CurriculumNodeStatus.locked);
    });
  });
}
