import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_gallery_item_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/parent_model.dart';
import 'package:lala/core/models/parent_preference_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/core/models/teacher_preference_model.dart';
import 'package:lala/data/repositories/class_repository.dart';
import 'package:lala/data/repositories/profile_repository.dart';
import 'package:lala/data/services/class_service.dart';
import 'package:lala/data/services/profile_service.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';

class FakeProfileRepository implements ProfileRepository {
  ParentModel? parent;
  ParentPreferenceModel preferences = const ParentPreferenceModel();
  final Map<String, StudentModel> studentsById = {};
  final _parentController = StreamController<ParentModel?>.broadcast();

  void emitParent(ParentModel? next) {
    parent = next;
    _parentController.add(next);
  }

  @override
  Future<ParentModel?> getParentProfile(String uid) async => parent;

  @override
  Stream<ParentModel?> streamParentProfile(String uid) =>
      _parentController.stream;

  @override
  Future<void> updateParentProfile(ParentModel updated) async {
    emitParent(updated);
  }

  @override
  Future<String> uploadParentAvatar({
    required String parentUid,
    required File imageFile,
  }) async =>
      'https://storage.example.com/parents/$parentUid/avatar.jpg';

  @override
  Future<TeacherModel?> getTeacherProfile(String uid) async => null;

  @override
  Stream<TeacherModel?> streamTeacherProfile(String uid) => Stream.value(null);

  @override
  Future<void> updateTeacherProfile(TeacherModel teacher) async {}

  @override
  Future<ParentPreferenceModel> getParentPreferences(String parentUid) async =>
      preferences;

  @override
  Future<void> saveParentPreferences(
    String parentUid,
    ParentPreferenceModel updated,
  ) async {
    preferences = updated;
  }

  @override
  Future<TeacherPreferenceModel> getTeacherPreferences(
    String teacherUid,
  ) async =>
      const TeacherPreferenceModel();

  @override
  Future<void> saveTeacherPreferences(
    String teacherUid,
    TeacherPreferenceModel updated,
  ) async {}

  @override
  Future<List<StudentModel>> getStudentsForParent(
    List<String> childUids,
  ) async =>
      childUids
          .where(studentsById.containsKey)
          .map((id) => studentsById[id]!)
          .toList();

  @override
  Future<List<StudentModel>> resolveChildrenForParent(ParentModel p) async =>
      getStudentsForParent(p.childUids);

  @override
  Future<List<StudentModel>> getStudentsByClass(String classId) async =>
      const [];

  @override
  Future<StudentModel?> getStudent(String studentId) async =>
      studentsById[studentId];

  @override
  Future<void> saveStudent(StudentModel student) async {
    studentsById[student.uid] = student;
  }
}

class FakeClassRepository implements ClassRepository {
  final Map<String, ClassModel> classesById = {};

  @override
  Future<ClassModel?> getClass({required String classId}) async =>
      classesById[classId];

  @override
  Future<void> addCourseToClass({
    required String classId,
    required String courseName,
  }) async {}

  @override
  Future<void> addFeed({
    required String classId,
    required ClassFeedModel feed,
  }) async {}

  @override
  Future<void> addGalleryComment({
    required String classId,
    required String itemId,
    required GalleryCommentModel comment,
  }) async {}

  @override
  Future<void> addGalleryItem({
    required String classId,
    required ClassGalleryItemModel item,
  }) async {}

  @override
  Future<void> addHomework({
    required String classId,
    required ClassHomeworkModel homework,
  }) async {}

  @override
  Future<void> addStudentToClass({
    required String classId,
    required StudentModel student,
  }) async {}

  @override
  Future<void> deleteFeed({
    required String classId,
    required String feedId,
  }) async {}

  @override
  Future<void> deleteGalleryItem({
    required String classId,
    required String itemId,
  }) async {}

  @override
  Future<void> deleteHomework({
    required String classId,
    required String homeworkId,
  }) async {}

  @override
  Future<ClassModel?> getClassByInviteCode(String inviteCode) async => null;

  @override
  Future<List<ClassModel>> getClassesForTeacher({
    required String teacherUid,
  }) async =>
      const [];

  @override
  Future<List<ClassFeedModel>> getFeeds({required String classId}) async =>
      const [];

  @override
  Future<List<ClassGalleryItemModel>> getGallery({
    required String classId,
  }) async =>
      const [];

  @override
  Future<List<ClassHomeworkModel>> getHomeworks({
    required String classId,
  }) async =>
      const [];

  @override
  Future<List<StudentModel>> getStudentsForClass({
    required String classId,
  }) async =>
      const [];

  @override
  Future<void> linkParentToStudent({
    required String parentUid,
    required String classId,
    required String studentUid,
  }) async {}

  @override
  Future<ClassModel> saveClass(ClassModel classModel) async => classModel;

  @override
  Stream<List<ClassFeedModel>> streamFeeds({required String classId}) =>
      Stream.value(const []);

  @override
  Stream<List<ClassGalleryItemModel>> streamGallery({
    required String classId,
  }) =>
      Stream.value(const []);

  @override
  Stream<List<GalleryCommentModel>> streamGalleryComments({
    required String classId,
    required String itemId,
  }) =>
      Stream.value(const []);

  @override
  Stream<List<ClassHomeworkModel>> streamHomeworks({required String classId}) =>
      Stream.value(const []);

  @override
  Stream<List<StudentModel>> streamStudentsForClass({
    required String classId,
  }) =>
      Stream.value(const []);

  @override
  Future<void> toggleGalleryItemLike({
    required String classId,
    required String itemId,
    required String userUid,
    required bool isLiked,
  }) async {}

  @override
  Future<void> toggleHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required bool isCompleted,
  }) async {}

  @override
  Future<void> toggleStudentHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required String studentUid,
    required bool isCompleted,
  }) async {}

  @override
  Future<void> updateHomework({
    required String classId,
    required ClassHomeworkModel homework,
  }) async {}

  @override
  Future<String> uploadGalleryImage({
    required String classId,
    required File imageFile,
  }) async =>
      '';
}

void main() {
  group('ParentProfileViewModel', () {
    late FakeProfileRepository profileRepo;
    late FakeClassRepository classRepo;
    late ParentProfileViewModel viewModel;

    setUp(() {
      profileRepo = FakeProfileRepository();
      classRepo = FakeClassRepository();

      classRepo.classesById['4a-id'] = const ClassModel(
        id: '4a-id',
        name: '4-A Sınıfı',
        grade: '4. Sınıf',
        gradeLevel: 4,
        branchLetter: 'A',
        inviteCode: '4A-1234',
      );
      classRepo.classesById['2b-id'] = const ClassModel(
        id: '2b-id',
        name: '2-B Sınıfı',
        grade: '2. Sınıf',
        gradeLevel: 2,
        branchLetter: 'B',
        inviteCode: '2B-5678',
      );

      profileRepo.studentsById['s1'] = StudentModel(
        uid: 's1',
        firstName: 'Zeynep',
        lastName: 'Kaya',
        classId: '4a-id',
        className: '4-A Sınıfı',
        createdAt: DateTime.utc(2026, 11, 20),
      );
      profileRepo.studentsById['s2'] = StudentModel(
        uid: 's2',
        firstName: 'Ahmet',
        lastName: 'Kaya',
        classId: '2b-id',
        className: '2-B Sınıfı',
        createdAt: DateTime.utc(2026, 11, 20),
      );

      viewModel = ParentProfileViewModel(
        profileService: ProfileService(profileRepo),
        classService: ClassService(classRepo),
      );
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('resolves children and classes when parent profile streams', () async {
      viewModel.initialize('p1');
      profileRepo.emitParent(
        ParentModel(
          uid: 'p1',
          firstName: 'Selin',
          lastName: 'Kaya',
          email: 'selin@example.com',
          childUids: const ['s1', 's2'],
          childClassMap: const {'s1': '4a-id', 's2': '2b-id'},
          createdAt: DateTime.utc(2026, 11, 20),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(viewModel.state.displayName, 'Selin Kaya');
      expect(viewModel.state.children.length, 2);
      expect(viewModel.state.selectedStudent?.uid, 's1');
      expect(viewModel.state.selectedClassId, '4a-id');
      expect(viewModel.state.selectedClass?.inviteCode, '4A-1234');

      viewModel.selectStudent(1);
      expect(viewModel.state.selectedStudent?.uid, 's2');
      expect(viewModel.state.selectedClassId, '2b-id');
    });

    test('persists notification preferences and updates tab index', () async {
      viewModel.initialize('p1');
      profileRepo.emitParent(
        ParentModel(
          uid: 'p1',
          firstName: 'Selin',
          lastName: 'Kaya',
          email: 'selin@example.com',
          createdAt: DateTime.utc(2026, 11, 20),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final saved = await viewModel.updatePreferences(
        viewModel.state.preferences.copyWith(quietHoursEnabled: false),
      );
      expect(saved, isTrue);
      expect(viewModel.state.preferences.quietHoursEnabled, isFalse);
      expect(profileRepo.preferences.quietHoursEnabled, isFalse);

      viewModel.setTabIndex(2);
      expect(viewModel.state.currentTabIndex, 2);
    });
  });
}
