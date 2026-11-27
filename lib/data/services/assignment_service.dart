import 'package:lala/core/models/class_join_request_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/course_assignment_model.dart';
import 'package:lala/core/models/course_catalog_entry.dart';
import 'package:lala/data/repositories/assignment_repository.dart';
import 'package:lala/data/repositories/course_catalog_repository.dart';

class AssignmentService {
  const AssignmentService({
    required AssignmentRepository assignmentRepository,
    required CourseCatalogRepository catalogRepository,
  })  : _assignmentRepo = assignmentRepository,
        _catalogRepo = catalogRepository;

  final AssignmentRepository _assignmentRepo;
  final CourseCatalogRepository _catalogRepo;

  /// Yetki kuralı:
  /// - Sınıf öğretmeni kendi sınıfındaki HER dersi düzenleyebilir ve devredebilir.
  /// - Branş öğretmeni yalnızca kendisine atanmış dersi düzenleyebilir.
  /// - Veli ve diğer öğretmenler salt okunur görür.
  bool canEditCourse({
    required ClassModel? classModel,
    required CourseAssignmentModel? assignment,
    required String? uid,
  }) {
    if (uid == null || uid.isEmpty) return false;
    if (classModel != null && classModel.isClassTeacher(uid)) {
      return true;
    }
    if (assignment != null && assignment.teacherUid == uid) {
      return true;
    }
    return false;
  }

  bool canManageAssignments({
    required ClassModel? classModel,
    required String? uid,
  }) {
    if (uid == null || uid.isEmpty || classModel == null) return false;
    return classModel.isClassTeacher(uid);
  }

  Stream<List<CourseAssignmentModel>> streamAssignments(String classId) {
    return _assignmentRepo.streamAssignments(classId);
  }

  Future<List<CourseAssignmentModel>> getAssignments(String classId) {
    return _assignmentRepo.getAssignments(classId);
  }

  Stream<List<ClassJoinRequestModel>> streamJoinRequests(String classId) {
    return _assignmentRepo.streamJoinRequests(classId);
  }

  Future<List<CourseCatalogEntry>> getCatalogForGrade(int gradeLevel) {
    return _catalogRepo.getCoursesForGrade(gradeLevel);
  }

  /// Sınıf ilk oluşturulduğunda veya mevcut eski sınıflar ilk açıldığında
  /// MEB haftalık ders çizelgesi kataloğuna göre ders atamalarını üretir:
  /// - 1-4. Sınıf: Sınıf öğretmeni tüm temel derslere otomatik atanır (istisna atamaya açık).
  /// - 5-8. Sınıf: Sınıf öğretmeni sadece kendi branşına atanır, diğer dersler "Öğretmen bekleniyor" başlar.
  Future<List<CourseAssignmentModel>> ensureClassAssignments({
    required ClassModel classModel,
    String? classTeacherUid,
    String? classTeacherName,
    String? classTeacherBranchKey,
    bool persistIfMissing = true,
  }) async {
    final existing = await _assignmentRepo.getAssignments(classModel.id);
    if (existing.isNotEmpty) {
      return existing;
    }

    final effectiveOwnerUid =
        classTeacherUid ?? classModel.effectiveClassTeacherUid;
    final catalog = await _catalogRepo.getCoursesForGrade(classModel.gradeLevel);
    final now = DateTime.now();

    final normalizedTeacherBranch =
        CourseCatalogEntry.normalizeKey(classTeacherBranchKey);
    final generated = <CourseAssignmentModel>[];
    final seenKeys = <String>{};

    for (var i = 0; i < catalog.length; i++) {
      final entry = catalog[i];
      seenKeys.add(entry.key);

      final bool autoAssignToOwner;
      if (classModel.isPrimarySchool) {
        // 1-4: Sınıf öğretmeni temel derslere otomatik atanır
        autoAssignToOwner = effectiveOwnerUid != null &&
            effectiveOwnerUid.isNotEmpty &&
            (normalizedTeacherBranch.isEmpty ||
                normalizedTeacherBranch == 'sinif_ogretmenligi' ||
                normalizedTeacherBranch == entry.key);
      } else {
        // 5-8: Sınıf öğretmeni yalnızca kendi branşına atanır
        autoAssignToOwner = effectiveOwnerUid != null &&
            effectiveOwnerUid.isNotEmpty &&
            normalizedTeacherBranch == entry.key;
      }

      generated.add(
        CourseAssignmentModel(
          id: entry.key,
          classId: classModel.id,
          courseKey: entry.key,
          displayName: entry.displayName,
          category: entry.category.key,
          colorKey: entry.colorKey,
          weeklyHours: entry.weeklyHoursForGrade(classModel.gradeLevel),
          isCustom: false,
          teacherUid: autoAssignToOwner ? effectiveOwnerUid : null,
          teacherName: autoAssignToOwner ? classTeacherName : null,
          assignedByUid: effectiveOwnerUid,
          createdAt: now.add(Duration(milliseconds: i)),
          updatedAt: now,
        ),
      );
    }

    // Mevcut sınıftaki eski özel ders isimlerini koru (taşıma / geriye uyum)
    for (final rawCourse in classModel.courses) {
      final key = CourseCatalogEntry.normalizeKey(rawCourse);
      if (key.isEmpty || seenKeys.contains(key)) continue;
      seenKeys.add(key);
      generated.add(
        CourseAssignmentModel(
          id: key,
          classId: classModel.id,
          courseKey: key,
          displayName: rawCourse.trim(),
          category: CourseCategory.secmeli.key,
          colorKey: key,
          isCustom: true,
          teacherUid: classModel.isPrimarySchool ? effectiveOwnerUid : null,
          teacherName: classModel.isPrimarySchool ? classTeacherName : null,
          assignedByUid: effectiveOwnerUid,
          createdAt: now.add(const Duration(seconds: 1)),
          updatedAt: now,
        ),
      );
    }

    if (persistIfMissing) {
      try {
        await _assignmentRepo.batchSaveAssignments(classModel.id, generated);
      } catch (_) {
        // Eşzamanlı kurulum veya salt-okunur görüntüleyici durumunda bellekteki listeyle devam et
      }
    }
    return generated;
  }

  Future<void> assignTeacherToCourse({
    required CourseAssignmentModel assignment,
    required String? teacherUid,
    required String? teacherName,
    required String assignedByUid,
  }) {
    final clear = teacherUid == null || teacherUid.isEmpty;
    final updated = assignment.copyWith(
      teacherUid: teacherUid,
      teacherName: teacherName,
      clearTeacher: clear,
      assignedByUid: assignedByUid,
      updatedAt: DateTime.now(),
    );
    return _assignmentRepo.saveAssignment(updated);
  }

  Future<CourseAssignmentModel> addCustomCourse({
    required String classId,
    required String customCourseName,
    required String createdByUid,
    String? assignedTeacherUid,
    String? assignedTeacherName,
  }) async {
    final trimmed = customCourseName.trim();
    final slug = CourseCatalogEntry.normalizeKey(trimmed);
    final courseKey = slug.startsWith('custom_') ? slug : 'custom_$slug';
    final now = DateTime.now();

    final model = CourseAssignmentModel(
      id: courseKey,
      classId: classId,
      courseKey: courseKey,
      displayName: trimmed,
      category: CourseCategory.secmeli.key,
      colorKey: slug,
      isCustom: true,
      teacherUid: assignedTeacherUid,
      teacherName: assignedTeacherName,
      assignedByUid: createdByUid,
      createdAt: now,
      updatedAt: now,
    );

    await _assignmentRepo.saveAssignment(model);
    return model;
  }

  Future<void> submitJoinRequest({
    required String classId,
    required String className,
    required String teacherUid,
    required String teacherName,
    required String courseKey,
    required String courseDisplayName,
  }) {
    final req = ClassJoinRequestModel(
      id: '${teacherUid}_$courseKey',
      classId: classId,
      className: className,
      teacherUid: teacherUid,
      teacherName: teacherName,
      courseKey: courseKey,
      courseDisplayName: courseDisplayName,
      status: JoinRequestStatus.pending,
      createdAt: DateTime.now(),
    );
    return _assignmentRepo.createJoinRequest(req);
  }

  Future<void> resolveJoinRequest({
    required ClassJoinRequestModel request,
    required JoinRequestStatus decision,
    required String resolvedByUid,
  }) {
    return _assignmentRepo.resolveJoinRequest(
      request: request,
      decision: decision,
      resolvedByUid: resolvedByUid,
    );
  }
}
