import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/data/services/parent_auth_service.dart';
import 'package:lala/data/services/teacher_auth_service.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:provider/provider.dart';

class ParentProfileView extends StatelessWidget {
  const ParentProfileView({super.key});

  Future<void> _showDeleteConfirmationDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.activeBorderColor, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppColors.activeBorderColor,
                offset: Offset(3, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Hesabı Kaldır",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Image.asset(
                  AppAssets.deleteAccountDialogImage,
                  height: 140,
                ),
              ),
              const Text(
                "Hesabınızı kalıcı olarak silmek istediğinize emin misiniz? Bu işlem geri alınamaz.",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: CustomButton(
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.activeBorderColor,
                          blurRadius: 0,
                          offset: Offset(4, 2),
                        ),
                      ],
                      width: double.infinity,
                      borderRadius: 16,
                      borderColor: AppColors.activeBorderColor,
                      borderWidth: 3,
                      backgroundColor: AppColors.activeBorderColor,
                      vertical: 12,
                      child: const Text(
                        "Sil",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressButton: () => Navigator.of(dialogContext).pop(true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CustomButton(
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.borderColor,
                          blurRadius: 0,
                          offset: Offset(4, 2),
                        ),
                      ],
                      width: double.infinity,
                      borderRadius: 16,
                      borderColor: AppColors.borderColor,
                      borderWidth: 3,
                      backgroundColor: AppColors.inactiveBorder,
                      vertical: 12,
                      child: const Text(
                        "Vazgeç",
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.borderColor,
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressButton: () =>
                          Navigator.of(dialogContext).pop(false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null) {
          final parentDoc = await FirebaseFirestore.instance
              .collection('parents')
              .doc(currentUser.uid)
              .get();
          if (parentDoc.exists) {
            await context.read<ParentAuthService>().deleteAccount();
          } else {
            await context.read<TeacherAuthService>().deleteAccount();
          }
          if (context.mounted) {
            context.go('/chose_account_type_view');
          }
        }
      } catch (e) {
        if (context.mounted) {
          CommonMessageBar.showError(
            context,
            'Hesap silinirken hata oluştu: $e',
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: AppColors.secondaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.secondaryColor.withOpacity(0.1),
                child: SvgPicture.asset(
                  AppAssets.profileIcon,
                  width: 40,
                  height: 40,
                  colorFilter: const ColorFilter.mode(
                    AppColors.secondaryColor,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user?.email ?? 'Kullanıcı',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 48),
            const Text(
              'Debug İşlemleri',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            CustomButton(
              boxShadow: [
                BoxShadow(
                  color: AppColors.activeBorderColor,
                  blurRadius: 0,
                  offset: const Offset(4, 2),
                ),
              ],
              borderRadius: 16,
              borderColor: AppColors.activeBorderColor,
              borderWidth: 3,
              backgroundColor: AppColors.secondaryColor,
              foregroundColor: Colors.white,
              vertical: 12,
              onPressButton: () async {
                try {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) {
                    context.go('/chose_account_type_view');
                  }
                } catch (e) {
                  if (context.mounted) {
                    CommonMessageBar.showError(
                      context,
                      'Çıkış yapılırken hata oluştu: $e',
                    );
                  }
                }
              },
              child: const Text(
                'Çıkış Yap',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontFamily: 'Sora',
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 16),
            CustomButton(
              boxShadow: [
                BoxShadow(
                  color: AppColors.activeBorderColor,
                  blurRadius: 0,
                  offset: const Offset(4, 2),
                ),
              ],
              borderRadius: 16,
              borderColor: AppColors.activeBorderColor,
              borderWidth: 3,
              backgroundColor: Colors.white,
              foregroundColor: Colors.white,
              vertical: 12,
              onPressButton: () => _showDeleteConfirmationDialog(context),
              child: const Text(
                'Hesabı Kaldır',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.secondaryColor,
                  fontFamily: 'Sora',
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
