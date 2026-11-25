import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/splash/usage_access_dialog.dart';
import 'package:permission_handler/permission_handler.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with WidgetsBindingObserver {
  static const _usageAccessChannel = MethodChannel('usage_access');

  Timer? _transitionTimer;
  bool _isCheckingPermission = false;
  bool _isPermissionPromptVisible = false;
  bool _waitingForSettings = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Splash açıkken üst (status bar) ve alt (navigation bar) çubuklarını gizle.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUsageAccess(showSplashDelay: true, showPromptIfDenied: true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _transitionTimer?.cancel();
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

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _waitingForSettings) {
      _waitingForSettings = false;
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      unawaited(_checkUsageAccess());
    }
  }

  Future<void> _checkUsageAccess({
    bool showSplashDelay = false,
    bool showPromptIfDenied = false,
  }) async {
    if (_isCheckingPermission || _hasNavigated) return;
    _isCheckingPermission = true;

    try {
      final hasUsageAccess =
          await _usageAccessChannel.invokeMethod<bool>('hasUsageAccess') ??
          false;

      if (!mounted || _hasNavigated) return;
      if (hasUsageAccess) {
        await _navigateBySession(
          delay: showSplashDelay ? const Duration(seconds: 3) : Duration.zero,
        );
      } else if (showPromptIfDenied) {
        await _showUsageAccessPrompt();
      } else {
        _handlePermissionDenied();
      }
    } finally {
      _isCheckingPermission = false;
    }
  }

  Future<void> _showUsageAccessPrompt() async {
    if (!mounted || _isPermissionPromptVisible) return;
    _isPermissionPromptVisible = true;

    final openSettings = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => UsageAccessDialog(
        onLater: () => Navigator.of(dialogContext).pop(false),
        onOpenSettings: () => Navigator.of(dialogContext).pop(true),
      ),
    );

    _isPermissionPromptVisible = false;
    if (!mounted || openSettings != true) {
      _handlePermissionDenied();
      return;
    }

    _waitingForSettings = true;
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await _usageAccessChannel.invokeMethod<void>('openUsageAccessSettings');
  }

  void _handlePermissionDenied() {
    // Keep the splash visible until the app's denial behavior is decided.
    _waitingForSettings = false;
    _transitionTimer?.cancel();
  }

  Future<void> _requestAppPermissions() async {
    try {
      await [
        Permission.camera,
        Permission.photos,
        Permission.storage,
      ].request();
    } catch (_) {}
  }

  Future<void> _navigateBySession({required Duration delay}) async {
    if (_hasNavigated) return;

    await _requestAppPermissions();

    final user = await FirebaseAuth.instance.authStateChanges().first;
    if (!mounted || _hasNavigated) return;

    String destination = '/chose_account_type_view';
    if (user != null) {
      final parentDoc = await FirebaseFirestore.instance
          .collection('parents')
          .doc(user.uid)
          .get();
      if (parentDoc.exists) {
        destination = '/parent_home';
      } else {
        final teacherDoc = await FirebaseFirestore.instance
            .collection('teachers')
            .doc(user.uid)
            .get();
        if (teacherDoc.exists) {
          destination = '/teacher_home';
        } else {
          destination = '/chose_account_type_view';
        }
      }
    }
    _hasNavigated = true;

    if (delay == Duration.zero) {
      if (mounted) context.go(destination);
      return;
    }

    _transitionTimer = Timer(delay, () {
      if (mounted) context.go(destination);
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
      decoration: BoxDecoration(color: AppColors.secondaryColor),
      child: Center(
        child: SizedBox(
          height: 600,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned(top: 64, child: SvgPicture.asset(AppAssets.lalaText)),

              Positioned(
                top: 0,
                bottom: 0,
                left: 0,
                right: 0,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      AppAssets.appSplashLogo,
                      width: 180,
                      height: 160,
                    ),

                    SizedBox(height: 4),

                    Text(
                      "Lala",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 64,
                        color: Colors.white,
                        fontFamily: 'matemasie',
                        height: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
