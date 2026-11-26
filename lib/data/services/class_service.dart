import 'dart:io';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_gallery_item_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/data/repositories/class_repository.dart';

class ClassService {
  const ClassService(this._repository);

  final ClassRepository _repository;

  Future<List<ClassHomeworkModel>> getHomeworks(String classId) {
    return _repository.getHomeworks(classId: classId);
  }

  Stream<List<ClassHomeworkModel>> streamHomeworks(String classId) {
    return _repository.streamHomeworks(classId: classId);
  }

  Future<void> addHomework({
    required String classId,
    required String courseName,
    required String description,
    required String dueDate,
    String? teacherUid,
  }) {
    final homework = ClassHomeworkModel(
      id: '',
      courseName: courseName.trim(),
      description: description.trim(),
      dueDate: dueDate.trim(),
      classId: classId,
      teacherUid: teacherUid,
      createdAt: DateTime.now(),
    );
    return _repository.addHomework(classId: classId, homework: homework);
  }

  Future<void> updateHomework({
    required String classId,
    required ClassHomeworkModel homework,
  }) {
    return _repository.updateHomework(classId: classId, homework: homework);
  }

  Future<void> deleteHomework({
    required String classId,
    required String homeworkId,
  }) {
    return _repository.deleteHomework(classId: classId, homeworkId: homeworkId);
  }

  Future<void> toggleHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required bool isCompleted,
  }) {
    return _repository.toggleHomeworkCompletion(
      classId: classId,
      homeworkId: homeworkId,
      isCompleted: isCompleted,
    );
  }

  Future<void> toggleStudentHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required String studentUid,
    required bool isCompleted,
  }) {
    return _repository.toggleStudentHomeworkCompletion(
      classId: classId,
      homeworkId: homeworkId,
      studentUid: studentUid,
      isCompleted: isCompleted,
    );
  }

  Future<List<ClassFeedModel>> getFeeds(String classId) {
    return _repository.getFeeds(classId: classId);
  }

  Stream<List<ClassFeedModel>> streamFeeds(String classId) {
    return _repository.streamFeeds(classId: classId);
  }

  Future<void> addFeed({
    required String classId,
    required String title,
    required String content,
    required String teacherName,
    required String teacherBranch,
    String? attachmentImage,
    String? teacherUid,
  }) {
    final feed = ClassFeedModel(
      id: '',
      title: title.trim(),
      content: content.trim(),
      teacherName: teacherName.trim(),
      teacherBranch: teacherBranch.trim(),
      date: DateTime.now().toIso8601String().split('T').first,
      attachmentImage: attachmentImage,
      classId: classId,
      teacherUid: teacherUid,
      createdAt: DateTime.now(),
    );
    return _repository.addFeed(classId: classId, feed: feed);
  }

  Future<void> deleteFeed({
    required String classId,
    required String feedId,
  }) {
    return _repository.deleteFeed(classId: classId, feedId: feedId);
  }

  Future<List<ClassGalleryItemModel>> getGallery(String classId) {
    return _repository.getGallery(classId: classId);
  }

  Stream<List<ClassGalleryItemModel>> streamGallery(String classId) {
    return _repository.streamGallery(classId: classId);
  }

  Future<void> addGalleryItem({
    required String classId,
    required String imageUrl,
    required String teacherUid,
    required String teacherName,
    String? teacherBranch,
    String? caption,
  }) {
    final item = ClassGalleryItemModel(
      id: '',
      classId: classId,
      imageUrl: imageUrl,
      teacherUid: teacherUid,
      teacherName: teacherName,
      teacherBranch: teacherBranch,
      caption: caption,
      createdAt: DateTime.now(),
    );
    return _repository.addGalleryItem(classId: classId, item: item);
  }

  Future<void> deleteGalleryItem({
    required String classId,
    required String itemId,
  }) {
    return _repository.deleteGalleryItem(classId: classId, itemId: itemId);
  }

  Future<String> uploadGalleryImage({
    required String classId,
    required File imageFile,
  }) {
    return _repository.uploadGalleryImage(classId: classId, imageFile: imageFile);
  }

  Future<void> toggleGalleryItemLike({
    required String classId,
    required String itemId,
    required String userUid,
    required bool isLiked,
  }) {
    return _repository.toggleGalleryItemLike(
      classId: classId,
      itemId: itemId,
      userUid: userUid,
      isLiked: isLiked,
    );
  }

  Future<void> addGalleryComment({
    required String classId,
    required String itemId,
    required String authorName,
    required String content,
  }) {
    final comment = GalleryCommentModel(
      id: '',
      authorName: authorName.trim(),
      content: content.trim(),
      createdAt: DateTime.now(),
    );
    return _repository.addGalleryComment(
      classId: classId,
      itemId: itemId,
      comment: comment,
    );
  }

  Stream<List<GalleryCommentModel>> streamGalleryComments({
    required String classId,
    required String itemId,
  }) {
    return _repository.streamGalleryComments(classId: classId, itemId: itemId);
  }

  Future<void> addCourseToClass({
    required String classId,
    required String courseName,
  }) {
    return _repository.addCourseToClass(
      classId: classId,
      courseName: courseName,
    );
  }

  Future<ClassModel?> getClass(String classId) {
    return _repository.getClass(classId: classId);
  }

  Future<ClassModel?> getClassByInviteCode(String inviteCode) {
    return _repository.getClassByInviteCode(inviteCode);
  }

  Future<List<ClassModel>> getClassesForTeacher(String teacherUid) {
    return _repository.getClassesForTeacher(teacherUid: teacherUid);
  }

  Future<ClassModel> saveClass(ClassModel classModel) {
    return _repository.saveClass(classModel);
  }

  Future<void> addStudentToClass({
    required String classId,
    required String firstName,
    required String lastName,
    String? studentNo,
    String? schoolName,
  }) {
    final student = StudentModel(
      uid: '',
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      studentNo: studentNo?.trim(),
      schoolName: schoolName?.trim(),
      classId: classId,
      createdAt: DateTime.now(),
    );
    return _repository.addStudentToClass(classId: classId, student: student);
  }

  Future<List<StudentModel>> getStudentsForClass(String classId) {
    return _repository.getStudentsForClass(classId: classId);
  }

  Stream<List<StudentModel>> streamStudentsForClass(String classId) {
    return _repository.streamStudentsForClass(classId: classId);
  }

  Future<void> linkParentToStudent({
    required String parentUid,
    required String classId,
    required String studentUid,
  }) {
    return _repository.linkParentToStudent(
      parentUid: parentUid,
      classId: classId,
      studentUid: studentUid,
    );
  }
}
