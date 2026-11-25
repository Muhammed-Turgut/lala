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
import 'package:lala/presentation/widgets/common/custom_switch.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:lala/presentation/widgets/common/delete_account_dialog.dart';
import 'package:provider/provider.dart';

class TeacherProfileView extends StatefulWidget {
  const TeacherProfileView({super.key});

  @override
  State<TeacherProfileView> createState() => _TeacherProfileViewState();
}

class _TeacherProfileViewState extends State<TeacherProfileView> {
  bool _quietHoursEnabled = true;
  bool _lessonReminderEnabled = true;
  bool _smartBagAlertEnabled = true;

  String _consultationDays = 'Salı & Perşembe';
  String _consultationHours = '14:30 - 15:30';

  static const List<({String name, String role, String studentCount})>
      _assignedClasses = [
    (name: '4-A Sınıfı', role: 'Sınıf Öğretmenliği', studentCount: '24 Öğrenci'),
    (name: '2-B Matematik', role: 'Ders Öğretmeni', studentCount: '20 Öğrenci'),
    (name: '3-C Matematik', role: 'Ders Öğretmeni', studentCount: '22 Öğrenci'),
  ];

  void _showGenerateJoinCodeDialog(BuildContext context) {
    showDialog(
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Sınıf Katılım Kodu Üret',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Velilerinizin çocuklarını sınıfınıza bağlayabilmesi için aşağıdaki katılım kodunu paylaşabilirsiniz.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Sora',
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.secondaryColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.secondaryColor,
                    width: 2,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'KATILIM KODU: LL-4A-9482',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: AppColors.secondaryColor,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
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
                vertical: 10,
                onPressButton: () {
                  Navigator.of(dialogContext).pop();
                  CommonMessageBar.showError(
                    context,
                    'Sınıf katılım kodu panoya kopyalandı.',
                  );
                },
                child: const Text(
                  'Kodu Kopyala & Kapat',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditConsultationHoursDialog(BuildContext context) {
    final daysController = TextEditingController(text: _consultationDays);
    final hoursController = TextEditingController(text: _consultationHours);

    showDialog(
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Veli Görüşme Saatlerini Güncelle',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Velilerin sistem üzerinden randevu oluşturabileceği haftalık görüşme gün ve saatlerinizi belirleyiniz.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Sora',
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: daysController,
                hintText: 'Görüşme Günleri (Örn: Salı & Perşembe)',
                labelText: 'Görüşme Günleri',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: hoursController,
                hintText: 'Görüşme Saatleri (Örn: 14:30 - 15:30)',
                labelText: 'Görüşme Saatleri',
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
                      onPressButton: () => Navigator.of(dialogContext).pop(),
                      child: const Text(
                        'Vazgeç',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: AppColors.borderColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomButton(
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
                      onPressButton: () {
                        final days = daysController.text.trim();
                        final hours = hoursController.text.trim();

                        if (days.isNotEmpty && hours.isNotEmpty) {
                          setState(() {
                            _consultationDays = days;
                            _consultationHours = hours;
                          });
                        }
                        Navigator.of(dialogContext).pop();
                        CommonMessageBar.showError(
                          context,
                          'Veli görüşme saatleri güncellendi.',
                        );
                      },
                      child: const Text(
                        'Kaydet',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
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
  }

  Future<void> _showDeleteConfirmationDialog(BuildContext context) async {
    final confirmed = await DeleteAccountDialog.show(context);

    if (confirmed == true && context.mounted) {
      try {
        final parentAuthService = context.read<ParentAuthService>();
        final teacherAuthService = context.read<TeacherAuthService>();
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null) {
          final teacherDoc = await FirebaseFirestore.instance
              .collection('teachers')
              .doc(currentUser.uid)
              .get();
          if (teacherDoc.exists) {
            await teacherAuthService.deleteAccount();
          } else {
            await parentAuthService.deleteAccount();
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

              // Öğretmen Header Profil Kartı
              _buildTeacherHeaderCard(user),
              const SizedBox(height: 24),

              // Sorumlu Olunan Sınıflar ve Ders Programı Yönetim Modülü
              _buildScheduleManagementSection(context),
              const SizedBox(height: 24),

              // Veli Görüşme Saatleri Ayarı Modülü
              _buildConsultationHoursSection(context),
              const SizedBox(height: 24),

              // Akıllı Bildirim & Sessiz Saat Ayarları
              _buildPreferencesSection(),
              const SizedBox(height: 24),

              // Destek & Hakkında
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

  Widget _buildTeacherHeaderCard(User? user) {
    final name = user?.displayName ?? 'Canan Arslan';
    final email = user?.email ?? 'canan.arslan@okul.k12.tr';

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
            backgroundColor: AppColors.secondaryColor.withAlpha(25),
            child: Image.asset(
              AppAssets.teacherModeImage,
              width: 38,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Sora',
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Sınıf Öğretmeni (4-A) · Atatürk İlkokulu',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Sora',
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

  Widget _buildScheduleManagementSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Sorumlu Olunan Sınıflar & Ders Programı',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        ..._assignedClasses.map(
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
                    c.name[0],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Sora',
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
                        '${c.role} · ${c.studentCount}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Sora',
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
                onPressButton: () => _showGenerateJoinCodeDialog(context),
                child: const Text(
                  'Katılım Kodu Üret',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.white,
                  ),
                ),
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
                onPressButton: () => context.push('/teacher_edit_schedule'),
                child: const Text(
                  'Programımı Düzenle',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildConsultationHoursSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Veli Görüşme Saatleri Ayarı',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _consultationDays,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Saatler: $_consultationHours',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Sora',
                            color: AppColors.purpleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CustomButton(
                    minimumSize: const Size(0, 34),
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
                    vertical: 4,
                    horizontal: 12,
                    onPressButton: () =>
                        _showEditConsultationHoursDialog(context),
                    child: const Text(
                      'Saatleri Düzenle',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Veliler profiliniz üzerinden bu saat dilimlerinde görüşme randevusu talep edebilirler.',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Sora',
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreferencesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Bildirim ve Ders Tercihleri',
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
                title: 'Sessiz Saatler (21:00 - 07:00)',
                subtitle: 'Mesai saatleri dışında veli ve sınıf grup mesajlarını sessize al',
                iconAsset: AppAssets.nightIcon,
                value: _quietHoursEnabled,
                onChanged: (val) {
                  setState(() {
                    _quietHoursEnabled = val;
                  });
                },
              ),
              const Divider(height: 20),
              _buildPreferenceSwitch(
                title: 'Otomatik Ders Hatırlatıcısı',
                subtitle: 'Ders başlangıcından 10 dakika önce yoklama hazırlık uyarısı gönder',
                iconAsset: AppAssets.reminderBellIcon,
                value: _lessonReminderEnabled,
                onChanged: (val) {
                  setState(() {
                    _lessonReminderEnabled = val;
                  });
                },
              ),
              const Divider(height: 20),
              _buildPreferenceSwitch(
                title: 'Akıllı Çanta Hatırlatıcı Uyarısı',
                subtitle: 'Ertesi günün ders programına göre velilere akıllı çanta bildirimi gönderilmesini sağla',
                iconAsset: AppAssets.schoolBagIcon,
                value: _smartBagAlertEnabled,
                onChanged: (val) {
                  setState(() {
                    _smartBagAlertEnabled = val;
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
                  fontFamily: 'Sora',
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
          'Destek ve Kılavuz',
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
                'SSS & Öğretmen Kullanım Kılavuzu',
                AppAssets.questionMarkIcon,
              ),
              const Divider(height: 16),
              _buildSupportTile(
                'Gizlilik Politikası & KVKK Metni',
                AppAssets.securityIcon,
              ),
              const Divider(height: 16),
              _buildSupportTile(
                'Lala Öğretmen Modülü · v1.0.0 (Build 2026.11)',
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
            'Güvenli Çıkış Yap',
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
