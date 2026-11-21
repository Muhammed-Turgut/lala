import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/common_loading_overlay.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_password_field.dart';
import 'package:lala/presentation/widgets/common/custom_social_media_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:lala/presentation/view_models/parnet_auth_view_model.dart';

class ParentRegisterView extends StatefulWidget {
  const ParentRegisterView({super.key});

  @override
  State<ParentRegisterView> createState() => _ParentRegisterViewState();
}

class _ParentRegisterViewState extends State<ParentRegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _mailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameSurnameController = TextEditingController();

  @override
  void dispose() {
    _mailController.dispose();
    _passwordController.dispose();
    _nameSurnameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<ParentAuthViewModel>().state.isLoading;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: AppColors.scaffoldColor,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildBody(context),
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: GestureDetector(
                onTap: () {
                  context.pop();
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Bir hesabınız var mı? ",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black,
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "Giriş Yap",
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.secondaryColor,
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (isLoading) const CommonLoadingOverlay(),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    final isLoading = context.watch<ParentAuthViewModel>().state.isLoading;

    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      CustomBackButton(
                        onTap: () {
                          context.pop();
                        },
                      ),
                    ],
                  ),
                  Image.asset(AppAssets.appSplashLogo, width: 140),

                  SizedBox(height: 24),
                  Column(
                    children: [
                      Text(
                        "Veliler İçin",
                        style: TextStyle(
                          fontSize: 28,
                          color: Colors.black,
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      SizedBox(height: 8),

                      Text(
                        "Lütfen Hesap Oluşturun",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          color: AppColors.secondaryColor,
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 32),

              Column(
                children: [
                  CustomTextField(
                    controller: _nameSurnameController,
                    hintText: 'Muhammed Turgut',
                    keyboardType: TextInputType.text,
                    enabled: !isLoading,
                    validator: (value) {
                      final parts = (value ?? '').trim().split(RegExp(r'\s+'));
                      if (parts.length < 2) {
                        return 'Adınızı ve soyadınızı girin';
                      }
                      return null;
                    },
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: SvgPicture.asset(
                        AppAssets.userIcon,
                        colorFilter: ColorFilter.mode(
                          AppColors.secondaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 12),

                  CustomTextField(
                    controller: _mailController,
                    hintText: 'E-posta',
                    keyboardType: TextInputType.emailAddress,
                    enabled: !isLoading,
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (email.isEmpty) return 'E-posta adresinizi girin';
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(email)) {
                        return 'Geçerli bir e-posta adresi girin';
                      }
                      return null;
                    },
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: SvgPicture.asset(
                        AppAssets.mailIcon,
                        colorFilter: ColorFilter.mode(
                          AppColors.secondaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 12),

                  CustomPasswordField(
                    controller: _passwordController,
                    enabled: !isLoading,
                    prefixIcon: SvgPicture.asset(
                      AppAssets.lockIcon,
                      colorFilter: ColorFilter.mode(
                        AppColors.secondaryColor,
                        BlendMode.srcIn,
                      ),
                    ),
                    hintText: 'Şifre',
                    validator: (v) {
                      if (v == null || v.length < 6) {
                        return 'Şifre en az 6 karakter olmalı';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 16),

                  CustomButton(
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.activeBorderColor,
                        blurRadius: 0,
                        offset: const Offset(4, 2),
                      ),
                    ],
                    width: double.infinity,
                    borderRadius: 16,
                    borderColor: AppColors.activeBorderColor,
                    borderWidth: 3,
                    backgroundColor: AppColors.secondaryColor,
                    vertical: 12,
                    onPressButton: isLoading ? null : _registerParent,
                    child: Text(
                      "Kayıt Ol",
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  _buildOtherLoginMethod(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _registerParent() async {
    if (!_formKey.currentState!.validate()) return;

    final nameParts = _nameSurnameController.text.trim().split(RegExp(r'\s+'));
    final viewModel = context.read<ParentAuthViewModel>();
    final registered = await viewModel.register(
      firstName: nameParts.first,
      lastName: nameParts.skip(1).join(' '),
      email: _mailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (registered) {
      context.go('/home');
      return;
    }

    final message = viewModel.state.localizedErrorMessage;
    if (message != null) {
      CommonMessageBar.showError(context, message);
    }
  }

  Widget _buildOtherLoginMethod() {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Text(
            "Farklı bir yöntem ile devam et",
            style: TextStyle(
              fontSize: 12,
              color: Colors.black,
              fontFamily: 'Sora',
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomSocialMediaButton(icon: AppAssets.googleIcon, onTap: () {}),
              SizedBox(width: 12),
              CustomSocialMediaButton(icon: AppAssets.appleIcon, onTap: () {}),
            ],
          ),
        ],
      ),
    );
  }
}
