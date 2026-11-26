import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:lala/core/constants/meb_curriculum_data.dart';
import 'package:lala/core/models/class_join_request_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/course_assignment_model.dart';
import 'package:lala/core/models/course_catalog_entry.dart';
import 'package:lala/core/models/curriculum_progress_model.dart';
import 'package:lala/core/models/curriculum_unit_model.dart';
import 'package:lala/data/repositories/assignment_repository.dart';
import 'package:lala/data/repositories/course_catalog_repository.dart';
import 'package:lala/data/repositories/curriculum_repository.dart';
import 'package:lala/data/services/assignment_service.dart';
import 'package:lala/data/services/curriculum_service.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';

class FakeCatalogRepository implements CourseCatalogRepository {
  @override
  Future<void> ensureSeeded({String academicYear = '2025-2026'}) async {}

  @override
  Future<List<CourseCatalogEntry>> getAllCourses({
    String academicYear = '2025-2026',
  }) async =>
      MebCurriculumData.defaultCatalog;

  @override
  Future<List<CourseCatalogEntry>> getCoursesForGrade(
    int gradeLevel, {
    String academicYear = '2025-2026',
  }) async =>
      MebCurriculumData.coursesForGrade(gradeLevel);

  @override
  Future<List<CurriculumTemplateUnit>> getTemplateUnits({
    required int gradeLevel,
    required String courseKey,
    String academicYear = '2025-2026',
  }) async =>
      MebCurriculumData.getTemplateUnits(
        gradeLevel: gradeLevel,
        courseKey: courseKey,
      );
}

class FakeAssignmentRepository implements AssignmentRepository {
  final Map<String, Map<String, CourseAssignmentModel>> _store = {};
  final Map<String, Map<String, ClassJoinRequestModel>> _requests = {};
  final Map<String, StreamController<List<CourseAssignmentModel>>> _assignCtrls =
      {};
  final Map<String, StreamController<List<ClassJoinRequestModel>>> _reqCtrls =
      {};

  StreamController<List<CourseAssignmentModel>> _ctrlFor(String classId) {
    return _assignCtrls.putIfAbsent(
      classId,
      () => StreamController<List<CourseAssignmentModel>>.broadcast(),
    );
  }

  StreamController<List<ClassJoinRequestModel>> _reqCtrlFor(String classId) {
    return _reqCtrls.putIfAbsent(
      classId,
      () => StreamController<List<ClassJoinRequestModel>>.broadcast(),
    );
  }

  void _emitAssignments(String classId) {
    final list = (_store[classId]?.values ?? const []).toList();
    _ctrlFor(classId).add(list);
  }

  void _emitRequests(String classId) {
    final list = (_requests[classId]?.values ?? const []).toList();
    _reqCtrlFor(classId).add(list);
  }

  @override
  Stream<List<CourseAssignmentModel>> streamAssignments(String classId) async* {
    yield (_store[classId]?.values ?? const []).toList();
    yield* _ctrlFor(classId).stream;
  }

  @override
  Future<List<CourseAssignmentModel>> getAssignments(String classId) async {
    return (_store[classId]?.values ?? const []).toList();
  }

  @override
  Future<void> saveAssignment(CourseAssignmentModel assignment) async {
    _store.putIfAbsent(assignment.classId, () => {})[assignment.courseKey] =
        assignment;
    _emitAssignments(assignment.classId);
  }

  @override
  Future<void> batchSaveAssignments(
    String classId,
    List<CourseAssignmentModel> assignments,
  ) async {
    final map = _store.putIfAbsent(classId, () => {});
    for (final a in assignments) {
      map[a.courseKey] = a;
    }
    _emitAssignments(classId);
  }

  @override
  Future<void> deleteAssignment({
    required String classId,
    required String courseKey,
  }) async {
    _store[classId]?.remove(courseKey);
    _emitAssignments(classId);
  }

  @override
  Stream<List<ClassJoinRequestModel>> streamJoinRequests(
    String classId,
  ) async* {
    yield (_requests[classId]?.values ?? const []).toList();
    yield* _reqCtrlFor(classId).stream;
  }

  @override
  Future<void> createJoinRequest(ClassJoinRequestModel request) async {
    _requests.putIfAbsent(request.classId, () => {})[request.id] = request;
    _emitRequests(request.classId);
  }

  @override
  Future<void> resolveJoinRequest({
    required ClassJoinRequestModel request,
    required JoinRequestStatus decision,
    required String resolvedByUid,
  }) async {
    final updatedReq = request.copyWith(
      status: decision,
      resolvedByUid: resolvedByUid,
      resolvedAt: DateTime.now(),
    );
    _requests.putIfAbsent(request.classId, () => {})[request.id] = updatedReq;
    _emitRequests(request.classId);

    if (decision == JoinRequestStatus.approved) {
      final existing = _store[request.classId]?[request.courseKey];
      if (existing != null) {
        _store[request.classId]![request.courseKey] = existing.copyWith(
          teacherUid: request.teacherUid,
          teacherName: request.teacherName,
          assignedByUid: resolvedByUid,
        );
        _emitAssignments(request.classId);
      }
    }
  }
}

class FakeCurriculumRepository implements CurriculumRepository {
  final Map<String, List<CurriculumUnitModel>> _units = {};
  final Map<String, CurriculumProgressModel?> _progress = {};
  final Map<String, StreamController<List<CurriculumUnitModel>>> _unitCtrls =
      {};
  final Map<String, StreamController<CurriculumProgressModel?>> _progCtrls = {};

  String _key(String classId, String courseKey) => '${classId}_$courseKey';

  StreamController<List<CurriculumUnitModel>> _uCtrl(String k) =>
      _unitCtrls.putIfAbsent(
        k,
        () => StreamController<List<CurriculumUnitModel>>.broadcast(),
      );

  StreamController<CurriculumProgressModel?> _pCtrl(String k) =>
      _progCtrls.putIfAbsent(
        k,
        () => StreamController<CurriculumProgressModel?>.broadcast(),
      );

  void _emitUnits(String k) {
    final list = List<CurriculumUnitModel>.from(_units[k] ?? const [])
      ..sort((a, b) => a.order.compareTo(b.order));
    _uCtrl(k).add(list);
  }

  @override
  Stream<List<CurriculumUnitModel>> streamUnits({
    required String classId,
    required String courseKey,
  }) async* {
    final k = _key(classId, courseKey);
    final initial = List<CurriculumUnitModel>.from(_units[k] ?? const [])
      ..sort((a, b) => a.order.compareTo(b.order));
    yield initial;
    yield* _uCtrl(k).stream;
  }

  @override
  Future<List<CurriculumUnitModel>> getUnits({
    required String classId,
    required String courseKey,
  }) async {
    final k = _key(classId, courseKey);
    return List<CurriculumUnitModel>.from(_units[k] ?? const [])
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  @override
  Stream<CurriculumProgressModel?> streamProgress({
    required String classId,
    required String courseKey,
  }) async* {
    final k = _key(classId, courseKey);
    yield _progress[k];
    yield* _pCtrl(k).stream;
  }

  @override
  Future<CurriculumProgressModel?> getProgress({
    required String classId,
    required String courseKey,
  }) async {
    return _progress[_key(classId, courseKey)];
  }

  @override
  Future<CurriculumUnitModel> saveUnit(CurriculumUnitModel unit) async {
    final k = _key(unit.classId, unit.courseKey);
    final list = _units.putIfAbsent(k, () => []);
    final saved = unit.id.isNotEmpty
        ? unit
        : unit.copyWith(id: 'u_${list.length + 1}');
    final idx = list.indexWhere((e) => e.id == saved.id);
    if (idx >= 0) {
      list[idx] = saved;
    } else {
      list.add(saved);
    }
    _emitUnits(k);
    return saved;
  }

  @override
  Future<void> deleteUnit({
    required String classId,
    required String courseKey,
    required String unitId,
  }) async {
    final k = _key(classId, courseKey);
    _units[k]?.removeWhere((u) => u.id == unitId);
    _emitUnits(k);
  }

  @override
  Future<void> reorderUnits({
    required String classId,
    required String courseKey,
    required List<CurriculumUnitModel> orderedUnits,
  }) async {
    final k = _key(classId, courseKey);
    _units[k] = [
      for (var i = 0; i < orderedUnits.length; i++)
        orderedUnits[i].copyWith(order: i),
    ];
    _emitUnits(k);
  }

  @override
  Future<void> saveProgress(CurriculumProgressModel progress) async {
    final k = _key(progress.classId, progress.courseKey);
    _progress[k] = progress;
    _pCtrl(k).add(progress);
  }

  @override
  Future<void> replaceUnitsFromTemplate({
    required String classId,
    required String courseKey,
    required List<CurriculumUnitModel> units,
    required CurriculumProgressModel initialProgress,
  }) async {
    final k = _key(classId, courseKey);
    _units[k] = List.from(units);
    _progress[k] = initialProgress.copyWith(
      currentUnitId: units.isNotEmpty ? units.first.id : null,
      completedUnitIds: const [],
    );
    _emitUnits(k);
    _pCtrl(k).add(_progress[k]);
  }
}

void main() {
  late FakeCatalogRepository catalogRepo;
  late FakeAssignmentRepository assignmentRepo;
  late FakeCurriculumRepository curriculumRepo;
  late AssignmentService assignmentService;
  late CurriculumService curriculumService;
  late CurriculumViewModel viewModel;

  setUp(() {
    catalogRepo = FakeCatalogRepository();
    assignmentRepo = FakeAssignmentRepository();
    curriculumRepo = FakeCurriculumRepository();
    assignmentService = AssignmentService(
      assignmentRepository: assignmentRepo,
      catalogRepository: catalogRepo,
    );
    curriculumService = CurriculumService(
      curriculumRepository: curriculumRepo,
      catalogRepository: catalogRepo,
    );
    viewModel = CurriculumViewModel(
      assignmentService: assignmentService,
      curriculumService: curriculumService,
    );
  });

  tearDown(() {
    viewModel.dispose();
  });

  test(
    '1-4. sınıfta sınıf öğretmeni tüm derslere otomatik atanır, İngilizce istisnası devredilebilir',
    () async {
      const grade4Class = ClassModel(
        id: '4-A',
        name: '4-A Sınıfı',
        grade: 'İlkokul',
        gradeLevel: 4,
        classTeacherUid: 't-class',
        teacherUids: ['t-class'],
      );

      await viewModel.bindToClass(
        grade4Class,
        currentTeacherUid: 't-class',
        currentTeacherName: 'Canan Arslan',
        currentTeacherBranchKey: 'sinif_ogretmenligi',
      );
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.assignments, isNotEmpty);
      expect(
        viewModel.state.assignments.every((a) => a.teacherUid == 't-class'),
        isTrue,
      );

      // İngilizce istisnası başka öğretmene devredilir; sınıf öğretmeni yine de düzenleyebilir!
      final engSlot = viewModel.state.assignments
          .firstWhere((a) => a.courseKey == 'ingilizce');
      final transferred = await viewModel.assignTeacher(
        assignment: engSlot,
        teacherUid: 't-eng',
        teacherName: 'John Smith',
        actorUid: 't-class',
      );
      expect(transferred, isTrue);
      await Future<void>.delayed(Duration.zero);

      viewModel.selectCourse('ingilizce');
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.canEditSelectedCourse('t-eng'), isTrue);
      expect(viewModel.canEditSelectedCourse('t-class'), isTrue);
      expect(viewModel.canEditSelectedCourse('t-random'), isFalse);
    },
  );

  test(
    '5-8. sınıfta sınıf öğretmeni yalnız kendi branşına atanır, branş öğretmeni başvuruyla katılır',
    () async {
      const grade6Class = ClassModel(
        id: '6-B',
        name: '6-B Sınıfı',
        grade: 'Ortaokul',
        gradeLevel: 6,
        classTeacherUid: 't-math-owner',
        teacherUids: ['t-math-owner'],
      );

      await viewModel.bindToClass(
        grade6Class,
        currentTeacherUid: 't-math-owner',
        currentTeacherName: 'Ahmet Yılmaz',
        currentTeacherBranchKey: 'matematik',
      );
      await Future<void>.delayed(Duration.zero);

      final mathSlot = viewModel.state.assignments
          .firstWhere((a) => a.courseKey == 'matematik');
      final turkSlot =
          viewModel.state.assignments.firstWhere((a) => a.courseKey == 'turkce');

      expect(mathSlot.teacherUid, 't-math-owner');
      expect(turkSlot.teacherUid, isNull); // Boş slot ("Öğretmen bekleniyor")

      // Türkçe öğretmeni davet koduyla başvurur
      final reqSent = await viewModel.submitBranchJoinRequest(
        targetClass: grade6Class,
        teacherUid: 't-turk',
        teacherName: 'Fatma Demir',
        courseKey: 'turkce',
        courseDisplayName: 'Türkçe',
      );
      expect(reqSent, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.state.pendingJoinRequests.length, 1);

      // Sınıf öğretmeni onaylar
      final req = viewModel.state.pendingJoinRequests.first;
      await viewModel.resolveJoinRequest(
        request: req,
        decision: JoinRequestStatus.approved,
        actorUid: 't-math-owner',
      );
      await Future<void>.delayed(Duration.zero);

      final updatedTurk =
          viewModel.state.assignments.firstWhere((a) => a.courseKey == 'turkce');
      expect(updatedTurk.teacherUid, 't-turk');

      // Yetki matrisi: Türkçe öğretmeni Türkçe'yi düzenler ama Matematik'i düzenleyemez;
      // Sınıf öğretmeni ise kendi sınıfında Türkçe'yi de düzenleyebilir!
      expect(viewModel.canEditCourse(updatedTurk, 't-turk'), isTrue);
      expect(viewModel.canEditCourse(mathSlot, 't-turk'), isFalse);
      expect(viewModel.canEditCourse(updatedTurk, 't-math-owner'), isTrue);
    },
  );

  test(
    'Dersler birbirinden bağımsız ilerler; tamamlama, yeniden açma ve silme doğru çalışır',
    () async {
      const cls = ClassModel(
        id: '5-A',
        name: '5-A Sınıfı',
        grade: 'Ortaokul',
        gradeLevel: 5,
        classTeacherUid: 't-owner',
        teacherUids: ['t-owner'],
      );

      await viewModel.bindToClass(
        cls,
        currentTeacherUid: 't-owner',
        currentTeacherName: 'Ayşe Kaya',
        currentTeacherBranchKey: 'turkce',
      );
      await Future<void>.delayed(Duration.zero);

      viewModel.selectCourse('turkce');
      await Future<void>.delayed(Duration.zero);

      await viewModel.addOrUpdateUnit(
        title: '1. Konu',
        actorUid: 't-owner',
        actorName: 'Ayşe Kaya',
      );
      await viewModel.addOrUpdateUnit(
        title: '2. Konu',
        actorUid: 't-owner',
        actorName: 'Ayşe Kaya',
      );
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.nodes.length, 2);
      expect(viewModel.state.nodes[0].status, CurriculumNodeStatus.active);
      expect(viewModel.state.nodes[1].status, CurriculumNodeStatus.locked);

      // 1. konuyu tamamla -> 2. konu aktif olur
      final firstId = viewModel.state.nodes[0].unit.id;
      final secondId = viewModel.state.nodes[1].unit.id;
      await viewModel.markUnitCompleted(
        unitId: firstId,
        actorUid: 't-owner',
        actorName: 'Ayşe Kaya',
      );
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.nodes[0].status, CurriculumNodeStatus.completed);
      expect(viewModel.state.nodes[1].status, CurriculumNodeStatus.active);

      // 2. konuyu da tamamla -> tüm müfredat tamamlandı (currentUnitId == null)
      await viewModel.markUnitCompleted(
        unitId: secondId,
        actorUid: 't-owner',
        actorName: 'Ayşe Kaya',
      );
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.isCurriculumCompleted, isTrue);
      expect(viewModel.state.progress?.currentUnitId, isNull);

      // 1. konuyu yeniden aç -> 2. konu tekrar kilitlenir
      await viewModel.reopenUnit(
        unitId: firstId,
        actorUid: 't-owner',
        actorName: 'Ayşe Kaya',
      );
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.nodes[0].status, CurriculumNodeStatus.active);
      expect(viewModel.state.nodes[1].status, CurriculumNodeStatus.locked);

      // Aktif 1. konuyu sil -> ilerleme otomatik olarak 2. konuya kayar
      await viewModel.deleteUnit(
        unitId: firstId,
        actorUid: 't-owner',
        actorName: 'Ayşe Kaya',
      );
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.nodes.length, 1);
      expect(viewModel.state.nodes.first.unit.id, secondId);
      expect(viewModel.state.nodes.first.status, CurriculumNodeStatus.active);

      // Matematik dersine geçildiğinde kendi bağımsız (boş) yoluna sahiptir
      viewModel.selectCourse('matematik');
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.state.nodes, isEmpty);
    },
  );
}
