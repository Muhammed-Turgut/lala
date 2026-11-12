import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/presentation/views/home/home_view.dart';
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
          path: '/home_view',
          name: 'home_view',
          builder: (context, state) => const HomeView(),
        )


      ]);

}