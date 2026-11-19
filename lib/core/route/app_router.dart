import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/presentation/views/chose_account_type_view.dart';
import 'package:lala/presentation/views/home/home_view.dart';
import 'package:lala/presentation/views/login/parent_login_view.dart';
import 'package:lala/presentation/views/login/teacher_login_view.dart';
import 'package:lala/presentation/views/register/parent_register_view.dart';
import 'package:lala/presentation/views/register/teacher_register_view.dart';
import 'package:lala/presentation/views/splash_view.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();


  static final GoRouter router = GoRouter(
      navigatorKey:navigatorKey,
      initialLocation:'/splash_view',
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
          builder: (context, state) =>  ParentRegisterView(),
        ),

        //Öğretmen akışının olduğu yol.
        GoRoute(
          path: '/chose_account_type_view/teacher_login_view',
          name: 'teacher_login_view',
          builder: (context, state) => const TeacherLoginView(),
        ),

        GoRoute(
          path: '/chose_account_type_view/parent_login_view/teacher_register_view',
          name: 'teacher_register_view',
          builder: (context, state) =>  TeacherRegisterView(),
        ),

        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) =>  HomeView(),
        ),




      ]);

}