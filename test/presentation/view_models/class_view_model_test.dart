import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_gallery_item_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/data/repositories/class_repository.dart';
import 'package:lala/data/services/class_service.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';

class MockClassRepository implements ClassRepository {
  final List<ClassHomeworkModel> _homeworks = [];
  final List<ClassFeedModel> _feeds = [];
  final List<ClassGalleryItemModel> _gallery = [];
  final _homeworksStreamController =
      StreamController<List<ClassHomeworkModel>>.broadcast();
  final _feedsStreamController =
      StreamController<List<ClassFeedModel>>.broadcast();
  final _galleryStreamController =
      StreamController<List<ClassGalleryItemModel>>.broadcast();

  @override
  Future<void> addHomework({
    required String classId,
    required ClassHomeworkModel homework,
  }) async {
    final saved = homework.id.isNotEmpty
        ? homework
        : homework.copyWith(id: 'hw-${_homeworks.length + 1}');
    _homeworks.add(saved);
    _homeworksStreamController.add(List.from(_homeworks));
  }

  @override
  Future<void> deleteHomework({
    required String classId,
    required String homeworkId,
  }) async {
    _homeworks.removeWhere((h) => h.id == homeworkId);
    _homeworksStreamController.add(List.from(_homeworks));
  }

  @override
  Future<List<ClassHomeworkModel>> getHomeworks({
    required String classId,
  }) async {
    return _homeworks;
  }

  @override
  Stream<List<ClassHomeworkModel>> streamHomeworks({
    required String classId,
  }) {
    return _homeworksStreamController.stream;
  }

  @override
  Future<void> toggleHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required bool isCompleted,
  }) async {
    final index = _homeworks.indexWhere((h) => h.id == homeworkId);
    if (index != -1) {
      _homeworks[index] = _homeworks[index].copyWith(isCompleted: isCompleted);
      _homeworksStreamController.add(List.from(_homeworks));
    }
  }

  @override
  Future<void> toggleStudentHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required String studentUid,
    required bool isCompleted,
  }) async {
    final index = _homeworks.indexWhere((h) => h.id == homeworkId);
    if (index != -1) {
      final current = Set<String>.from(_homeworks[index].completedStudentUids);
      if (isCompleted) {
        current.add(studentUid);
      } else {
        current.remove(studentUid);
      }
      _homeworks[index] = _homeworks[index].copyWith(
        completedStudentUids: current.toList(),
      );
      _homeworksStreamController.add(List.from(_homeworks));
    }
  }

  @override
  Future<void> updateHomework({
    required String classId,
    required ClassHomeworkModel homework,
  }) async {
    final index = _homeworks.indexWhere((h) => h.id == homework.id);
    if (index != -1) {
      _homeworks[index] = homework;
      _homeworksStreamController.add(List.from(_homeworks));
    }
  }

  @override
  Future<void> addFeed({
    required String classId,
    required ClassFeedModel feed,
  }) async {
    _feeds.add(feed);
    _feedsStreamController.add(List.from(_feeds));
  }

  @override
  Future<void> deleteFeed({
    required String classId,
    required String feedId,
  }) async {
    _feeds.removeWhere((f) => f.id == feedId);
    _feedsStreamController.add(List.from(_feeds));
  }

  @override
  Future<List<ClassFeedModel>> getFeeds({required String classId}) async {
    return _feeds;
  }

  @override
  Stream<List<ClassFeedModel>> streamFeeds({required String classId}) {
    return _feedsStreamController.stream;
  }

  @override
  Future<ClassModel?> getClass({required String classId}) async {
    return null;
  }

  @override
  Future<List<ClassModel>> getClassesForTeacher({
    required String teacherUid,
  }) async {
    return const [];
  }

  @override
  Future<ClassModel> saveClass(ClassModel classModel) async => classModel;

  @override
  Future<List<ClassGalleryItemModel>> getGallery({
    required String classId,
  }) async {
    return _gallery;
  }

  @override
  Stream<List<ClassGalleryItemModel>> streamGallery({
    required String classId,
  }) {
    return _galleryStreamController.stream;
  }

  @override
  Future<void> addGalleryItem({
    required String classId,
    required ClassGalleryItemModel item,
  }) async {
    _gallery.add(item);
    _galleryStreamController.add(List.from(_gallery));
  }

  @override
  Future<void> deleteGalleryItem({
    required String classId,
    required String itemId,
  }) async {
    _gallery.removeWhere((g) => g.id == itemId);
    _galleryStreamController.add(List.from(_gallery));
  }

  @override
  Future<String> uploadGalleryImage({
    required String classId,
    required File imageFile,
  }) async =>
      'https://mock.storage.com/image.jpg';

  @override
  Future<void> toggleGalleryItemLike({
    required String classId,
    required String itemId,
    required String userUid,
    required bool isLiked,
  }) async {}

  @override
  Future<void> addGalleryComment({
    required String classId,
    required String itemId,
    required GalleryCommentModel comment,
  }) async {}

  @override
  Stream<List<GalleryCommentModel>> streamGalleryComments({
    required String classId,
    required String itemId,
  }) =>
      Stream.value(const []);

  @override
  Future<void> addCourseToClass({
    required String classId,
    required String courseName,
  }) async {}

  @override
  Future<ClassModel?> getClassByInviteCode(String inviteCode) async => null;

  @override
  Future<void> addStudentToClass({
    required String classId,
    required StudentModel student,
  }) async {}

  @override
  Future<List<StudentModel>> getStudentsForClass({
    required String classId,
  }) async =>
      const [];

  @override
  Stream<List<StudentModel>> streamStudentsForClass({
    required String classId,
  }) =>
      Stream.value(const []);

  @override
  Future<void> linkParentToStudent({
    required String parentUid,
    required String classId,
    required String studentUid,
  }) async {}
}

void main() {
  group('ClassViewModel', () {
    late MockClassRepository repository;
    late ClassService service;
    late ClassViewModel viewModel;

    setUp(() {
      repository = MockClassRepository();
      service = ClassService(repository);
      viewModel = ClassViewModel(service);
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('initial state has empty homeworks and feeds', () {
      expect(viewModel.state.homeworks, isEmpty);
      expect(viewModel.state.feeds, isEmpty);
      expect(viewModel.state.selectedClassId, isNull);
    });

    test('selectClass sets selectedClassId and receives updates', () async {
      viewModel.selectClass('4-A');
      expect(viewModel.state.selectedClassId, '4-A');

      final success = await viewModel.addHomework(
        classId: '4-A',
        courseName: 'Matematik',
        description: 'Alıştırma 1',
        dueDate: 'Yarın',
      );

      expect(success, isTrue);
    });

    test('toggleStudentHomeworkCompletion updates per-student completion',
        () async {
      viewModel.selectClass('4-A');
      await viewModel.addHomework(
        classId: '4-A',
        courseName: 'Türkçe',
        description: 'Okuma etkinliği',
        dueDate: 'Cuma',
      );
      await Future<void>.delayed(Duration.zero);

      final hwId = viewModel.state.homeworks.first.id;
      final marked = await viewModel.toggleStudentHomeworkCompletion(
        classId: '4-A',
        homeworkId: hwId,
        studentUid: 'student-1',
        isCompleted: true,
      );
      await Future<void>.delayed(Duration.zero);

      expect(marked, isTrue);
      expect(
        viewModel.state.homeworks.first.isCompletedFor('student-1'),
        isTrue,
      );
      expect(
        viewModel.state.homeworks.first.isCompletedFor('student-2'),
        isFalse,
      );
    });
  });
}
