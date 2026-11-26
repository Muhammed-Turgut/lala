import 'package:lala/core/models/curriculum_progress_model.dart';
import 'package:lala/core/models/curriculum_unit_model.dart';
import 'package:lala/data/repositories/course_catalog_repository.dart';
import 'package:lala/data/repositories/curriculum_repository.dart';

class CurriculumService {
  const CurriculumService({
    required CurriculumRepository curriculumRepository,
    required CourseCatalogRepository catalogRepository,
  })  : _curriculumRepo = curriculumRepository,
        _catalogRepo = catalogRepository;

  final CurriculumRepository _curriculumRepo;
  final CourseCatalogRepository _catalogRepo;

  Stream<List<CurriculumUnitModel>> streamUnits({
    required String classId,
    required String courseKey,
  }) {
    return _curriculumRepo.streamUnits(classId: classId, courseKey: courseKey);
  }

  Stream<CurriculumProgressModel?> streamProgress({
    required String classId,
    required String courseKey,
  }) {
    return _curriculumRepo.streamProgress(
      classId: classId,
      courseKey: courseKey,
    );
  }

  Future<bool> seedFromTemplate({
    required String classId,
    required int gradeLevel,
    required String courseKey,
    required String updatedByUid,
    required String updatedByName,
  }) async {
    final templateUnits = await _catalogRepo.getTemplateUnits(
      gradeLevel: gradeLevel,
      courseKey: courseKey,
    );
    if (templateUnits.isEmpty) return false;

    final now = DateTime.now();
    final models = <CurriculumUnitModel>[];
    for (var i = 0; i < templateUnits.length; i++) {
      final t = templateUnits[i];
      models.add(
        CurriculumUnitModel(
          id: 'unit_${i + 1}',
          classId: classId,
          courseKey: courseKey,
          order: i,
          title: t.title,
          description: t.description,
          isChestUnit: t.isChestUnit,
          stars: 3,
          updatedByUid: updatedByUid,
          updatedByName: updatedByName,
          updatedAt: now,
        ),
      );
    }

    final initialProgress = CurriculumProgressModel(
      classId: classId,
      courseKey: courseKey,
      currentUnitId: models.first.id,
      completedUnitIds: const [],
      updatedByUid: updatedByUid,
      updatedByName: updatedByName,
      updatedAt: now,
    );

    await _curriculumRepo.replaceUnitsFromTemplate(
      classId: classId,
      courseKey: courseKey,
      units: models,
      initialProgress: initialProgress,
    );
    return true;
  }

  Future<CurriculumUnitModel> saveUnit({
    required CurriculumUnitModel unit,
    required List<CurriculumUnitModel> existingUnits,
    required CurriculumProgressModel? currentProgress,
  }) async {
    final saved = await _curriculumRepo.saveUnit(unit);

    // İlk ünite eklendiyse veya tüm üniteler tamamlanmışken sona yeni ünite eklendiyse onu aktif yap
    if (existingUnits.isEmpty ||
        (currentProgress != null && currentProgress.currentUnitId == null)) {
      final nextProgress = CurriculumProgressModel(
        classId: saved.classId,
        courseKey: saved.courseKey,
        currentUnitId: saved.id,
        completedUnitIds: currentProgress?.completedUnitIds ?? const [],
        updatedByUid: saved.updatedByUid,
        updatedByName: saved.updatedByName,
        updatedAt: DateTime.now(),
      );
      await _curriculumRepo.saveProgress(nextProgress);
    }
    return saved;
  }

  Future<void> markUnitCompleted({
    required String classId,
    required String courseKey,
    required String unitId,
    required List<CurriculumUnitModel> units,
    required CurriculumProgressModel? currentProgress,
    required String updatedByUid,
    required String updatedByName,
    int stars = 3,
  }) async {
    final sorted = List<CurriculumUnitModel>.from(units)
      ..sort((a, b) => a.order.compareTo(b.order));

    final targetIndex = sorted.indexWhere((u) => u.id == unitId);
    if (targetIndex != -1) {
      final updatedUnit = sorted[targetIndex].copyWith(
        stars: stars.clamp(1, 3),
        updatedByUid: updatedByUid,
        updatedByName: updatedByName,
        updatedAt: DateTime.now(),
      );
      await _curriculumRepo.saveUnit(updatedUnit);
    }

    final completedSet = <String>{
      ...(currentProgress?.completedUnitIds ?? const []),
      unitId,
    };

    String? nextActiveId;
    for (final u in sorted) {
      if (!completedSet.contains(u.id)) {
        nextActiveId = u.id;
        break;
      }
    }

    final progress = CurriculumProgressModel(
      classId: classId,
      courseKey: courseKey,
      currentUnitId: nextActiveId,
      completedUnitIds: completedSet.toList(),
      updatedByUid: updatedByUid,
      updatedByName: updatedByName,
      updatedAt: DateTime.now(),
    );
    await _curriculumRepo.saveProgress(progress);
  }

  /// Tamamlanmış bir üniteyi geri açar; kendisini aktif yapar ve kendisinden sonraki üniteleri kilitler.
  Future<void> reopenUnit({
    required String classId,
    required String courseKey,
    required String unitId,
    required List<CurriculumUnitModel> units,
    required CurriculumProgressModel? currentProgress,
    required String updatedByUid,
    required String updatedByName,
  }) async {
    final sorted = List<CurriculumUnitModel>.from(units)
      ..sort((a, b) => a.order.compareTo(b.order));
    final idx = sorted.indexWhere((u) => u.id == unitId);

    final idsToRemove = <String>{unitId};
    if (idx != -1) {
      for (var i = idx; i < sorted.length; i++) {
        idsToRemove.add(sorted[i].id);
      }
    }

    final remainingCompleted = (currentProgress?.completedUnitIds ?? const [])
        .where((id) => !idsToRemove.contains(id))
        .toList();

    final progress = CurriculumProgressModel(
      classId: classId,
      courseKey: courseKey,
      currentUnitId: unitId,
      completedUnitIds: remainingCompleted,
      updatedByUid: updatedByUid,
      updatedByName: updatedByName,
      updatedAt: DateTime.now(),
    );
    await _curriculumRepo.saveProgress(progress);
  }

  Future<void> deleteUnit({
    required String classId,
    required String courseKey,
    required String unitId,
    required List<CurriculumUnitModel> units,
    required CurriculumProgressModel? currentProgress,
    required String updatedByUid,
    required String updatedByName,
  }) async {
    await _curriculumRepo.deleteUnit(
      classId: classId,
      courseKey: courseKey,
      unitId: unitId,
    );

    final remainingUnits = units.where((u) => u.id != unitId).toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    if (remainingUnits.isNotEmpty) {
      await _curriculumRepo.reorderUnits(
        classId: classId,
        courseKey: courseKey,
        orderedUnits: remainingUnits,
      );
    }

    final cleanedCompleted = (currentProgress?.completedUnitIds ?? const [])
        .where((id) => id != unitId)
        .toList();

    String? nextActiveId = currentProgress?.currentUnitId;
    if (nextActiveId == unitId || nextActiveId == null) {
      nextActiveId = null;
      for (final u in remainingUnits) {
        if (!cleanedCompleted.contains(u.id)) {
          nextActiveId = u.id;
          break;
        }
      }
    }

    final nextProgress = CurriculumProgressModel(
      classId: classId,
      courseKey: courseKey,
      currentUnitId: nextActiveId,
      completedUnitIds: cleanedCompleted,
      updatedByUid: updatedByUid,
      updatedByName: updatedByName,
      updatedAt: DateTime.now(),
    );
    await _curriculumRepo.saveProgress(nextProgress);
  }

  Future<void> reorderUnits({
    required String classId,
    required String courseKey,
    required List<CurriculumUnitModel> orderedUnits,
    required CurriculumProgressModel? currentProgress,
    required String updatedByUid,
    required String updatedByName,
  }) async {
    final normalized = <CurriculumUnitModel>[];
    final now = DateTime.now();
    for (var i = 0; i < orderedUnits.length; i++) {
      normalized.add(
        orderedUnits[i].copyWith(
          order: i,
          updatedByUid: updatedByUid,
          updatedByName: updatedByName,
          updatedAt: now,
        ),
      );
    }
    await _curriculumRepo.reorderUnits(
      classId: classId,
      courseKey: courseKey,
      orderedUnits: normalized,
    );

    final completedSet = {...(currentProgress?.completedUnitIds ?? const [])};
    String? firstUncompleted;
    for (final u in normalized) {
      if (!completedSet.contains(u.id)) {
        firstUncompleted = u.id;
        break;
      }
    }

    if (currentProgress != null &&
        currentProgress.currentUnitId != firstUncompleted) {
      await _curriculumRepo.saveProgress(
        currentProgress.copyWith(
          currentUnitId: firstUncompleted,
          clearCurrentUnit: firstUncompleted == null,
          updatedByUid: updatedByUid,
          updatedByName: updatedByName,
          updatedAt: now,
        ),
      );
    }
  }
}
