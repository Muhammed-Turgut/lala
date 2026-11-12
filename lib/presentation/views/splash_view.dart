import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {

  @override
  void initState() {
    super.initState();

    _transitionRoute();

  }

  void _transitionRoute() async{
    Timer(const Duration(seconds: 3), () {
      if (mounted) context.go("/home_view");
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
          top: true,
          bottom: true,
          child: _buildBody()),
    );
  }

  Widget _buildBody() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
            end: Alignment.bottomCenter,
            begin: Alignment.topCenter,
            colors: [
          AppColors.primaryColor,
          AppColors.secondaryColor
        ])
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(80),
          child: Container(decoration: BoxDecoration(
              border: Border.all(width: 4, color: Colors.white,),
            borderRadius: BorderRadius.all(Radius.circular(32)),

          ),child: Image.asset(AppAssets.appLogo,width: 160,)),
        ),
      ),
    );
  }
}
