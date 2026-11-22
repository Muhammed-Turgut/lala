import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/validators/auth_input_validators.dart';
import 'package:lala/presentation/view_models/teacher_auth_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/common_loading_overlay.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_password_field.dart';
import 'package:lala/presentation/widgets/common/custom_social_media_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

class TeacherLoginView extends StatefulWidget {
  const TeacherLoginView({super.key});

  @override
  State<TeacherLoginView> createState() => _TeacherLoginViewState();
}

class _TeacherLoginViewState extends State<TeacherLoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<TeacherAuthViewModel>().state.isLoading;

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
                  context.push(
                    '/chose_account_type_view/parent_login_view/teacher_register_view',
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
        ),
        if (isLoading) const CommonLoadingOverlay(),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    final isLoading = context.watch<TeacherAuthViewModel>().state.isLoading;

    return SingleChildScrollView(
      child: AutofillGroup(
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
                          "Öğretmenler İçin",
                          style: TextStyle(
                            fontSize: 28,
                            color: Colors.black,
                            fontFamily: 'Sora',
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        SizedBox(height: 8),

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
                      focusNode: _emailFocusNode,
                      hintText: 'E-posta',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        LengthLimitingTextInputFormatter(
                          AuthInputValidators.maxEmailLength,
                        ),
                      ],
                      autofillHints: const [AutofillHints.email],
                      autocorrect: false,
                      enableSuggestions: false,
                      textCapitalization: TextCapitalization.none,
                      onSubmitted: (_) => _onEmailSubmitted(),
                      enabled: !isLoading,
                      validator: AuthInputValidators.email,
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
                      focusNode: _passwordFocusNode,
                      enabled: !isLoading,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(
                          AuthInputValidators.maxPasswordLength,
                        ),
                      ],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _signIn(),
                      prefixIcon: SvgPicture.asset(
                        AppAssets.lockIcon,
                        colorFilter: ColorFilter.mode(
                          AppColors.secondaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                      hintText: 'Şifre',
                      validator: AuthInputValidators.password,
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
                      onPressButton: isLoading ? null : _signIn,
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
      ),
    );
  }

  void _normalizeEmail() {
    final normalized = AuthInputValidators.normalizeEmail(
      _emailController.text,
    );
    _emailController.value = TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );
  }

  void _onEmailSubmitted() {
    _normalizeEmail();
    _passwordFocusNode.requestFocus();
  }

  Future<void> _signIn() async {
    _normalizeEmail();
    if (!_formKey.currentState!.validate()) {
      if (AuthInputValidators.email(_emailController.text) != null) {
        _emailFocusNode.requestFocus();
      } else {
        _passwordFocusNode.requestFocus();
      }
      return;
    }

    final viewModel = context.read<TeacherAuthViewModel>();
    final signedIn = await viewModel.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (signedIn) {
      context.go('/teacher_home');
      return;
    }

    final message = viewModel.state.localizedErrorMessage;
    if (message != null) {
      CommonMessageBar.showError(context, message);
    }

    if (AuthInputValidators.email(_emailController.text) != null) {
      _emailFocusNode.requestFocus();
    } else {
      _passwordFocusNode.requestFocus();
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
