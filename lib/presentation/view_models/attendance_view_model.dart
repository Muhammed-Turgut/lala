import 'dart:async';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/attendance_model.dart';
import 'package:lala/data/services/attendance_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

class AttendanceState extends BaseState {
  const AttendanceState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.records = const [],
    this.studentHistory = const [],
  });

  final List<AttendanceRecordModel> records;
  final List<AttendanceRecordModel> studentHistory;

  @override
  AttendanceState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
    List<AttendanceRecordModel>? records,
    List<AttendanceRecordModel>? studentHistory,
  }) {
    return AttendanceState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      error: clearError ? null : error ?? this.error,
      records: records ?? this.records,
      studentHistory: studentHistory ?? this.studentHistory,
    );
  }
}

class AttendanceViewModel extends BaseViewModel<AttendanceState> {
  AttendanceViewModel(this._service) : super(const AttendanceState());

  final AttendanceService _service;
  StreamSubscription<List<AttendanceRecordModel>>? _recordsSub;

  Future<bool> saveAttendance({
    required String classId,
    required String date,
    required List<AttendanceRecordModel> records,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.saveAttendance(
        classId: classId,
        date: date,
        records: records,
      );
      return true;
    });
    return result ?? false;
  }

  void listenToAttendanceForDate({
    required String classId,
    required String date,
  }) {
    _recordsSub?.cancel();
    setLoading(true);

    _recordsSub = _service
        .streamAttendance(classId: classId, date: date)
        .listen(
      (records) {
        state = state.copyWith(records: records, isLoading: false);
      },
      onError: (e) {
        handleError(e);
      },
    );
  }

  Future<List<AttendanceRecordModel>> getStudentAttendanceHistory(
    String studentId,
  ) async {
    final result = await executeWithErrorHandling<List<AttendanceRecordModel>>(
      () => _service.getStudentAttendanceHistory(studentId),
    );
    return result ?? const [];
  }

  Stream<List<AttendanceRecordModel>> streamStudentAttendanceHistory(
    String studentId,
  ) {
    return _service.streamStudentAttendanceHistory(studentId);
  }

  @override
  void dispose() {
    _recordsSub?.cancel();
    super.dispose();
  }
}
