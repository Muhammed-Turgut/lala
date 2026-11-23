import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_checkbox.dart';

class ChoseAccountTypeView extends StatefulWidget {
  const ChoseAccountTypeView({super.key});

  @override
  State<ChoseAccountTypeView> createState() => _ChoseAccountTypeViewState();
}

class _ChoseAccountTypeViewState extends State<ChoseAccountTypeView> {
  late bool _acceptedParent = false;
  late bool _acceptedTheacher = false;
  bool get button => _acceptedTheacher || _acceptedParent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        top: true,
        bottom: true,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildHead(),
          const SizedBox(height: 64),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16),
            child: CustomButton(
              boxShadow: [
                BoxShadow(
                  color: button
                      ? AppColors.activeBorderColor
                      : AppColors.borderColor,
                  blurRadius: 0,
                  offset: const Offset(4, 2),
                ),
              ],
              width: double.infinity,
              borderRadius: 16,
              borderColor: button
                  ? AppColors.activeBorderColor
                  : AppColors.borderColor,
              borderWidth: 3,
              backgroundColor: button
                  ? AppColors.secondaryColor
                  : AppColors.scaffoldColor,
              vertical: 12,
              onPressButton: () {
                if (_acceptedParent) {
                  context.push("/chose_account_type_view/parent_login_view");
                } else if (_acceptedTheacher) {
                  context.push("/chose_account_type_view/teacher_login_view");
                }
              },
              child: Text(
                "devam Et",
                style: TextStyle(
                  fontSize: 20,
                  color: button ? Colors.white : AppColors.borderColor,
                  fontFamily: 'Sora',
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHead() {
    return Column(
      children: [
        const SizedBox(height: 16),
        Image.asset(AppAssets.appSplashLogo, width: 140, height: 130),
        const SizedBox(height: 24),
        const Text(
          "Lütfen sizin için uygun\nolan giriş\nyöntemini seçin.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.black,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 64),
        _buildChoseAccountType(),
      ],
    );
  }

  Widget _buildChoseAccountType() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16),
      child: Column(
        children: [
          _buildChoseAccountTypeItem("Ebeveyn Girişi", _acceptedParent, 0),
          const SizedBox(height: 16),
          _buildChoseAccountTypeItem("Öğretmen Girişi", _acceptedTheacher, 1),
        ],
      ),
    );
  }

  Widget _buildChoseAccountTypeItem(
      String chooseText, bool isSelected, int type) {
    final Color stroke = isSelected
        ? AppColors.activeBorderColor
        : AppColors.borderColor;
    final Color text = isSelected ? Colors.white : AppColors.borderColor;
    final Color fillColor = isSelected
        ? AppColors.secondaryColor
        : AppColors.scaffoldColor;

    return GestureDetector(
      onTap: () {
        _choseMethode(type);
      },
      child: Container(
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          border: Border.all(width: 3, color: stroke),
          boxShadow: [
            BoxShadow(
              color: stroke,
              offset: const Offset(3, 3),
              blurRadius: 0,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CustomCheckbox(
                value: isSelected,
                onChanged: (v) => _choseMethode(type),
                activeColor: Colors.white,
              ),
              const SizedBox(width: 12),
              Text(
                chooseText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Sora',
                  color: text,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _choseMethode(int type) {
    if (type == 0) {
      setState(() {
        _acceptedParent = true;
        _acceptedTheacher = false;
      });
      return;
    }

    setState(() {
      _acceptedParent = false;
      _acceptedTheacher = true;
    });
  }
}
