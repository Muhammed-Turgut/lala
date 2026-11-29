import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/data/services/parent_auth_service.dart';
import 'package:lala/data/services/profile_service.dart';
import 'package:lala/data/services/teacher_auth_service.dart';
import 'package:lala/presentation/view_models/attendance_view_model.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/view_models/notification_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/view_models/schedule_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_edit_icon_button.dart';
import 'package:lala/presentation/widgets/common/custom_switch.dart';
import 'package:lala/presentation/widgets/common/delete_account_dialog.dart';
import 'package:lala/presentation/widgets/dialogs/join_class_dialog.dart';
import 'package:provider/provider.dart';

class ParentProfileView extends StatefulWidget {
  const ParentProfileView({super.key});

  @override
  State<ParentProfileView> createState() => _ParentProfileViewState();
}

class _ParentProfileViewState extends State<ParentProfileView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        context.read<ParentProfileViewModel>().initialize(user.uid);
      }
    });
  }

  void _showInviteCoParentDialog(
    BuildContext context,
    ParentProfileState profileState,
  ) {
    final activeClass = profileState.selectedClass;
    final inviteCode = (activeClass?.inviteCode != null &&
            activeClass!.inviteCode!.trim().isNotEmpty)
        ? activeClass.inviteCode!.trim()
        : null;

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
                'Eş / İkincil Veli Davet Et',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                inviteCode != null
                    ? 'Aşağıdaki sınıf davet kodunu eşinizle paylaşın. Eşiniz kendi veli hesabından "Davet Kodu Gir" ekranında bu kodu girip çocuğunuzu seçerek aynı sınıfa bağlanabilir.'
                    : 'Önce çocuğunuzu bir sınıfa bağladığınızda, sınıfın paylaşılabilir davet kodu burada görüntülenecektir.',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Sora',
                  color: Colors.black54,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.purpleColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.purpleBorderColor,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    inviteCode != null
                        ? 'SINIF KODU: $inviteCode'
                        : 'ÖNCE ÖĞRENCİ BAĞLAYIN',
                    style: const TextStyle(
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
                onPressButton: () async {
                  if (inviteCode != null) {
                    await Clipboard.setData(ClipboardData(text: inviteCode));
                  }
                  if (!dialogContext.mounted) return;
                  Navigator.of(dialogContext).pop();
                  if (context.mounted && inviteCode != null) {
                    CommonMessageBar.showError(
                      context,
                      'Sınıf davet kodu ($inviteCode) panoya kopyalandı.',
                    );
                  }
                },
                child: Text(
                  inviteCode != null ? 'Kodu Kopyala & Kapat' : 'Tamam',
                  style: const TextStyle(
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

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.scaffoldColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.borderColor, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                body,
                style: const TextStyle(
                  fontSize: 13,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              CustomButton(
                borderRadius: 14,
                borderColor: AppColors.activeBorderColor,
                borderWidth: 2,
                backgroundColor: AppColors.secondaryColor,
                vertical: 8,
                onPressButton: () => Navigator.of(dialogContext).pop(),
                child: const Text(
                  'Kapat',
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

  void _resetSessionViewModels(BuildContext context) {
    context.read<ParentProfileViewModel>().reset();
    context.read<TeacherProfileViewModel>().reset();
    context.read<ChatViewModel>().reset();
    context.read<ClassViewModel>().reset();
    context.read<CurriculumViewModel>().reset();
    context.read<ScheduleViewModel>().reset();
    context.read<AttendanceViewModel>().reset();
  }

  Future<void> _showDeleteConfirmationDialog(BuildContext context) async {
    final confirmed = await DeleteAccountDialog.show(context);

    if (confirmed == true && context.mounted) {
      try {
        final parentAuthService = context.read<ParentAuthService>();
        final teacherAuthService = context.read<TeacherAuthService>();
        final profileService = context.read<ProfileService>();
        final notificationVm = context.read<NotificationViewModel>();
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null) {
          final parentDoc =
              await profileService.getParentProfile(currentUser.uid);
          await notificationVm.unbindAndCleanup();
          if (context.mounted) {
            _resetSessionViewModels(context);
          }
          if (parentDoc != null) {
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
    final parentVm = context.watch<ParentProfileViewModel>();
    final profileState = parentVm.state;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  CustomEditIconButton(
                    onTap: () => context.push('/parent_edit_profile'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildParentHeaderCard(user, profileState),
              const SizedBox(height: 24),
              _buildChildrenSection(context, parentVm, profileState),
              const SizedBox(height: 24),
              _buildPreferencesSection(parentVm, profileState),
              const SizedBox(height: 24),
              _buildSupportSection(context),
              const SizedBox(height: 24),
              _buildAccountActionsSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParentHeaderCard(User? user, ParentProfileState profileState) {
    final parent = profileState.parent;
    final photoUrl = (parent?.photoUrl != null &&
            parent!.photoUrl!.trim().isNotEmpty)
        ? parent.photoUrl!.trim()
        : user?.photoURL;
    final emailText = (parent?.email.isNotEmpty == true)
        ? parent!.email
        : (user?.email ?? '');
    final phoneText = parent?.phoneNumber?.trim() ?? '';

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
          if (photoUrl != null && photoUrl.isNotEmpty)
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.secondaryColor, width: 2.5),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.activeBorderColor,
                    offset: Offset(2, 2),
                    blurRadius: 0,
                  ),
                ],
                image: DecorationImage(
                  image: NetworkImage(photoUrl),
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.inactiveBorder,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.secondaryColor, width: 2.5),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.secondaryColor,
                    offset: Offset(2, 2),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: SvgPicture.asset(
                  AppAssets.defaultUserIcon,
                  width: 32,
                  height: 32,
                ),
              ),
            ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profileState.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
                if (emailText.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    emailText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontFamily: 'Sora',
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (phoneText.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    phoneText,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontFamily: 'Sora',
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Veli Hesabı · ${profileState.children.length} Öğrenci Bağlı',
                    style: const TextStyle(
                      fontSize: 10.5,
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

  Widget _buildChildrenSection(
    BuildContext context,
    ParentProfileViewModel parentVm,
    ParentProfileState profileState,
  ) {
    final children = profileState.children;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Çocuklarım ve Öğrenci Yönetimi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        if (children.isEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderColor, width: 2),
            ),
            child: const Text(
              'Henüz hesabınıza bağlı öğrenci bulunmuyor. Aşağıdaki "Öğrenci Kodu Ekleyin" butonuyla öğretmeninizden aldığınız sınıf davet kodunu girebilirsiniz.',
              style: TextStyle(
                fontSize: 12.5,
                fontFamily: 'Sora',
                color: Colors.black54,
                height: 1.35,
              ),
            ),
          )
        else
          ...children.asMap().entries.map((entry) {
            final index = entry.key;
            final StudentModel student = entry.value;
            final isSelected = index == profileState.safeSelectedIndex;
            final cls = student.classId != null
                ? profileState.classesById[student.classId!]
                : null;
            final schoolName = student.schoolName ?? cls?.schoolName;
            final classLabel = profileState.formatStudentClassLabel(student);
            final subtitle =
                (schoolName != null && schoolName.trim().isNotEmpty)
                    ? '$classLabel · ${schoolName.trim()}'
                    : classLabel;
            final initial = student.firstName.trim().isNotEmpty
                ? student.firstName.trim()[0].toUpperCase()
                : 'Ö';

            return GestureDetector(
              onTap: () {
                parentVm.selectStudent(index);
                context.push('/student_detail_edit', extra: student);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.activeBorderColor
                        : AppColors.borderColor,
                    width: isSelected ? 2.5 : 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isSelected
                          ? AppColors.activeBorderColor
                          : AppColors.borderColor,
                      offset: const Offset(2, 2),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  student.fullName,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  context.push(
                                    '/student_detail_edit',
                                    extra: student,
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.purpleColor.withAlpha(20),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.purpleBorderColor,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.edit_note_rounded,
                                        size: 16,
                                        color: AppColors.purpleBorderColor,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Düzenle',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          fontFamily: 'Sora',
                                          color: AppColors.purpleBorderColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontFamily: 'Sora',
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (student.studentNo != null &&
                              student.studentNo!.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Öğrenci No: ${student.studentNo}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontFamily: 'Sora',
                                color: AppColors.activeBorderColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          if (student.allergies != null &&
                              student.allergies!.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Alerji: ${student.allergies}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontFamily: 'Sora',
                                color: AppColors.activeBorderColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                          if (student.emergencyPhone != null &&
                              student.emergencyPhone!.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              'İkincil İletişim: ${student.emergencyPhone}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontFamily: 'Sora',
                                color: Colors.black54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (isSelected)
                      SvgPicture.asset(
                        AppAssets.okIcon,
                        width: 20,
                        height: 20,
                        colorFilter: const ColorFilter.mode(
                          AppColors.approveColor,
                          BlendMode.srcIn,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: CustomButton(
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                borderRadius: 14,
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
                vertical: 6,
                onPressButton: () => JoinClassDialog.show(context),
                child: const Text(
                  'Öğrenci Kodu Ekleyin',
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
                onPressButton: () =>
                    _showInviteCoParentDialog(context, profileState),
                child: const Text(
                  'Eş Davet Et',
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

  Widget _buildPreferencesSection(
    ParentProfileViewModel parentVm,
    ParentProfileState profileState,
  ) {
    final prefs = profileState.preferences;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Akıllı Bildirim ve Sessiz Saat Ayarları',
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
                subtitle:
                    'Akşam 20:00 ve sabah 07:30 ders programına göre çanta hazırlığı uyarısı',
                iconAsset: AppAssets.schoolBagIcon,
                value: prefs.smartBagNotification,
                onChanged: (val) {
                  parentVm.updatePreferences(
                    prefs.copyWith(smartBagNotification: val),
                  );
                },
              ),
              const Divider(height: 20),
              _buildPreferenceSwitch(
                title: 'Anlık Yoklama Bildirimi',
                subtitle:
                    'Çocuğunuzun derse/okula gelmeme durumunda anında bildirim uyarısı',
                iconAsset: AppAssets.reminderBellIcon,
                value: prefs.attendanceInstantAlert,
                onChanged: (val) {
                  parentVm.updatePreferences(
                    prefs.copyWith(attendanceInstantAlert: val),
                  );
                },
              ),
              const Divider(height: 20),
              _buildPreferenceSwitch(
                title: 'Sessiz Saatler (Rahatsız Etme)',
                subtitle:
                    'Gece ${prefs.quietHoursStart} - ${prefs.quietHoursEnd} arası öğretmen ve sınıf mesajlarını sessize al',
                iconAsset: AppAssets.nightIcon,
                value: prefs.quietHoursEnabled,
                onChanged: (val) {
                  parentVm.updatePreferences(
                    prefs.copyWith(quietHoursEnabled: val),
                  );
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
                style: const TextStyle(
                  fontSize: 11,
                  fontFamily: 'Sora',
                  color: Colors.black54,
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

  Widget _buildSupportSection(BuildContext context) {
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
                title: 'Sıkça Sorulan Sorular (SSS) & Yardım',
                iconAsset: AppAssets.questionMarkIcon,
                onTap: () => _showInfoDialog(
                  context,
                  'SSS & Yardım',
                  'Öğretmeninizden aldığınız sınıf davet kodu ile çocuğunuzu sınıfa bağlayabilir; ders programını, MEB ünite kazanımlarını, ödevleri ve yoklama durumunu canlı olarak takip edebilirsiniz.',
                ),
              ),
              const Divider(height: 16),
              _buildSupportTile(
                title: 'Gizlilik Politikası & KVKK Metni',
                iconAsset: AppAssets.securityIcon,
                onTap: () => _showInfoDialog(
                  context,
                  'Gizlilik & KVKK',
                  'Lala üzerindeki veli, öğretmen ve öğrenci verileri 6698 sayılı KVKK kapsamında yalnızca yetkili sınıf öğretmeni ve bağlı veli tarafından erişilebilecek şekilde korunmaktadır.',
                ),
              ),
              const Divider(height: 16),
              _buildSupportTile(
                title: 'Lala Versiyonu · v1.0.0 (Build 2026.11)',
                iconAsset: AppAssets.versionIcon,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSupportTile({
    required String title,
    required String iconAsset,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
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
        ],
      ),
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
              await context.read<NotificationViewModel>().unbindAndCleanup();
              if (context.mounted) {
                _resetSessionViewModels(context);
              }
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
