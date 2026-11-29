import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/presentation/features/parent/parent_home_view.dart';
import 'package:lala/presentation/features/parent/views/curriculum_roadmap_view.dart';
import 'package:lala/presentation/features/parent/views/parent_edit_profile_view.dart';
import 'package:lala/presentation/features/parent/views/student_detail_edit_view.dart';
import 'package:lala/presentation/features/teacher/teacher_home_view.dart';
import 'package:lala/presentation/features/teacher/views/teacher_ai_chat_view.dart';
import 'package:lala/presentation/features/teacher/views/teacher_create_announcement_view.dart';
import 'package:lala/presentation/features/teacher/views/teacher_create_homework_view.dart';
import 'package:lala/presentation/features/teacher/views/teacher_curriculum_roadmap_view.dart';
import 'package:lala/presentation/features/teacher/views/teacher_edit_profile_view.dart';
import 'package:lala/presentation/features/teacher/views/teacher_edit_schedule_view.dart';
import 'package:lala/presentation/features/teacher/views/teacher_homework_analytics_view.dart';
import 'package:lala/presentation/views/chose_account_type_view.dart';
import 'package:lala/presentation/views/login/parent_login_view.dart';
import 'package:lala/presentation/views/login/teacher_login_view.dart';
import 'package:lala/presentation/views/notification_view.dart';
import 'package:lala/presentation/views/register/parent_register_view.dart';
import 'package:lala/presentation/views/register/teacher_register_view.dart';
import 'package:lala/presentation/views/splash_view.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/splash_view',
    routes: [
      GoRoute(
        path: '/splash_view',
        name: 'splash',
        builder: (context, state) => const SplashView(),
      ),

      GoRoute(
        path: '/chose_account_type_view',
        name: 'chose_account_type_view',
        builder: (context, state) => const ChoseAccountTypeView(),
      ),

      //Veli akışının olduğu yol.
      GoRoute(
        path: '/chose_account_type_view/parent_login_view',
        name: 'parent_login_view',
        builder: (context, state) => const ParentLoginView(),
      ),

      GoRoute(
        path: '/chose_account_type_view/parent_login_view/parent_register_view',
        name: 'parent_register_view',
        builder: (context, state) => const ParentRegisterView(),
      ),

      //Öğretmen akışının olduğu yol.
      GoRoute(
        path: '/chose_account_type_view/teacher_login_view',
        name: 'teacher_login_view',
        builder: (context, state) => const TeacherLoginView(),
      ),

      GoRoute(
        path:
            '/chose_account_type_view/parent_login_view/teacher_register_view',
        name: 'teacher_register_view',
        builder: (context, state) => const TeacherRegisterView(),
      ),

      GoRoute(
        path: '/parent_home',
        name: 'parent_home',
        builder: (context, state) => const ParentHomeView(),
      ),

      GoRoute(
        path: '/teacher_home',
        name: 'teacher_home',
        builder: (context, state) => const TeacherHomeView(),
      ),

      GoRoute(
        path: '/notification_view',
        name: 'notification_view',
        builder: (context, state) => const NotificationView(),
      ),

      GoRoute(
        path: '/teacher_edit_schedule',
        name: 'teacher_edit_schedule',
        builder: (context, state) => const TeacherEditScheduleView(),
      ),
      GoRoute(
        path: '/teacher_edit_schedule_view',
        name: 'teacher_edit_schedule_view',
        builder: (context, state) => const TeacherEditScheduleView(),
      ),
      GoRoute(
        path: '/teacher_create_announcement',
        name: 'teacher_create_announcement',
        builder: (context, state) => TeacherCreateAnnouncementView(
          existingFeed: state.extra as ClassFeedModel?,
        ),
      ),
      GoRoute(
        path: '/teacher_create_homework',
        name: 'teacher_create_homework',
        builder: (context, state) => TeacherCreateHomeworkView(
          existingHomework: state.extra as ClassHomeworkModel?,
        ),
      ),
      GoRoute(
        path: '/teacher_homework_analytics',
        name: 'teacher_homework_analytics',
        builder: (context, state) => TeacherHomeworkAnalyticsView(
          homework: state.extra as ClassHomeworkModel,
        ),
      ),
      GoRoute(
        path: '/teacher_edit_profile',
        name: 'teacher_edit_profile',
        builder: (context, state) => const TeacherEditProfileView(),
      ),
      GoRoute(
        path: '/teacher_edit_profile_view',
        name: 'teacher_edit_profile_view',
        builder: (context, state) => const TeacherEditProfileView(),
      ),
      GoRoute(
        path: '/teacher_ai_chat',
        name: 'teacher_ai_chat',
        builder: (context, state) => const TeacherAiChatView(),
      ),
      GoRoute(
        path: '/parent_edit_profile',
        name: 'parent_edit_profile',
        builder: (context, state) => const ParentEditProfileView(),
      ),
      GoRoute(
        path: '/parent_edit_profile_view',
        name: 'parent_edit_profile_view',
        builder: (context, state) => const ParentEditProfileView(),
      ),
      GoRoute(
        path: '/student_detail_edit',
        name: 'student_detail_edit',
        builder: (context, state) => StudentDetailEditView(
          student: state.extra as StudentModel,
        ),
      ),
      GoRoute(
        path: '/curriculum_roadmap',
        name: 'curriculum_roadmap',
        builder: (context, state) => const CurriculumRoadmapView(),
      ),
      GoRoute(
        path: '/curriculum_roadmap_view',
        name: 'curriculum_roadmap_view',
        builder: (context, state) => const CurriculumRoadmapView(),
      ),
      GoRoute(
        path: '/teacher_curriculum_roadmap',
        name: 'teacher_curriculum_roadmap',
        builder: (context, state) => const TeacherCurriculumRoadmapView(),
      ),
      GoRoute(
        path: '/teacher_curriculum_roadmap_view',
        name: 'teacher_curriculum_roadmap_view',
        builder: (context, state) => const TeacherCurriculumRoadmapView(),
      ),
    ],
  );
}
