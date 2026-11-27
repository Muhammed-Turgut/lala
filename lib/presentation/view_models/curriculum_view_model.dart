import 'dart:async';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/core/models/class_join_request_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/course_assignment_model.dart';
import 'package:lala/core/models/curriculum_progress_model.dart';
import 'package:lala/core/models/curriculum_unit_model.dart';
import 'package:lala/data/services/assignment_service.dart';
import 'package:lala/data/services/curriculum_service.dart';
import 'package:lala/data/services/notification_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

class CurriculumNodeItem {
  const CurriculumNodeItem({
    required this.unit,
    required this.status,
    required this.displayNumber,
  });

  final CurriculumUnitModel unit;
  final CurriculumNodeStatus status;
  final int displayNumber;
}

class CurriculumState extends BaseState {
  const CurriculumState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.boundClass,
    this.assignments = const [],
    this.joinRequests = const [],
    this.selectedCourseKey,
    this.units = const [],
    this.progress,
    this.isSaving = false,
  });

  final ClassModel? boundClass;
  final List<CourseAssignmentModel> assignments;
  final List<ClassJoinRequestModel> joinRequests;
  final String? selectedCourseKey;
  final List<CurriculumUnitModel> units;
  final CurriculumProgressModel? progress;
  final bool isSaving;

  CourseAssignmentModel? get selectedAssignment {
    if (selectedCourseKey == null || assignments.isEmpty) return null;
    for (final a in assignments) {
      if (a.courseKey == selectedCourseKey) return a;
    }
    return assignments.first;
  }

  List<ClassJoinRequestModel> get pendingJoinRequests =>
      joinRequests.where((r) => r.isPending).toList();

  List<CurriculumNodeItem> get nodes {
    if (units.isEmpty) return const [];
    final sorted = List<CurriculumUnitModel>.from(units)
      ..sort((a, b) => a.order.compareTo(b.order));

    final completedSet = {...(progress?.completedUnitIds ?? const [])};
    String? firstUncompletedId;
    for (final u in sorted) {
      if (!completedSet.contains(u.id)) {
        firstUncompletedId = u.id;
        break;
      }
    }

    var topicCounter = 0;
    return sorted.map((u) {
      if (!u.isChestUnit) topicCounter++;
      final status = progress != null
          ? progress!.statusForUnit(
              u.id,
              isFirstUncompleted: u.id == firstUncompletedId,
            )
          : (u.id == firstUncompletedId
              ? CurriculumNodeStatus.active
              : CurriculumNodeStatus.locked);
      return CurriculumNodeItem(
        unit: u,
        status: status,
        displayNumber: topicCounter,
      );
    }).toList();
  }

  CurriculumNodeItem? get activeNode {
    for (final n in nodes) {
      if (n.status == CurriculumNodeStatus.active) return n;
    }
    return null;
  }

  bool get isCurriculumCompleted {
    final list = nodes;
    return list.isNotEmpty &&
        list.every((n) => n.status == CurriculumNodeStatus.completed);
  }

  double get progressPercent {
    if (units.isEmpty) return 0.0;
    final completedCount = nodes
        .where((n) => n.status == CurriculumNodeStatus.completed)
        .length;
    return (completedCount / units.length).clamp(0.0, 1.0);
  }

  @override
  CurriculumState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
    ClassModel? boundClass,
    List<CourseAssignmentModel>? assignments,
    List<ClassJoinRequestModel>? joinRequests,
    String? selectedCourseKey,
    bool clearSelectedCourseKey = false,
    List<CurriculumUnitModel>? units,
    CurriculumProgressModel? progress,
    bool clearProgress = false,
    bool? isSaving,
  }) {
    return CurriculumState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      error: clearError ? null : (error ?? this.error),
      boundClass: boundClass ?? this.boundClass,
      assignments: assignments ?? this.assignments,
      joinRequests: joinRequests ?? this.joinRequests,
      selectedCourseKey: clearSelectedCourseKey
          ? null
          : (selectedCourseKey ?? this.selectedCourseKey),
      units: units ?? this.units,
      progress: clearProgress ? null : (progress ?? this.progress),
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

class CurriculumViewModel extends BaseViewModel<CurriculumState> {
  CurriculumViewModel({
    required this._assignmentService,
    required this._curriculumService,
    this._notificationService,
  }) : super(const CurriculumState());

  final AssignmentService _assignmentService;
  final CurriculumService _curriculumService;
  final NotificationService? _notificationService;

  StreamSubscription<List<CourseAssignmentModel>>? _assignmentsSub;
  StreamSubscription<List<ClassJoinRequestModel>>? _joinRequestsSub;
  StreamSubscription<List<CurriculumUnitModel>>? _unitsSub;
  StreamSubscription<CurriculumProgressModel?>? _progressSub;

  String? _preferredTeacherUid;

  bool canEditSelectedCourse(String? uid) {
    return _assignmentService.canEditCourse(
      classModel: state.boundClass,
      assignment: state.selectedAssignment,
      uid: uid,
    );
  }

  bool canEditCourse(CourseAssignmentModel assignment, String? uid) {
    return _assignmentService.canEditCourse(
      classModel: state.boundClass,
      assignment: assignment,
      uid: uid,
    );
  }

  bool canManageAssignments(String? uid) {
    return _assignmentService.canManageAssignments(
      classModel: state.boundClass,
      uid: uid,
    );
  }

  Future<void> bindToClass(
    ClassModel classModel, {
    String? currentTeacherUid,
    String? currentTeacherName,
    String? currentTeacherBranchKey,
  }) async {
    _preferredTeacherUid = currentTeacherUid;
    if (state.boundClass?.id == classModel.id && _assignmentsSub != null) {
      // Yalnızca sınıf meta verisi güncellendiyse state'i tazele
      if (state.boundClass != classModel) {
        state = state.copyWith(boundClass: classModel);
      }
      return;
    }

    _cancelAllSubscriptions();
    state = state.copyWith(
      boundClass: classModel,
      assignments: const [],
      joinRequests: const [],
      units: const [],
      clearProgress: true,
      clearSelectedCourseKey: true,
      isLoading: true,
    );

    List<CourseAssignmentModel> seededFallback = const [];
    try {
      final isTeacherViewer =
          currentTeacherUid != null && currentTeacherUid.isNotEmpty;
      final isOwner = classModel.isClassTeacher(currentTeacherUid);
      seededFallback = await _assignmentService.ensureClassAssignments(
        classModel: classModel,
        classTeacherUid: isOwner
            ? currentTeacherUid
            : classModel.effectiveClassTeacherUid,
        classTeacherName: isOwner ? currentTeacherName : null,
        classTeacherBranchKey: isOwner ? currentTeacherBranchKey : null,
        persistIfMissing: isTeacherViewer,
      );
    } catch (e) {
      handleError(e);
    }

    _assignmentsSub = _assignmentService
        .streamAssignments(classModel.id)
        .listen(
      (streamedAssignments) {
        final assignments = streamedAssignments.isNotEmpty
            ? streamedAssignments
            : seededFallback;
        String? nextKey = state.selectedCourseKey;
        final exists = nextKey != null &&
            assignments.any((a) => a.courseKey == nextKey);

        if (!exists && assignments.isNotEmpty) {
          // Branş öğretmeni ise önce kendi dersini seç, değilse ilk dersi seç
          CourseAssignmentModel? ownCourse;
          if (_preferredTeacherUid != null &&
              !classModel.isClassTeacher(_preferredTeacherUid)) {
            for (final a in assignments) {
              if (a.teacherUid == _preferredTeacherUid) {
                ownCourse = a;
                break;
              }
            }
          }
          nextKey = (ownCourse ?? assignments.first).courseKey;
        }

        final keyChanged = nextKey != state.selectedCourseKey;
        state = state.copyWith(
          assignments: assignments,
          selectedCourseKey: nextKey,
          isLoading: false,
          clearError: true,
          clearErrorMessage: true,
        );

        if (keyChanged && nextKey != null) {
          _listenToSubjectCurriculum(classModel.id, nextKey);
        }
      },
      onError: (e) {
        _assignmentsSub = null;
        handleError(e);
      },
    );

    _joinRequestsSub = _assignmentService
        .streamJoinRequests(classModel.id)
        .listen(
      (requests) {
        state = state.copyWith(joinRequests: requests);
      },
      onError: (e) {
        _joinRequestsSub = null;
        handleError(e);
      },
    );
  }

  void selectCourse(String courseKey) {
    final classId = state.boundClass?.id;
    if (classId == null || state.selectedCourseKey == courseKey) return;

    state = state.copyWith(
      selectedCourseKey: courseKey,
      units: const [],
      clearProgress: true,
      isLoading: true,
    );
    _listenToSubjectCurriculum(classId, courseKey);
  }

  void _listenToSubjectCurriculum(String classId, String courseKey) {
    _unitsSub?.cancel();
    _progressSub?.cancel();

    _unitsSub = _curriculumService
        .streamUnits(classId: classId, courseKey: courseKey)
        .listen(
      (units) {
        state = state.copyWith(units: units, isLoading: false);
      },
      onError: handleError,
    );

    _progressSub = _curriculumService
        .streamProgress(classId: classId, courseKey: courseKey)
        .listen(
      (progress) {
        state = state.copyWith(
          progress: progress,
          clearProgress: progress == null,
          isLoading: false,
        );
      },
      onError: handleError,
    );
  }

  Future<bool> applyMebTemplate({
    required String actorUid,
    required String actorName,
  }) async {
    final cls = state.boundClass;
    final courseKey = state.selectedCourseKey;
    if (cls == null ||
        courseKey == null ||
        state.isSaving ||
        !canEditSelectedCourse(actorUid)) {
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true, clearErrorMessage: true);
    try {
      final seeded = await _curriculumService.seedFromTemplate(
        classId: cls.id,
        gradeLevel: cls.gradeLevel,
        courseKey: courseKey,
        updatedByUid: actorUid,
        updatedByName: actorName,
      );
      state = state.copyWith(isSaving: false);
      return seeded;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      handleError(e);
      return false;
    }
  }

  Future<bool> addOrUpdateUnit({
    String? existingUnitId,
    required String title,
    String? description,
    bool isChestUnit = false,
    required String actorUid,
    required String actorName,
  }) async {
    final cls = state.boundClass;
    final courseKey = state.selectedCourseKey;
    if (cls == null ||
        courseKey == null ||
        state.isSaving ||
        !canEditSelectedCourse(actorUid)) {
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true, clearErrorMessage: true);
    try {
      CurriculumUnitModel? existing;
      if (existingUnitId != null) {
        for (final u in state.units) {
          if (u.id == existingUnitId) {
            existing = u;
            break;
          }
        }
      }

      final unit = CurriculumUnitModel(
        id: existing?.id ?? '',
        classId: cls.id,
        courseKey: courseKey,
        order: existing?.order ?? state.units.length,
        title: title.trim(),
        description: description?.trim().isNotEmpty == true
            ? description!.trim()
            : null,
        isChestUnit: isChestUnit,
        stars: existing?.stars ?? 3,
        updatedByUid: actorUid,
        updatedByName: actorName,
        updatedAt: DateTime.now(),
      );

      await _curriculumService.saveUnit(
        unit: unit,
        existingUnits: state.units,
        currentProgress: state.progress,
      );
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      handleError(e);
      return false;
    }
  }

  Future<bool> markUnitCompleted({
    required String unitId,
    required String actorUid,
    required String actorName,
    int stars = 3,
  }) async {
    final cls = state.boundClass;
    final courseKey = state.selectedCourseKey;
    if (cls == null ||
        courseKey == null ||
        state.isSaving ||
        !canEditSelectedCourse(actorUid)) {
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true, clearErrorMessage: true);
    try {
      await _curriculumService.markUnitCompleted(
        classId: cls.id,
        courseKey: courseKey,
        unitId: unitId,
        units: state.units,
        currentProgress: state.progress,
        updatedByUid: actorUid,
        updatedByName: actorName,
        stars: stars,
      );

      CurriculumUnitModel? completedUnit;
      for (final u in state.units) {
        if (u.id == unitId) {
          completedUnit = u;
          break;
        }
      }
      final courseLabel =
          state.selectedAssignment?.displayName ?? courseKey;
      final unitLabel = completedUnit?.title ?? 'Ünite';
      await _notificationService?.sendToClassParents(
        classId: cls.id,
        className: cls.name,
        type: AppNotificationType.curriculumCompleted,
        title: '$courseLabel · Kazanım Tamamlandı',
        body: '"$unitLabel" ünitesi sınıfta tamamlandı!',
        targetEntityId: courseKey,
        senderUid: actorUid,
        senderName: actorName,
      );

      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      handleError(e);
      return false;
    }
  }

  Future<bool> reopenUnit({
    required String unitId,
    required String actorUid,
    required String actorName,
  }) async {
    final cls = state.boundClass;
    final courseKey = state.selectedCourseKey;
    if (cls == null ||
        courseKey == null ||
        state.isSaving ||
        !canEditSelectedCourse(actorUid)) {
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true, clearErrorMessage: true);
    try {
      await _curriculumService.reopenUnit(
        classId: cls.id,
        courseKey: courseKey,
        unitId: unitId,
        units: state.units,
        currentProgress: state.progress,
        updatedByUid: actorUid,
        updatedByName: actorName,
      );
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      handleError(e);
      return false;
    }
  }

  Future<bool> deleteUnit({
    required String unitId,
    required String actorUid,
    required String actorName,
  }) async {
    final cls = state.boundClass;
    final courseKey = state.selectedCourseKey;
    if (cls == null ||
        courseKey == null ||
        state.isSaving ||
        !canEditSelectedCourse(actorUid)) {
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true, clearErrorMessage: true);
    try {
      await _curriculumService.deleteUnit(
        classId: cls.id,
        courseKey: courseKey,
        unitId: unitId,
        units: state.units,
        currentProgress: state.progress,
        updatedByUid: actorUid,
        updatedByName: actorName,
      );
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      handleError(e);
      return false;
    }
  }

  Future<bool> moveUnit({
    required String unitId,
    required int delta,
    required String actorUid,
    required String actorName,
  }) async {
    final cls = state.boundClass;
    final courseKey = state.selectedCourseKey;
    if (cls == null ||
        courseKey == null ||
        state.isSaving ||
        !canEditSelectedCourse(actorUid)) {
      return false;
    }

    final sorted = List<CurriculumUnitModel>.from(state.units)
      ..sort((a, b) => a.order.compareTo(b.order));
    final index = sorted.indexWhere((u) => u.id == unitId);
    if (index == -1) return false;
    final targetIndex = index + delta;
    if (targetIndex < 0 || targetIndex >= sorted.length) return false;

    final moved = sorted.removeAt(index);
    sorted.insert(targetIndex, moved);

    state = state.copyWith(isSaving: true, clearError: true, clearErrorMessage: true);
    try {
      await _curriculumService.reorderUnits(
        classId: cls.id,
        courseKey: courseKey,
        orderedUnits: sorted,
        currentProgress: state.progress,
        updatedByUid: actorUid,
        updatedByName: actorName,
      );
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      handleError(e);
      return false;
    }
  }

  Future<bool> assignTeacher({
    required CourseAssignmentModel assignment,
    required String? teacherUid,
    required String? teacherName,
    required String actorUid,
  }) async {
    if (state.isSaving || !canManageAssignments(actorUid)) return false;

    state = state.copyWith(isSaving: true);
    try {
      await _assignmentService.assignTeacherToCourse(
        assignment: assignment,
        teacherUid: teacherUid,
        teacherName: teacherName,
        assignedByUid: actorUid,
      );
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      handleError(e);
      return false;
    }
  }

  Future<bool> addCustomCourse({
    required String courseName,
    required String actorUid,
    String? assignedTeacherUid,
    String? assignedTeacherName,
  }) async {
    final cls = state.boundClass;
    if (cls == null || state.isSaving || !canManageAssignments(actorUid)) {
      return false;
    }

    state = state.copyWith(isSaving: true);
    try {
      final created = await _assignmentService.addCustomCourse(
        classId: cls.id,
        customCourseName: courseName,
        createdByUid: actorUid,
        assignedTeacherUid: assignedTeacherUid,
        assignedTeacherName: assignedTeacherName,
      );
      state = state.copyWith(isSaving: false);
      selectCourse(created.courseKey);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      handleError(e);
      return false;
    }
  }

  Future<bool> submitBranchJoinRequest({
    required ClassModel targetClass,
    required String teacherUid,
    required String teacherName,
    required String courseKey,
    required String courseDisplayName,
  }) async {
    if (state.isSaving) return false;
    state = state.copyWith(isSaving: true);
    try {
      // Hedef sınıfın ders slotları henüz üretilmediyse önce üret
      await _assignmentService.ensureClassAssignments(classModel: targetClass);
      await _assignmentService.submitJoinRequest(
        classId: targetClass.id,
        className: targetClass.name,
        teacherUid: teacherUid,
        teacherName: teacherName,
        courseKey: courseKey,
        courseDisplayName: courseDisplayName,
      );

      final classTeacherUid = targetClass.effectiveClassTeacherUid;
      if (classTeacherUid != null &&
          classTeacherUid.isNotEmpty &&
          classTeacherUid != teacherUid) {
        await _notificationService?.sendNotification(
          AppNotificationModel(
            id: '',
            recipientUid: classTeacherUid,
            recipientRole: NotificationRecipientRole.teacher,
            type: AppNotificationType.teacherJoinRequest,
            title: 'Branş Öğretmeni Katılım Başvurusu',
            body:
                '$teacherName, ${targetClass.name} sınıfında $courseDisplayName dersi için başvurdu.',
            classId: targetClass.id,
            className: targetClass.name,
            targetEntityId: courseKey,
            senderUid: teacherUid,
            senderName: teacherName,
            createdAt: DateTime.now(),
          ),
        );
      }

      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      handleError(e);
      return false;
    }
  }

  Future<bool> resolveJoinRequest({
    required ClassJoinRequestModel request,
    required JoinRequestStatus decision,
    required String actorUid,
  }) async {
    if (state.isSaving || !canManageAssignments(actorUid)) return false;
    state = state.copyWith(isSaving: true);
    try {
      await _assignmentService.resolveJoinRequest(
        request: request,
        decision: decision,
        resolvedByUid: actorUid,
      );

      if (decision == JoinRequestStatus.approved &&
          request.teacherUid.isNotEmpty &&
          request.teacherUid != actorUid) {
        await _notificationService?.sendNotification(
          AppNotificationModel(
            id: '',
            recipientUid: request.teacherUid,
            recipientRole: NotificationRecipientRole.teacher,
            type: AppNotificationType.teacherJoinApproved,
            title: 'Sınıf Katılım Başvurunuz Onaylandı',
            body:
                '${request.className} sınıfında ${request.courseDisplayName} dersine atandınız.',
            classId: request.classId,
            className: request.className,
            targetEntityId: request.courseKey,
            senderUid: actorUid,
            createdAt: DateTime.now(),
          ),
        );
      }

      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      handleError(e);
      return false;
    }
  }

  Future<List<CourseAssignmentModel>> fetchAssignmentsForClass(
    ClassModel classModel,
  ) async {
    return _assignmentService.ensureClassAssignments(classModel: classModel);
  }

  void reset() {
    _cancelAllSubscriptions();
    _preferredTeacherUid = null;
    state = const CurriculumState();
  }

  void _cancelAllSubscriptions() {
    _assignmentsSub?.cancel();
    _joinRequestsSub?.cancel();
    _unitsSub?.cancel();
    _progressSub?.cancel();
    _assignmentsSub = null;
    _joinRequestsSub = null;
    _unitsSub = null;
    _progressSub = null;
  }

  @override
  void dispose() {
    _cancelAllSubscriptions();
    super.dispose();
  }
}
