import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/parent_model.dart';
import 'package:lala/core/models/parent_preference_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/data/services/class_service.dart';
import 'package:lala/data/services/profile_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';
import 'package:lala/presentation/widgets/common/student_selector_widget.dart';

class ParentProfileState extends BaseState {
  const ParentProfileState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.parent,
    this.preferences = const ParentPreferenceModel(),
    this.children = const [],
    this.classesById = const {},
    this.selectedStudentIndex = 0,
    this.currentTabIndex = 0,
    this.isChildrenLoading = false,
  });

  final ParentModel? parent;
  final ParentPreferenceModel preferences;
  final List<StudentModel> children;
  final Map<String, ClassModel> classesById;
  final int selectedStudentIndex;
  final int currentTabIndex;
  final bool isChildrenLoading;

  String get displayName {
    if (parent == null) return 'Veli';
    final name = parent!.fullName;
    if (name.isNotEmpty) return name;
    return parent!.email.isNotEmpty ? parent!.email : 'Veli';
  }

  String get firstName {
    final name = parent?.firstName.trim() ?? '';
    return name.isNotEmpty ? name : 'Veli';
  }

  int get safeSelectedIndex {
    if (children.isEmpty) return 0;
    if (selectedStudentIndex < 0 || selectedStudentIndex >= children.length) {
      return 0;
    }
    return selectedStudentIndex;
  }

  StudentModel? get selectedStudent {
    if (children.isEmpty) return null;
    return children[safeSelectedIndex];
  }

  String? get selectedClassId => selectedStudent?.classId;

  ClassModel? get selectedClass {
    final cId = selectedClassId;
    if (cId == null || cId.isEmpty) return null;
    return classesById[cId];
  }

  String formatStudentClassLabel(StudentModel student) {
    final cls = student.classId != null ? classesById[student.classId!] : null;
    if (cls != null) {
      if (cls.grade.isNotEmpty && !cls.name.contains(cls.grade)) {
        return '${cls.name} · ${cls.grade}';
      }
      return cls.name;
    }
    if (student.className != null && student.className!.isNotEmpty) {
      return student.className!;
    }
    return 'Sınıf Bağlı Değil';
  }

  List<StudentSelectorItem> get selectorItems {
    return children.map((student) {
      final initial = student.firstName.trim().isNotEmpty
          ? student.firstName.trim()[0].toUpperCase()
          : 'Ö';
      return (
        name: student.fullName.isNotEmpty ? student.fullName : 'Öğrenci',
        grade: formatStudentClassLabel(student),
        avatar: initial,
      );
    }).toList();
  }

  @override
  ParentProfileState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
    ParentModel? parent,
    bool clearParent = false,
    ParentPreferenceModel? preferences,
    List<StudentModel>? children,
    Map<String, ClassModel>? classesById,
    int? selectedStudentIndex,
    int? currentTabIndex,
    bool? isChildrenLoading,
  }) {
    return ParentProfileState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
          clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      error: clearError ? null : error ?? this.error,
      parent: clearParent ? null : parent ?? this.parent,
      preferences: preferences ?? this.preferences,
      children: children ?? this.children,
      classesById: classesById ?? this.classesById,
      selectedStudentIndex: selectedStudentIndex ?? this.selectedStudentIndex,
      currentTabIndex: currentTabIndex ?? this.currentTabIndex,
      isChildrenLoading: isChildrenLoading ?? this.isChildrenLoading,
    );
  }
}

class ParentProfileViewModel extends BaseViewModel<ParentProfileState> {
  ParentProfileViewModel({
    required this._profileService,
    required this._classService,
  }) : super(const ParentProfileState());

  final ProfileService _profileService;
  final ClassService _classService;

  StreamSubscription<ParentModel?>? _profileSub;
  String? _activeUid;
  String _lastChildSignature = '';

  void initialize(String parentUid) {
    if (parentUid.isEmpty) return;
    if (_activeUid == parentUid && _profileSub != null) return;

    _activeUid = parentUid;
    _lastChildSignature = '';
    _profileSub?.cancel();
    setLoading(true);

    _loadPreferences(parentUid);

    _profileSub = _profileService.streamParentProfile(parentUid).listen(
      (parent) {
        state = state.copyWith(parent: parent, isLoading: false);
        if (parent != null) {
          final signature = _buildSignature(parent);
          if (signature != _lastChildSignature) {
            _lastChildSignature = signature;
            _loadChildrenAndClasses(parent);
          }
        } else {
          state = state.copyWith(
            children: const [],
            classesById: const {},
            selectedStudentIndex: 0,
            isChildrenLoading: false,
          );
        }
      },
      onError: (e) {
        handleError(e);
      },
    );
  }

  String _buildSignature(ParentModel parent) {
    final mapEntries = parent.childClassMap.entries
        .map((e) => '${e.key}:${e.value}')
        .toList()
      ..sort();
    return '${parent.childUids.join(',')}|${mapEntries.join(',')}';
  }

  Future<void> _loadPreferences(String parentUid) async {
    try {
      final prefs = await _profileService.getParentPreferences(parentUid);
      state = state.copyWith(preferences: prefs);
    } catch (e) {
      debugPrint('ParentProfileViewModel._loadPreferences error: $e');
    }
  }

  Future<void> _loadChildrenAndClasses(ParentModel parent) async {
    state = state.copyWith(isChildrenLoading: true);
    try {
      final resolvedChildren =
          await _profileService.resolveChildrenForParent(parent);
      final classMap = <String, ClassModel>{...state.classesById};

      for (final student in resolvedChildren) {
        final cId = student.classId;
        if (cId != null && cId.isNotEmpty && !classMap.containsKey(cId)) {
          final cls = await _classService.getClass(cId);
          if (cls != null) {
            classMap[cId] = cls;
          }
        }
      }

      final previousStudentUid = state.selectedStudent?.uid;
      var nextIndex = 0;
      if (previousStudentUid != null) {
        final foundIdx =
            resolvedChildren.indexWhere((s) => s.uid == previousStudentUid);
        if (foundIdx >= 0) {
          nextIndex = foundIdx;
        }
      }

      state = state.copyWith(
        children: resolvedChildren,
        classesById: classMap,
        selectedStudentIndex: nextIndex,
        isChildrenLoading: false,
      );
    } catch (e) {
      debugPrint('ParentProfileViewModel._loadChildrenAndClasses error: $e');
      state = state.copyWith(isChildrenLoading: false);
    }
  }

  Future<void> refreshChildren({String? selectStudentUid}) async {
    final uid = _activeUid ?? state.parent?.uid;
    if (uid == null || uid.isEmpty) return;

    try {
      final freshParent = await _profileService.getParentProfile(uid);
      if (freshParent == null) return;
      _lastChildSignature = _buildSignature(freshParent);
      state = state.copyWith(parent: freshParent);
      await _loadChildrenAndClasses(freshParent);
      if (selectStudentUid != null) {
        final idx =
            state.children.indexWhere((s) => s.uid == selectStudentUid);
        if (idx >= 0) {
          selectStudent(idx);
        }
      }
    } catch (e) {
      handleError(e);
    }
  }

  void selectStudent(int index) {
    if (index < 0 || index >= state.children.length) return;
    if (state.selectedStudentIndex == index) return;
    state = state.copyWith(selectedStudentIndex: index);
  }

  void setTabIndex(int index) {
    final clamped = index.clamp(0, 4);
    if (state.currentTabIndex == clamped) return;
    state = state.copyWith(currentTabIndex: clamped);
  }

  Future<String?> uploadAvatar({
    required String parentUid,
    required File imageFile,
  }) async {
    return executeWithErrorHandling<String>(
      () => _profileService.uploadParentAvatar(
        parentUid: parentUid,
        imageFile: imageFile,
      ),
    );
  }

  Future<bool> updateProfile(ParentModel updatedParent) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _profileService.updateParentProfile(updatedParent);
      state = state.copyWith(parent: updatedParent);
      return true;
    });
    return result ?? false;
  }

  Future<bool> updateStudentDetails(StudentModel updatedStudent) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _profileService.saveStudent(updatedStudent);
      final updatedList = state.children.map((s) {
        return s.uid == updatedStudent.uid ? updatedStudent : s;
      }).toList();
      state = state.copyWith(children: updatedList);
      return true;
    });
    return result ?? false;
  }

  Future<bool> updatePreferences(ParentPreferenceModel updatedPreferences) async {
    final uid = _activeUid ?? state.parent?.uid;
    if (uid == null || uid.isEmpty) return false;

    final previous = state.preferences;
    state = state.copyWith(preferences: updatedPreferences);
    try {
      await _profileService.saveParentPreferences(uid, updatedPreferences);
      return true;
    } catch (e) {
      state = state.copyWith(preferences: previous);
      handleError(e);
      return false;
    }
  }

  void reset() {
    _profileSub?.cancel();
    _profileSub = null;
    _activeUid = null;
    _lastChildSignature = '';
    state = const ParentProfileState();
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    super.dispose();
  }
}
