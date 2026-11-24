import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/parent_preference_model.dart';
import 'package:lala/data/services/parent_auth_service.dart';
import 'package:lala/data/services/teacher_auth_service.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_switch.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

class ParentProfileView extends StatefulWidget {
  const ParentProfileView({super.key});

  @override
  State<ParentProfileView> createState() => _ParentProfileViewState();
}

class _ParentProfileViewState extends State<ParentProfileView> {
  ParentPreferenceModel _preferences = const ParentPreferenceModel();

  static const _children = [
    (
      name: 'Zeynep Yılmaz',
      grade: '4. Sınıf A Şubesi · Atatürk İlkokulu',
      avatar: 'Z',
      healthNote: 'Fıstık Alerjisi var',
    ),
    (
      name: 'Ahmet Yılmaz',
      grade: '2. Sınıf B Şubesi · Atatürk İlkokulu',
      avatar: 'A',
      healthNote: 'Kan Grubu: A Rh+',
    ),
  ];

  void _showAddChildDialog(BuildContext context) {
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.secondaryColor, width: 3),
            boxShadow: const [
              BoxShadow(
                color: AppColors.secondaryColor,
                offset: Offset(3, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '🔑 Öğrenci / Okul Kodu İle Bağlan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Öğretmeninizin size verdiği öğrenci bağlantı kodunu (Örn: LL-9482-ZX) aşağıya giriniz.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: codeController,
                hintText: 'Öğrenci Kodu (Örn: LL-9482-ZX)',
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      borderRadius: 16,
                      borderColor: AppColors.borderColor,
                      borderWidth: 2,
                      backgroundColor: AppColors.inactiveBorder,
                      vertical: 8,
                      child: const Text(
                        'Vazgeç',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: AppColors.borderColor,
                        ),
                      ),
                      onPressButton: () => Navigator.of(dialogContext).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomButton(
                      borderRadius: 16,
                      borderColor: AppColors.activeBorderColor,
                      borderWidth: 2,
                      backgroundColor: AppColors.secondaryColor,
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.activeBorderColor,
                          offset: Offset(2, 2),
                          blurRadius: 0,
                        ),
                      ],
                      vertical: 8,
                      child: const Text(
                        'Bağla',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
                        ),
                      ),
                      onPressButton: () {
                        Navigator.of(dialogContext).pop();
                        CommonMessageBar.showError(
                          context,
                          'Öğrenci bağlantı talebi gönderildi.',
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showInviteCoParentDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.purpleBorderColor, width: 3),
            boxShadow: const [
              BoxShadow(
                color: AppColors.purpleBorderColor,
                offset: Offset(3, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '👨‍👩‍👧 Eş / İkincil Veli Davet Et',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Aşağıdaki davet kodunu eşinizle paylaşarak onun da çocuğunuzun gelişimini ve ders programını takip etmesini sağlayabilirsiniz.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.purpleColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.purpleBorderColor, width: 2),
                ),
                child: const Center(
                  child: Text(
                    'DAVET KODU: LALA-PAR-7749',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: AppColors.purpleBorderColor,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                borderRadius: 16,
                borderColor: AppColors.purpleBorderColor,
                borderWidth: 2,
                backgroundColor: AppColors.purpleColor,
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.purpleBorderColor,
                    offset: Offset(2, 2),
                    blurRadius: 0,
                  ),
                ],
                vertical: 8,
                child: const Text(
                  'Kodu Kopyala & Kapat',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.white,
                  ),
                ),
                onPressButton: () {
                  Navigator.of(dialogContext).pop();
                  CommonMessageBar.showError(
                    context,
                    'Davet kodu panoya kopyalandı.',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showDeleteConfirmationDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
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
                      onPressButton: () =>
                          Navigator.of(dialogContext).pop(false),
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
                      onPressButton: () =>
                          Navigator.of(dialogContext).pop(true),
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
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        final parentAuthService = context.read<ParentAuthService>();
        final teacherAuthService = context.read<TeacherAuthService>();
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null) {
          final parentDoc = await FirebaseFirestore.instance
              .collection('parents')
              .doc(currentUser.uid)
              .get();
          if (parentDoc.exists) {
            await parentAuthService.deleteAccount();
          } else {
            await teacherAuthService.deleteAccount();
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Profil',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),

              // Veli Header Profil Kartı
              _buildParentHeaderCard(user),
              const SizedBox(height: 24),

              // Çocuklarım ve Aile Yönetimi
              _buildChildrenSection(context),
              const SizedBox(height: 24),

              // Akıllı Bildirim & Sessiz Saat Ayarları
              _buildPreferencesSection(),
              const SizedBox(height: 24),

              // Destek & Bilgi
              _buildSupportSection(),
              const SizedBox(height: 24),

              // Hesap İşlemleri (Çıkış Yap & Hesabı Sil)
              _buildAccountActionsSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParentHeaderCard(User? user) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.secondaryColor, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.secondaryColor,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.secondaryColor.withValues(alpha: 0.15),
            child: Image.asset(
              AppAssets.parentModeImage,
              width: 36,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Zeynep Yılmaz',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user?.email ?? 'zeynep.yilmaz@gmail.com',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Veli Hesabı · 2 Öğrenci Bağlı',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildrenSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '👨‍👩‍👧‍👦 Çocuklarım ve Öğrenci Yönetimi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        ..._children.map(
          (c) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderColor, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.borderColor,
                  offset: Offset(2, 2),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.secondaryColor,
                  child: Text(
                    c.avatar,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                        ),
                      ),
                      Text(
                        c.grade,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '🩺 ${c.healthNote}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.activeBorderColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: CustomButton(
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                borderRadius: 14,
                borderColor: AppColors.secondaryColor,
                borderWidth: 2,
                backgroundColor: AppColors.secondaryColor,
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.activeBorderColor,
                    offset: Offset(2, 2),
                    blurRadius: 0,
                  ),
                ],
                vertical: 6,
                child: const Text(
                  '🔑 Öğrenci Kodu Ekleyin',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.white,
                  ),
                ),
                onPressButton: () => _showAddChildDialog(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomButton(
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                borderRadius: 14,
                borderColor: AppColors.purpleBorderColor,
                borderWidth: 2,
                backgroundColor: AppColors.purpleColor,
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.purpleBorderColor,
                    offset: Offset(2, 2),
                    blurRadius: 0,
                  ),
                ],
                vertical: 6,
                child: const Text(
                  '👨‍👩‍👧 Eş Davet Et',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.white,
                  ),
                ),
                onPressButton: () => _showInviteCoParentDialog(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreferencesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '⚙️ Akıllı Bildirim ve Sessiz Saat Ayarları',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderColor, width: 2),
            boxShadow: const [
              BoxShadow(
                color: AppColors.borderColor,
                offset: Offset(2, 2),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            children: [
              _buildPreferenceSwitch(
                title: 'Akıllı Çanta Bildirimi',
                subtitle: 'Akşam 20:00 ve sabah 07:30 ders programına göre çanta hazırlığı uyarısı',
                iconAsset: AppAssets.schoolBagIcon,
                value: _preferences.smartBagNotification,
                onChanged: (val) {
                  setState(() {
                    _preferences = _preferences.copyWith(smartBagNotification: val);
                  });
                },
              ),
              const Divider(height: 20),
              _buildPreferenceSwitch(
                title: 'Anlık Yoklama Bildirimi',
                subtitle: 'Çocuğunuzun derse/okula gelmeme durumunda anında push uyarısı',
                iconAsset: AppAssets.reminderBellIcon,
                value: _preferences.attendanceInstantAlert,
                onChanged: (val) {
                  setState(() {
                    _preferences = _preferences.copyWith(attendanceInstantAlert: val);
                  });
                },
              ),
              const Divider(height: 20),
              _buildPreferenceSwitch(
                title: 'Sessiz Saatler (Rahatsız Etme)',
                subtitle: 'Gece 21:00 - 07:00 arası öğretmen ve sınıf mesajlarını sessize al',
                iconAsset: AppAssets.nightIcon,
                value: _preferences.quietHoursEnabled,
                onChanged: (val) {
                  setState(() {
                    _preferences = _preferences.copyWith(quietHoursEnabled: val);
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreferenceSwitch({
    required String title,
    required String subtitle,
    required String iconAsset,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          iconAsset,
          width: 26,
          height: 26,
          colorFilter: const ColorFilter.mode(
            AppColors.secondaryColor,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        CustomSwitch(
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSupportSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Destek ve Hakkında',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderColor, width: 2),
            boxShadow: const [
              BoxShadow(
                color: AppColors.borderColor,
                offset: Offset(2, 2),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            children: [
              _buildSupportTile(
                'Sıkça Sorulan Sorular (SSS) & Yardım',
                AppAssets.questionMarkIcon,
              ),
              const Divider(height: 16),
              _buildSupportTile(
                'Gizlilik Politikası & KVKK Metni',
                AppAssets.securityIcon,
              ),
              const Divider(height: 16),
              _buildSupportTile(
                'Lala Versiyonu · v1.0.0 (Build 2026.11)',
                AppAssets.versionIcon,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSupportTile(String title, String iconAsset) {
    return Row(
      children: [
        SvgPicture.asset(
          iconAsset,
          width: 26,
          height: 26,
          colorFilter: const ColorFilter.mode(
            AppColors.secondaryColor,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFamily: 'Sora',
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 14,
          color: Colors.grey,
        ),
      ],
    );
  }

  Widget _buildAccountActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Hesap İşlemleri',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        CustomButton(
          boxShadow: const [
            BoxShadow(
              color: AppColors.activeBorderColor,
              blurRadius: 0,
              offset: Offset(3, 3),
            ),
          ],
          borderRadius: 16,
          borderColor: AppColors.activeBorderColor,
          borderWidth: 3,
          backgroundColor: AppColors.secondaryColor,
          vertical: 10,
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
              fontSize: 15,
              color: Colors.white,
              fontFamily: 'Sora',
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 12),
        CustomButton(
          boxShadow: const [
            BoxShadow(
              color: AppColors.borderColor,
              blurRadius: 0,
              offset: Offset(3, 3),
            ),
          ],
          borderRadius: 16,
          borderColor: AppColors.borderColor,
          borderWidth: 2,
          backgroundColor: Colors.white,
          vertical: 10,
          onPressButton: () => _showDeleteConfirmationDialog(context),
          child: const Text(
            'Hesabı Kaldır',
            style: TextStyle(
              fontSize: 15,
              color: AppColors.secondaryColor,
              fontFamily: 'Sora',
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
