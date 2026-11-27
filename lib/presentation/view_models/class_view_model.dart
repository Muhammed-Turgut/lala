import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_gallery_item_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/data/services/class_service.dart';
import 'package:lala/data/services/notification_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

class ClassState extends BaseState {
  const ClassState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.classes = const [],
    this.homeworks = const [],
    this.feeds = const [],
    this.gallery = const [],
    this.students = const [],
    this.selectedClassId,
  });

  final List<ClassModel> classes;
  final List<ClassHomeworkModel> homeworks;
  final List<ClassFeedModel> feeds;
  final List<ClassGalleryItemModel> gallery;
  final List<StudentModel> students;
  final String? selectedClassId;

  @override
  ClassState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
    List<ClassModel>? classes,
    List<ClassHomeworkModel>? homeworks,
    List<ClassFeedModel>? feeds,
    List<ClassGalleryItemModel>? gallery,
    List<StudentModel>? students,
    String? selectedClassId,
  }) {
    return ClassState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      error: clearError ? null : error ?? this.error,
      classes: classes ?? this.classes,
      homeworks: homeworks ?? this.homeworks,
      feeds: feeds ?? this.feeds,
      gallery: gallery ?? this.gallery,
      students: students ?? this.students,
      selectedClassId: selectedClassId ?? this.selectedClassId,
    );
  }
}

class ClassViewModel extends BaseViewModel<ClassState> {
  ClassViewModel(
    this._service, {
    this._notificationService,
  }) : super(const ClassState());

  final ClassService _service;
  final NotificationService? _notificationService;
  StreamSubscription<List<ClassHomeworkModel>>? _homeworksSub;
  StreamSubscription<List<ClassFeedModel>>? _feedsSub;
  StreamSubscription<List<ClassGalleryItemModel>>? _gallerySub;
  StreamSubscription<List<StudentModel>>? _studentsSub;

  void selectClass(String classId) {
    if (state.selectedClassId == classId &&
        _homeworksSub != null &&
        _feedsSub != null &&
        _gallerySub != null) {
      return;
    }
    state = state.copyWith(selectedClassId: classId);
    listenToClass(classId);
  }

  void listenToClass(String classId) {
    _homeworksSub?.cancel();
    _feedsSub?.cancel();
    _gallerySub?.cancel();
    _studentsSub?.cancel();

    setLoading(true);
    _homeworksSub = _service.streamHomeworks(classId).listen(
      (homeworks) {
        state = state.copyWith(
          homeworks: homeworks,
          isLoading: false,
          clearError: true,
          clearErrorMessage: true,
        );
      },
      onError: (e) {
        _homeworksSub = null;
        handleError(e);
      },
    );

    _feedsSub = _service.streamFeeds(classId).listen(
      (feeds) {
        state = state.copyWith(
          feeds: feeds,
          isLoading: false,
          clearError: true,
          clearErrorMessage: true,
        );
      },
      onError: (e) {
        _feedsSub = null;
        handleError(e);
      },
    );

    _gallerySub = _service.streamGallery(classId).listen(
      (gallery) {
        state = state.copyWith(
          gallery: gallery,
          isLoading: false,
          clearError: true,
          clearErrorMessage: true,
        );
      },
      onError: (e) {
        _gallerySub = null;
        handleError(e);
      },
    );

    _studentsSub = _service.streamStudentsForClass(classId).listen(
      (students) {
        state = state.copyWith(
          students: students,
          isLoading: false,
          clearError: true,
          clearErrorMessage: true,
        );
      },
      onError: (e) {
        _studentsSub = null;
        handleError(e);
      },
    );
  }

  Future<void> loadTeacherClasses(String teacherUid) async {
    final classes = await executeWithErrorHandling(
      () => _service.getClassesForTeacher(teacherUid),
    );
    if (classes != null) {
      state = state.copyWith(classes: classes);
      if (classes.isNotEmpty && state.selectedClassId == null) {
        selectClass(classes.first.id);
      }
    }
  }

  Future<bool> addHomework({
    required String classId,
    required String courseName,
    required String description,
    required String dueDate,
    String? teacherUid,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.addHomework(
        classId: classId,
        courseName: courseName,
        description: description,
        dueDate: dueDate,
        teacherUid: teacherUid,
      );
      await _notificationService?.sendToClassParents(
        classId: classId,
        type: AppNotificationType.homeworkAssigned,
        title: 'Yeni $courseName Ödevi',
        body: '$description · Son Teslim: $dueDate',
        senderUid: teacherUid,
      );
      return true;
    });
    return result ?? false;
  }

  Future<bool> updateHomework({
    required String classId,
    required ClassHomeworkModel homework,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.updateHomework(classId: classId, homework: homework);
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteHomework({
    required String classId,
    required String homeworkId,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.deleteHomework(classId: classId, homeworkId: homeworkId);
      return true;
    });
    return result ?? false;
  }

  Future<bool> toggleHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required bool isCompleted,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.toggleHomeworkCompletion(
        classId: classId,
        homeworkId: homeworkId,
        isCompleted: isCompleted,
      );
      return true;
    });
    return result ?? false;
  }

  Future<bool> toggleStudentHomeworkCompletion({
    required String classId,
    required String homeworkId,
    required String studentUid,
    required bool isCompleted,
    String? studentName,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.toggleStudentHomeworkCompletion(
        classId: classId,
        homeworkId: homeworkId,
        studentUid: studentUid,
        isCompleted: isCompleted,
      );

      if (isCompleted && _notificationService != null) {
        ClassHomeworkModel? targetHw;
        for (final hw in state.homeworks) {
          if (hw.id == homeworkId) {
            targetHw = hw;
            break;
          }
        }
        final teacherUid = targetHw?.teacherUid;
        if (targetHw != null && teacherUid != null && teacherUid.isNotEmpty) {
          final cleanStudent = (studentName != null && studentName.isNotEmpty)
              ? studentName
              : 'Öğrenci';
          await _notificationService.sendNotification(
            AppNotificationModel(
              id: '',
              recipientUid: teacherUid,
              recipientRole: NotificationRecipientRole.teacher,
              type: AppNotificationType.homeworkCompleted,
              title: '$cleanStudent Ödevini Tamamladı',
              body: '${targetHw.courseName}: ${targetHw.description}',
              classId: classId,
              studentId: studentUid,
              studentName: cleanStudent,
              targetEntityId: homeworkId,
              createdAt: DateTime.now(),
            ),
          );
        }
      }
      return true;
    });
    return result ?? false;
  }

  Future<bool> addFeed({
    required String classId,
    required String title,
    required String content,
    required String teacherName,
    required String teacherBranch,
    String? attachmentImage,
    String? teacherUid,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.addFeed(
        classId: classId,
        title: title,
        content: content,
        teacherName: teacherName,
        teacherBranch: teacherBranch,
        attachmentImage: attachmentImage,
        teacherUid: teacherUid,
      );
      await _notificationService?.sendToClassParents(
        classId: classId,
        type: AppNotificationType.announcement,
        title: 'Yeni Duyuru: ${title.trim()}',
        body: content.trim(),
        senderUid: teacherUid,
        senderName: teacherName,
      );
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteFeed({
    required String classId,
    required String feedId,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.deleteFeed(classId: classId, feedId: feedId);
      return true;
    });
    return result ?? false;
  }

  Future<bool> addGalleryItem({
    required String classId,
    required String imageUrl,
    required String teacherUid,
    required String teacherName,
    String? teacherBranch,
    String? caption,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.addGalleryItem(
        classId: classId,
        imageUrl: imageUrl,
        teacherUid: teacherUid,
        teacherName: teacherName,
        teacherBranch: teacherBranch,
        caption: caption,
      );
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteGalleryItem({
    required String classId,
    required String itemId,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.deleteGalleryItem(classId: classId, itemId: itemId);
      return true;
    });
    return result ?? false;
  }

  Future<bool> uploadAndAddGalleryItem({
    required String classId,
    required File imageFile,
    required String teacherUid,
    required String teacherName,
    String? teacherBranch,
    String? caption,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      final downloadUrl = await _service.uploadGalleryImage(
        classId: classId,
        imageFile: imageFile,
      );
      await _service.addGalleryItem(
        classId: classId,
        imageUrl: downloadUrl,
        teacherUid: teacherUid,
        teacherName: teacherName,
        teacherBranch: teacherBranch,
        caption: caption,
      );
      return true;
    });
    return result ?? false;
  }

  Future<bool> toggleGalleryItemLike({
    required String classId,
    required String itemId,
    required String userUid,
    required bool isLiked,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.toggleGalleryItemLike(
        classId: classId,
        itemId: itemId,
        userUid: userUid,
        isLiked: isLiked,
      );
      return true;
    });
    return result ?? false;
  }

  Future<bool> addGalleryComment({
    required String classId,
    required String itemId,
    required String authorName,
    required String content,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.addGalleryComment(
        classId: classId,
        itemId: itemId,
        authorName: authorName,
        content: content,
      );
      return true;
    });
    return result ?? false;
  }

  Stream<List<GalleryCommentModel>> streamGalleryComments({
    required String classId,
    required String itemId,
  }) {
    return _service.streamGalleryComments(classId: classId, itemId: itemId);
  }

  String _generateInviteCode(String grade, String name) {
    final cleanName = name.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    final prefix = cleanName.length >= 2 ? cleanName.substring(0, 2) : 'CL';
    final randomNum = Random().nextInt(9000) + 1000;
    return '$prefix-$randomNum';
  }

  Future<ClassModel?> createClass({
    required String name,
    required String grade,
    required String teacherUid,
    int gradeLevel = 4,
    String branchLetter = 'A',
    List<String> courses = const [],
    String? schoolName,
  }) async {
    final inviteCode = _generateInviteCode(grade, name);
    final cleanId = name
        .replaceAll('/', '-')
        .replaceAll('\\', '-')
        .replaceAll(' ', '-')
        .toLowerCase();
    final id = '$cleanId-${Random().nextInt(9999)}';
    final newClass = ClassModel(
      id: id,
      name: name.trim(),
      grade: grade.trim(),
      gradeLevel: gradeLevel,
      branchLetter: branchLetter,
      courses: courses,
      schoolName: schoolName?.trim(),
      inviteCode: inviteCode,
      classTeacherUid: teacherUid,
      teacherUids: [teacherUid],
      studentUids: const [],
      studentCount: 0,
    );

    ClassModel? savedClass;
    final success = await executeWithErrorHandling<bool>(() async {
      savedClass = await _service.saveClass(newClass);
      return true;
    });

    if (success == true && savedClass != null) {
      await loadTeacherClasses(teacherUid);
      selectClass(savedClass!.id);
      return savedClass;
    }
    return null;
  }

  Future<bool> addStudentToClass({
    required String classId,
    required String firstName,
    required String lastName,
    String? studentNo,
    String? schoolName,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.addStudentToClass(
        classId: classId,
        firstName: firstName,
        lastName: lastName,
        studentNo: studentNo,
        schoolName: schoolName,
      );
      return true;
    });
    return result ?? false;
  }

  Future<List<StudentModel>> getStudentsForClass(String classId) async {
    final result = await executeWithErrorHandling<List<StudentModel>>(
      () => _service.getStudentsForClass(classId),
    );
    return result ?? const [];
  }

  Stream<List<StudentModel>> streamStudentsForClass(String classId) {
    return _service.streamStudentsForClass(classId);
  }

  Future<ClassModel?> getClassByInviteCode(String inviteCode) async {
    return executeWithErrorHandling<ClassModel?>(
      () => _service.getClassByInviteCode(inviteCode),
    );
  }

  Future<bool> linkParentToStudent({
    required String parentUid,
    required String classId,
    required String studentUid,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.linkParentToStudent(
        parentUid: parentUid,
        classId: classId,
        studentUid: studentUid,
      );
      return true;
    });
    return result ?? false;
  }

  Future<bool> addCourseToClass({
    required String classId,
    required String courseName,
  }) async {
    final result = await executeWithErrorHandling<bool>(() async {
      await _service.addCourseToClass(
        classId: classId,
        courseName: courseName,
      );
      return true;
    });
    return result ?? false;
  }

  void reset() {
    _homeworksSub?.cancel();
    _feedsSub?.cancel();
    _gallerySub?.cancel();
    _studentsSub?.cancel();
    _homeworksSub = null;
    _feedsSub = null;
    _gallerySub = null;
    _studentsSub = null;
    state = const ClassState();
  }

  @override
  void dispose() {
    _homeworksSub?.cancel();
    _feedsSub?.cancel();
    _gallerySub?.cancel();
    _studentsSub?.cancel();
    super.dispose();
  }
}
