import 'package:flutter/cupertino.dart';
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

class TeacherRegisterView extends StatelessWidget {
   TeacherRegisterView({super.key});

  final _mailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameSurenameController = TextEditingController();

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
              onTap: (){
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
            )
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {


    return SingleChildScrollView(
      child: Container(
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
                Image.asset(AppAssets.appSplashLogo, width: 140,),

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
                  controller: _nameSurenameController,
                  hintText: 'Muhammed Turgut',
                  keyboardType: TextInputType.text,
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
                  onChanged: (v) => print(v),
                ),

                SizedBox(height: 12),

                CustomTextField(
                  controller: _mailController,
                  hintText: 'E-posta',
                  keyboardType: TextInputType.emailAddress,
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
                  onChanged: (v) => print(v),
                ),

                SizedBox(height: 12),

                CustomPasswordField(
                  controller: _passwordController,
                  prefixIcon: SvgPicture.asset(
                    AppAssets.lockIcon,
                    colorFilter: ColorFilter.mode(
                      AppColors.secondaryColor,
                      BlendMode.srcIn,
                    ),
                  ),
                  hintText: 'Şifre',
                  validator: (v) {
                    if (v == null || v.length < 6)
                      return 'En az 6 karakter olmalı';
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
                  child: Text(
                    "Giriş Yap",
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressButton: () {},
                ),
                SizedBox(height: 16),
                _buildOtherLoginMethod()
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtherLoginMethod() {
    return Container(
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
              CustomSocialMediaButton(icon: AppAssets.googleIcon,onTap:(){

              }),
              SizedBox(width: 12),
              CustomSocialMediaButton(icon: AppAssets.appleIcon,onTap:(){

              })

            ],
          ),
        ],
      ),
    );
  }
}
