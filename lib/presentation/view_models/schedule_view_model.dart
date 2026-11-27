import 'dart:async';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/schedule_item_model.dart';
import 'package:lala/data/services/schedule_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

class ScheduleState extends BaseState {
  const ScheduleState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.items = const [],
    this.selectedDayIndex = 0, // 0: Pazartesi
    this.selectedClassFilter = 'Tüm Sınıflarım',
    this.availableClasses = const ['Tüm Sınıflarım'],
  });

  final List<ScheduleItemModel> items;
  final int selectedDayIndex;
  final String selectedClassFilter;
  final List<String> availableClasses;

  List<ScheduleItemModel> get dayItems =>
      items.where((i) => i.dayIndex == selectedDayIndex).toList();

  List<ScheduleItemModel> get filteredItems {
    final dayList = dayItems;
    if (selectedClassFilter == 'Tüm Sınıflarım') return dayList;
    return dayList
        .where((i) =>
            i.className == selectedClassFilter ||
            i.classId == selectedClassFilter)
        .toList();
  }

  ScheduleItemModel? get activeItem =>
      items.cast<ScheduleItemModel?>().firstWhere(
            (i) =>
                i?.status == ScheduleStatus.active &&
                i?.dayIndex == selectedDayIndex,
            orElse: () => null,
          );

  @override
  ScheduleState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
    List<ScheduleItemModel>? items,
    int? selectedDayIndex,
    String? selectedClassFilter,
    List<String>? availableClasses,
  }) {
    return ScheduleState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      error: clearError ? null : error ?? this.error,
      items: items ?? this.items,
      selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
      selectedClassFilter: selectedClassFilter ?? this.selectedClassFilter,
      availableClasses: availableClasses ?? this.availableClasses,
    );
  }
}

class ScheduleViewModel extends BaseViewModel<ScheduleState> {
  ScheduleViewModel(this._service) : super(const ScheduleState());

  final ScheduleService _service;
  StreamSubscription<List<ScheduleItemModel>>? _scheduleSub;

  void setDayIndex(int dayIndex) {
    state = state.copyWith(selectedDayIndex: dayIndex);
  }

  void setClassFilter(String classFilter) {
    state = state.copyWith(selectedClassFilter: classFilter);
  }

  void listenToTeacherSchedule(String teacherUid) {
    _scheduleSub?.cancel();
    setLoading(true);

    _scheduleSub = _service.streamTeacherSchedule(teacherUid).listen(
      (items) {
        final classes = <String>{'Tüm Sınıflarım'};
        for (final item in items) {
          if (item.className != null && item.className!.isNotEmpty) {
            classes.add(item.className!);
          } else if (item.classId != null && item.classId!.isNotEmpty) {
            classes.add(item.classId!);
          }
        }
        state = state.copyWith(
          items: items,
          availableClasses: classes.toList(),
          isLoading: false,
        );
      },
      onError: (e) {
        _scheduleSub = null;
        handleError(e);
      },
    );
  }

  void listenToClassSchedule(String classId) {
    _scheduleSub?.cancel();
    setLoading(true);

    _scheduleSub = _service.streamSchedule(classId).listen(
      (items) {
        state = state.copyWith(
          items: items,
          isLoading: false,
          clearError: true,
          clearErrorMessage: true,
        );
      },
      onError: (e) {
        _scheduleSub = null;
        handleError(e);
      },
    );
  }

  Future<bool> saveItem({
    required ScheduleItemModel item,
    String? classId,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.saveScheduleItem(item: item, classId: classId);
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteItem({
    required String itemId,
    String? teacherUid,
    String? classId,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.deleteScheduleItem(
        itemId: itemId,
        teacherUid: teacherUid,
        classId: classId,
      );
      return true;
    });
    return result ?? false;
  }

  Future<bool> batchSaveSchedule({
    required List<ScheduleItemModel> items,
    String? classId,
    String? teacherUid,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.batchSaveSchedule(
        items: items,
        classId: classId,
        teacherUid: teacherUid,
      );
      return true;
    });
    return result ?? false;
  }

  void reset() {
    _scheduleSub?.cancel();
    _scheduleSub = null;
    state = const ScheduleState();
  }

  @override
  void dispose() {
    _scheduleSub?.cancel();
    super.dispose();
  }
}
