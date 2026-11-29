import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/core/route/app_router.dart';
import 'package:lala/data/repositories/assignment_repository.dart';
import 'package:lala/data/repositories/attendance_repository.dart';
import 'package:lala/data/repositories/chat_repository.dart';
import 'package:lala/data/repositories/class_repository.dart';
import 'package:lala/data/repositories/course_catalog_repository.dart';
import 'package:lala/data/repositories/curriculum_repository.dart';
import 'package:lala/data/repositories/notification_repository.dart';
import 'package:lala/data/repositories/parent_auth_repository.dart';
import 'package:lala/data/repositories/profile_repository.dart';
import 'package:lala/data/repositories/schedule_repository.dart';
import 'package:lala/data/repositories/teacher_auth_repository.dart';
import 'package:lala/data/repositories/teacher_memory_graph_repository.dart';
import 'package:lala/data/services/assignment_service.dart';
import 'package:lala/data/services/attendance_service.dart';
import 'package:lala/data/services/chat_service.dart';
import 'package:lala/data/services/class_service.dart';
import 'package:lala/data/services/curriculum_service.dart';
import 'package:lala/data/services/local_notification_service.dart';
import 'package:lala/data/services/notification_service.dart';
import 'package:lala/data/services/parent_auth_service.dart';
import 'package:lala/data/services/profile_service.dart';
import 'package:lala/data/services/schedule_service.dart';
import 'package:lala/data/services/teacher_auth_service.dart';
import 'package:lala/data/services/deep_seek_ai_service.dart';
import 'package:lala/firebase_options.dart';
import 'package:lala/presentation/view_models/attendance_view_model.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/view_models/notification_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/view_models/parnet_auth_view_model.dart';
import 'package:lala/presentation/view_models/schedule_view_model.dart';
import 'package:lala/presentation/view_models/teacher_auth_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/view_models/teacher_ai_chat_view_model.dart';
import 'package:provider/provider.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (message.notification == null && message.data.isNotEmpty) {
    final data = message.data;
    final title = data['title']?.toString() ?? '';
    final body = data['body']?.toString() ?? '';
    if (title.isNotEmpty || body.isNotEmpty) {
      final local = LocalNotificationService();
      await local.showInstantNotification(
        AppNotificationModel(
          id: data['id']?.toString() ??
              message.messageId ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          recipientUid: data['recipientUid']?.toString() ?? '',
          recipientRole: NotificationRecipientRole.fromString(
            data['recipientRole']?.toString(),
          ),
          type: AppNotificationType.fromString(data['type']?.toString()),
          title: title.isNotEmpty ? title : 'Lala Bildirimi',
          body: body,
          classId: data['classId']?.toString(),
          studentId: data['studentId']?.toString(),
          targetEntityId: data['targetEntityId']?.toString(),
          createdAt: DateTime.now(),
        ),
      );
    }
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Notifications (Core Infrastructure)
        Provider<NotificationRepository>(
          create: (_) => FirebaseNotificationRepository(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<NotificationService>(
          create: (context) =>
              NotificationService(context.read<NotificationRepository>()),
        ),
        Provider<LocalNotificationGateway>(
          create: (_) => LocalNotificationService(),
        ),
        ChangeNotifierProvider<NotificationViewModel>(
          create: (context) => NotificationViewModel(
            notificationService: context.read<NotificationService>(),
            localNotificationService: context.read<LocalNotificationGateway>(),
          ),
        ),

        // Parent Auth
        Provider<ParentAuthRepository>(
          create: (_) => FirebaseParentAuthRepository(
            firebaseAuth: FirebaseAuth.instance,
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<ParentAuthService>(
          create: (context) =>
              ParentAuthService(context.read<ParentAuthRepository>()),
        ),
        ChangeNotifierProvider<ParentAuthViewModel>(
          create: (context) =>
              ParentAuthViewModel(context.read<ParentAuthService>()),
        ),

        // Teacher Auth
        Provider<TeacherAuthRepository>(
          create: (_) => FirebaseTeacherAuthRepository(
            firebaseAuth: FirebaseAuth.instance,
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<TeacherAuthService>(
          create: (context) =>
              TeacherAuthService(context.read<TeacherAuthRepository>()),
        ),
        ChangeNotifierProvider<TeacherAuthViewModel>(
          create: (context) =>
              TeacherAuthViewModel(context.read<TeacherAuthService>()),
        ),

        // Profile
        Provider<ProfileRepository>(
          create: (_) => FirebaseProfileRepository(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<ProfileService>(
          create: (context) =>
              ProfileService(context.read<ProfileRepository>()),
        ),
        ChangeNotifierProvider<TeacherProfileViewModel>(
          create: (context) =>
              TeacherProfileViewModel(context.read<ProfileService>()),
        ),

        // DeepSeek AI & Teacher Memory Graph
        Provider<TeacherMemoryGraphRepository>(
          create: (_) => FirebaseTeacherMemoryGraphRepository(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<DeepSeekAiService>(
          create: (context) => DeepSeekAiService(
            graphRepository: context.read<TeacherMemoryGraphRepository>(),
          ),
        ),
        ChangeNotifierProvider<TeacherAiChatViewModel>(
          create: (context) => TeacherAiChatViewModel(
            deepSeekService: context.read<DeepSeekAiService>(),
            graphRepository: context.read<TeacherMemoryGraphRepository>(),
          ),
        ),

        // Schedule
        Provider<ScheduleRepository>(
          create: (_) => FirebaseScheduleRepository(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<ScheduleService>(
          create: (context) =>
              ScheduleService(context.read<ScheduleRepository>()),
        ),
        ChangeNotifierProvider<ScheduleViewModel>(
          create: (context) =>
              ScheduleViewModel(context.read<ScheduleService>()),
        ),

        // Class
        Provider<ClassRepository>(
          create: (_) => FirebaseClassRepository(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<ClassService>(
          create: (context) => ClassService(context.read<ClassRepository>()),
        ),
        ChangeNotifierProvider<ClassViewModel>(
          create: (context) => ClassViewModel(
            context.read<ClassService>(),
            notificationService: context.read<NotificationService>(),
          ),
        ),
        ChangeNotifierProvider<ParentProfileViewModel>(
          create: (context) => ParentProfileViewModel(
            profileService: context.read<ProfileService>(),
            classService: context.read<ClassService>(),
          ),
        ),

        // Course Catalog, Assignments & Curriculum
        Provider<CourseCatalogRepository>(
          create: (_) => FirebaseCourseCatalogRepository(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<AssignmentRepository>(
          create: (_) => FirebaseAssignmentRepository(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<CurriculumRepository>(
          create: (_) => FirebaseCurriculumRepository(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<AssignmentService>(
          create: (context) => AssignmentService(
            assignmentRepository: context.read<AssignmentRepository>(),
            catalogRepository: context.read<CourseCatalogRepository>(),
          ),
        ),
        Provider<CurriculumService>(
          create: (context) => CurriculumService(
            curriculumRepository: context.read<CurriculumRepository>(),
            catalogRepository: context.read<CourseCatalogRepository>(),
          ),
        ),
        ChangeNotifierProvider<CurriculumViewModel>(
          create: (context) => CurriculumViewModel(
            assignmentService: context.read<AssignmentService>(),
            curriculumService: context.read<CurriculumService>(),
            notificationService: context.read<NotificationService>(),
          ),
        ),

        // Attendance
        Provider<AttendanceRepository>(
          create: (_) => FirebaseAttendanceRepository(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<AttendanceService>(
          create: (context) =>
              AttendanceService(context.read<AttendanceRepository>()),
        ),
        ChangeNotifierProvider<AttendanceViewModel>(
          create: (context) => AttendanceViewModel(
            context.read<AttendanceService>(),
            notificationService: context.read<NotificationService>(),
          ),
        ),

        // Chat
        Provider<ChatRepository>(
          create: (_) => FirebaseChatRepository(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider<ChatService>(
          create: (context) => ChatService(context.read<ChatRepository>()),
        ),
        ChangeNotifierProvider<ChatViewModel>(
          create: (context) {
            final notificationVm = context.read<NotificationViewModel>();
            return ChatViewModel(
              context.read<ChatService>(),
              notificationService: context.read<NotificationService>(),
              onIncomingChatActivity: notificationVm.handleIncomingChatActivity,
            );
          },
        ),
      ],
      child: MaterialApp.router(routerConfig: AppRouter.router),
    );
  }
}
