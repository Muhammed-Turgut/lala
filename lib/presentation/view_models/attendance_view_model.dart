import 'dart:async';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/attendance_model.dart';
import 'package:lala/data/services/attendance_service.dart';
import 'package:lala/data/services/notification_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

class AttendanceState extends BaseState {
  const AttendanceState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.records = const [],
    this.studentHistory = const [],
    this.todayStudentRecord,
  });

  final List<AttendanceRecordModel> records;
  final List<AttendanceRecordModel> studentHistory;
  final AttendanceRecordModel? todayStudentRecord;

  @override
  AttendanceState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
    List<AttendanceRecordModel>? records,
    List<AttendanceRecordModel>? studentHistory,
    AttendanceRecordModel? todayStudentRecord,
    bool clearTodayStudentRecord = false,
  }) {
    return AttendanceState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
          clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      error: clearError ? null : error ?? this.error,
      records: records ?? this.records,
      studentHistory: studentHistory ?? this.studentHistory,
      todayStudentRecord: clearTodayStudentRecord
          ? null
          : todayStudentRecord ?? this.todayStudentRecord,
    );
  }
}

class AttendanceViewModel extends BaseViewModel<AttendanceState> {
  AttendanceViewModel(
    this._service, {
    this._notificationService,
  }) : super(const AttendanceState());

  final AttendanceService _service;
  final NotificationService? _notificationService;
  StreamSubscription<List<AttendanceRecordModel>>? _recordsSub;
  StreamSubscription<AttendanceRecordModel?>? _studentTodaySub;
  String? _activeStudentTodayKey;

  static String todayIsoDate() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  Future<bool> saveAttendance({
    required String classId,
    required String date,
    required List<AttendanceRecordModel> records,
    String? className,
    String? teacherName,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.saveAttendance(
        classId: classId,
        date: date,
        records: records,
      );
      final senderUid = records.isNotEmpty ? records.first.teacherUid : null;
      await _notificationService?.sendAttendanceAlertsToParents(
        classId: classId,
        className: className,
        records: records,
        senderUid: senderUid,
        senderName: teacherName,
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

    _recordsSub =
        _service.streamAttendance(classId: classId, date: date).listen(
      (records) {
        state = state.copyWith(
          records: records,
          isLoading: false,
          clearError: true,
          clearErrorMessage: true,
        );
      },
      onError: (e) {
        _recordsSub = null;
        handleError(e);
      },
    );
  }

  void listenToStudentAttendanceOnDate({
    required String classId,
    required String date,
    required String studentId,
  }) {
    final key = '$classId|$date|$studentId';
    if (_activeStudentTodayKey == key && _studentTodaySub != null) return;

    _activeStudentTodayKey = key;
    _studentTodaySub?.cancel();

    if (classId.isEmpty || studentId.isEmpty) {
      state = state.copyWith(clearTodayStudentRecord: true);
      return;
    }

    _studentTodaySub = _service
        .streamStudentAttendanceOnDate(
          classId: classId,
          date: date,
          studentId: studentId,
        )
        .listen(
      (record) {
        if (record == null) {
          state = state.copyWith(clearTodayStudentRecord: true);
        } else {
          state = state.copyWith(todayStudentRecord: record);
        }
      },
      onError: (e) {
        _studentTodaySub = null;
        _activeStudentTodayKey = null;
        handleError(e);
      },
    );
  }

  Future<List<AttendanceRecordModel>> loadRecentStudentAttendance({
    required String classId,
    required String studentId,
    int days = 7,
  }) async {
    final result = await executeWithErrorHandling<List<AttendanceRecordModel>>(
      () => _service.getRecentStudentAttendanceForClass(
        classId: classId,
        studentId: studentId,
        days: days,
      ),
    );
    final list = result ?? const [];
    state = state.copyWith(studentHistory: list);
    return list;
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

  void reset() {
    _recordsSub?.cancel();
    _studentTodaySub?.cancel();
    _recordsSub = null;
    _studentTodaySub = null;
    _activeStudentTodayKey = null;
    state = const AttendanceState();
  }

  @override
  void dispose() {
    _recordsSub?.cancel();
    _studentTodaySub?.cancel();
    super.dispose();
  }
}
