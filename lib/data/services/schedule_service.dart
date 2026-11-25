import 'package:lala/core/models/schedule_item_model.dart';
import 'package:lala/data/repositories/schedule_repository.dart';

class ScheduleService {
  const ScheduleService(this._repository);

  final ScheduleRepository _repository;

  Future<List<ScheduleItemModel>> getSchedule(String classId) {
    return _repository.getSchedule(classId: classId);
  }

  Stream<List<ScheduleItemModel>> streamSchedule(String classId) {
    return _repository.streamSchedule(classId: classId);
  }

  Future<List<ScheduleItemModel>> getTeacherSchedule(String teacherUid) {
    return _repository.getTeacherSchedule(teacherUid: teacherUid);
  }

  Stream<List<ScheduleItemModel>> streamTeacherSchedule(String teacherUid) {
    return _repository.streamTeacherSchedule(teacherUid: teacherUid);
  }

  Future<void> saveScheduleItem({
    required ScheduleItemModel item,
    String? classId,
  }) {
    return _repository.saveScheduleItem(item: item, classId: classId);
  }

  Future<void> deleteScheduleItem({
    required String itemId,
    String? teacherUid,
    String? classId,
  }) {
    return _repository.deleteScheduleItem(
      itemId: itemId,
      teacherUid: teacherUid,
      classId: classId,
    );
  }

  Future<void> batchSaveSchedule({
    required List<ScheduleItemModel> items,
    String? classId,
    String? teacherUid,
  }) {
    return _repository.batchSaveSchedule(
      items: items,
      classId: classId,
      teacherUid: teacherUid,
    );
  }
}
