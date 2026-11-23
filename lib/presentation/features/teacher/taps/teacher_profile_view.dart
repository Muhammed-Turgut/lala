import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';

class TeacherProfileView extends StatefulWidget {
  const TeacherProfileView({super.key});

  @override
  State<TeacherProfileView> createState() => _TeacherProfileViewState();
}

class _TeacherProfileViewState extends State<TeacherProfileView> {
  bool _quietHoursEnabled = true;

  Future<void> _handleSignOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        context.go('/login');
      }
    } catch (e) {
      if (mounted) {
        CommonMessageBar.showError(
          context,
          'Çıkış yapılırken bir hata oluştu: ${e.toString()}',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final teacherName = user?.displayName ?? 'Canan Arslan';
    final teacherEmail = user?.email ?? 'canan.arslan@okul.k12.tr';

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Öğretmen Profili',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Sora',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProfileHeader(teacherName, teacherEmail),
            const SizedBox(height: 20),
            _buildConsultationHoursCard(),
            const SizedBox(height: 16),
            _buildSettingsCard(),
            const SizedBox(height: 24),
            CustomButton(
              onPressButton: _handleSignOut,
              height: 48,
              backgroundColor: Colors.white,
              foregroundColor: AppColors.turkishColor,
              borderColor: AppColors.turkishBorderColor,
              child: const Text(
                'Güvenli Çıkış Yap',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Sora',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(String name, String email) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.secondaryColor,
            child: Text(
              name.isNotEmpty ? name[0] : 'Ö',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: 'Sora',
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Sora',
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Sınıf Öğretmeni (4-A) · Atatürk İlkokulu',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontFamily: 'Sora',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryColor,
                    fontFamily: 'Sora',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsultationHoursCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Veli Görüşme Saatleri',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Sora',
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(Icons.calendar_month, size: 18, color: AppColors.secondaryColor),
              SizedBox(width: 8),
              Text(
                'Salı & Perşembe: 14:30 - 15:30',
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: 'Sora',
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Veliler bu saat dilimlerinde randevu talep edebilirler.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontFamily: 'Sora',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: [
          SwitchListTile(
            title: const Text(
              'Sessiz Saatler (21:00 - 07:00)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFamily: 'Sora',
              ),
            ),
            subtitle: const Text(
              'Mesai saatleri dışında bildirimleri sessize alır',
              style: TextStyle(fontSize: 12, fontFamily: 'Sora'),
            ),
            activeThumbColor: AppColors.secondaryColor,
            value: _quietHoursEnabled,
            onChanged: (val) {
              setState(() {
                _quietHoursEnabled = val;
              });
            },
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.lock_outline, size: 20),
            title: const Text(
              'Şifre Değiştir',
              style: TextStyle(fontSize: 14, fontFamily: 'Sora'),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.help_outline, size: 20),
            title: const Text(
              'Yardım ve Destek',
              style: TextStyle(fontSize: 14, fontFamily: 'Sora'),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
