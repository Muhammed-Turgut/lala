import 'dart:io';
import 'package:lala/core/models/parent_model.dart';
import 'package:lala/core/models/parent_preference_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/core/models/teacher_preference_model.dart';
import 'package:lala/data/repositories/profile_repository.dart';

class ProfileService {
  const ProfileService(this._repository);

  final ProfileRepository _repository;

  Future<ParentModel?> getParentProfile(String uid) {
    return _repository.getParentProfile(uid);
  }

  Stream<ParentModel?> streamParentProfile(String uid) {
    return _repository.streamParentProfile(uid);
  }

  Future<void> updateParentProfile(ParentModel parent) {
    return _repository.updateParentProfile(parent);
  }

  Future<String> uploadParentAvatar({
    required String parentUid,
    required File imageFile,
  }) {
    return _repository.uploadParentAvatar(
      parentUid: parentUid,
      imageFile: imageFile,
    );
  }

  Future<TeacherModel?> getTeacherProfile(String uid) {
    return _repository.getTeacherProfile(uid);
  }

  Stream<TeacherModel?> streamTeacherProfile(String uid) {
    return _repository.streamTeacherProfile(uid);
  }

  Future<void> updateTeacherProfile(TeacherModel teacher) {
    return _repository.updateTeacherProfile(teacher);
  }

  Future<ParentPreferenceModel> getParentPreferences(String parentUid) {
    return _repository.getParentPreferences(parentUid);
  }

  Future<void> saveParentPreferences(
    String parentUid,
    ParentPreferenceModel preferences,
  ) {
    return _repository.saveParentPreferences(parentUid, preferences);
  }

  Future<TeacherPreferenceModel> getTeacherPreferences(String teacherUid) {
    return _repository.getTeacherPreferences(teacherUid);
  }

  Future<void> saveTeacherPreferences(
    String teacherUid,
    TeacherPreferenceModel preferences,
  ) {
    return _repository.saveTeacherPreferences(teacherUid, preferences);
  }

  Future<List<StudentModel>> getStudentsForParent(List<String> childUids) {
    return _repository.getStudentsForParent(childUids);
  }

  Future<List<StudentModel>> resolveChildrenForParent(ParentModel parent) {
    return _repository.resolveChildrenForParent(parent);
  }

  Future<List<StudentModel>> getStudentsByClass(String classId) {
    return _repository.getStudentsByClass(classId);
  }

  Future<StudentModel?> getStudent(String studentId) {
    return _repository.getStudent(studentId);
  }

  Future<void> saveStudent(StudentModel student) {
    return _repository.saveStudent(student);
  }
}
