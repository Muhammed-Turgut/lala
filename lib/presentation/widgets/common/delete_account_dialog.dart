import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';

class DeleteAccountDialog extends StatelessWidget {
  const DeleteAccountDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => const DeleteAccountDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.scaffoldColor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hesabı Kaldır',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                fontFamily: 'Sora',
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Image.asset(
                AppAssets.deleteAccountDialogImage,
                height: 140,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Hesabınızı kalıcı olarak silmek istediğinize emin misiniz? Bu işlem geri alınamaz.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: 'Sora',
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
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
                    onPressButton: () => Navigator.of(context).pop(false),
                    child: const Text(
                      'Vazgeç',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.borderColor,
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
                    backgroundColor: AppColors.secondaryColor,
                    vertical: 12,
                    onPressButton: () => Navigator.of(context).pop(true),
                    child: const Text(
                      'Sil',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
