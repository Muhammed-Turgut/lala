import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

    // Splash açıkken üst (status bar) ve alt (navigation bar) çubuklarını gizle.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _transitionRoute();
  }

  @override
  void dispose() {
    // Splash'ten çıkınca sistem çubuklarını geri getir.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    super.dispose();
  }

  void _transitionRoute() async {
    Timer(const Duration(seconds: 3), () {
      if (mounted) context.go("/home_view");
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.secondaryColor,
        // üst çubuk arka planı
        statusBarIconBrightness: Brightness.light,
        // saat, pil ikonları (Android)
        statusBarBrightness: Brightness.light,
        // iOS karşılığı
        systemNavigationBarColor: AppColors.secondaryColor,
        // alt çubuk arka planı
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        // SafeArea kaldırıldı: gradient tüm ekranı kaplasın.
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.secondaryColor,
      ),
      child: Center(
        child: SizedBox(
          height: 600,
          width: double.infinity,
          child: Stack(
            children: [

              Positioned(top:64 ,child: SvgPicture.asset(AppAssets.lalaText)),

              Positioned(
                top: 0,
                bottom: 0,
                left: 0,
                right: 0,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [

                    Image.asset(AppAssets.appSplashLogo, width: 180, height: 160,),

                    SizedBox(height: 4),

                    Text("Lala",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 64,
                      color: Colors.white,
                      fontFamily: 'matemasie',
                        height: 0.5
                     ),
                    )
                  ],
                ),
              ),
            ]
          ),
        ),
      ),
    );
  }
}
