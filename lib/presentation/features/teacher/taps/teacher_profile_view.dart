import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';

class TeacherProfileView extends StatelessWidget {
  const TeacherProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Profil',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Sora',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: const Center(
        child: Text(
          'Öğretmen Profil Ekranı',
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }
}
