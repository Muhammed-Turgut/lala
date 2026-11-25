import 'dart:async';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/data/services/profile_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

class TeacherProfileState extends BaseState {
  const TeacherProfileState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.teacher,
  });

  final TeacherModel? teacher;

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
  }) {
    return TeacherProfileState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      error: clearError ? null : error ?? this.error,
      teacher: clearTeacher ? null : teacher ?? this.teacher,
    );
  }
}

class TeacherProfileViewModel extends BaseViewModel<TeacherProfileState> {
  TeacherProfileViewModel(this._service) : super(const TeacherProfileState());

  final ProfileService _service;
  StreamSubscription<TeacherModel?>? _profileSub;

  void listenToProfile(String teacherUid) {
    _profileSub?.cancel();
    setLoading(true);

    _profileSub = _service.streamTeacherProfile(teacherUid).listen(
      (teacher) {
        state = state.copyWith(teacher: teacher, isLoading: false);
      },
      onError: (e) {
        handleError(e);
      },
    );
  }

  Future<bool> updateProfile(TeacherModel teacher) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.updateTeacherProfile(teacher);
      return true;
    });
    return result ?? false;
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    super.dispose();
  }
}
