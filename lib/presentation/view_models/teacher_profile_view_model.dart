import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/core/models/teacher_preference_model.dart';
import 'package:lala/data/services/profile_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

class TeacherProfileState extends BaseState {
  const TeacherProfileState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.teacher,
    this.preferences = const TeacherPreferenceModel(),
    this.currentTabIndex = 0,
  });

  final TeacherModel? teacher;
  final TeacherPreferenceModel preferences;
  final int currentTabIndex;

  String get displayName {
    if (teacher == null) return '';
    final name = '${teacher!.firstName} ${teacher!.lastName}'.trim();
    return name.isNotEmpty ? name : teacher!.email;
  }

  @override
  TeacherProfileState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
    TeacherModel? teacher,
    bool clearTeacher = false,
    TeacherPreferenceModel? preferences,
    int? currentTabIndex,
  }) {
    return TeacherProfileState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
          clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      error: clearError ? null : error ?? this.error,
      teacher: clearTeacher ? null : teacher ?? this.teacher,
      preferences: preferences ?? this.preferences,
      currentTabIndex: currentTabIndex ?? this.currentTabIndex,
    );
  }
}

class TeacherProfileViewModel extends BaseViewModel<TeacherProfileState> {
  TeacherProfileViewModel(this._service) : super(const TeacherProfileState());

  final ProfileService _service;
  StreamSubscription<TeacherModel?>? _profileSub;
  String? _activeUid;

  void listenToProfile(String teacherUid) {
    if (teacherUid.isEmpty) return;
    if (_activeUid == teacherUid && _profileSub != null) return;

    _activeUid = teacherUid;
    _profileSub?.cancel();
    setLoading(true);
    _loadPreferences(teacherUid);

    _profileSub = _service.streamTeacherProfile(teacherUid).listen(
      (teacher) {
        state = state.copyWith(teacher: teacher, isLoading: false);
      },
      onError: (e) {
        handleError(e);
      },
    );
  }

  Future<void> _loadPreferences(String teacherUid) async {
    try {
      final prefs = await _service.getTeacherPreferences(teacherUid);
      state = state.copyWith(preferences: prefs);
    } catch (e) {
      debugPrint('TeacherProfileViewModel._loadPreferences error: $e');
    }
  }

  Future<bool> updateProfile(TeacherModel teacher) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.updateTeacherProfile(teacher);
      return true;
    });
    return result ?? false;
  }

  Future<bool> updatePreferences(TeacherPreferenceModel updated) async {
    final uid = _activeUid ?? state.teacher?.uid;
    if (uid == null || uid.isEmpty) return false;

    final previous = state.preferences;
    state = state.copyWith(preferences: updated);
    try {
      await _service.saveTeacherPreferences(uid, updated);
      return true;
    } catch (e) {
      state = state.copyWith(preferences: previous);
      handleError(e);
      return false;
    }
  }

  void setTabIndex(int index) {
    final clamped = index.clamp(0, 4);
    if (state.currentTabIndex == clamped) return;
    state = state.copyWith(currentTabIndex: clamped);
  }

  void reset() {
    _profileSub?.cancel();
    _profileSub = null;
    _activeUid = null;
    state = const TeacherProfileState();
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    super.dispose();
  }
}
