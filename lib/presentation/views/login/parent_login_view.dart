import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_password_field.dart';
import 'package:lala/presentation/widgets/common/custom_social_media_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:lala/presentation/view_models/parnet_auth_view_model.dart';
import 'package:provider/provider.dart';

class ParentLoginView extends StatefulWidget {
  const ParentLoginView({super.key});

  @override
  State<ParentLoginView> createState() => _ParentLoginViewState();
}

class _ParentLoginViewState extends State<ParentLoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              context.push(
                "/chose_account_type_view/parent_login_view/parent_register_view",
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Bir hesabınız yok mu? ",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontFamily: 'Sora',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "Kayıt Ol",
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

                      Text(
                        "Lütfen Hesbınıza\nGiriş Yapın",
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
                    controller: _emailController,
                    hintText: 'E-posta',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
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
                    textInputAction: TextInputAction.done,
                    prefixIcon: SvgPicture.asset(
                      AppAssets.lockIcon,
                      colorFilter: ColorFilter.mode(
                        AppColors.secondaryColor,
                        BlendMode.srcIn,
                      ),
                    ),
                    hintText: 'Şifre',
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Şifrenizi girin';
                      return null;
                    },
                  ),
                  SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          //Burası Veliler için olan kayıt olma alanı.
                        },
                        child: Text(
                          "Şifrenizimi unuttunuz?",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                            fontFamily: 'Sora',
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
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
                    isLoading: isLoading,
                    onPressButton: _signIn,
                    child: Text(
                      "Giriş Yap",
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

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    final viewModel = context.read<ParentAuthViewModel>();
    final signedIn = await viewModel.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (signedIn) {
      context.go('/home');
      return;
    }

    final message = viewModel.state.localizedErrorMessage;
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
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
