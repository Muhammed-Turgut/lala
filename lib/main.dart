import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:lala/data/repositories/parent_auth_repository.dart';
import 'package:lala/data/repositories/teacher_auth_repository.dart';
import 'package:lala/data/services/parent_auth_service.dart';
import 'package:lala/data/services/teacher_auth_service.dart';
import 'package:lala/core/route/app_router.dart';
import 'package:lala/firebase_options.dart';
import 'package:lala/presentation/view_models/parnet_auth_view_model.dart';
import 'package:lala/presentation/view_models/teacher_auth_view_model.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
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
      ],
      child: MaterialApp.router(routerConfig: AppRouter.router),
    );
  }
}
