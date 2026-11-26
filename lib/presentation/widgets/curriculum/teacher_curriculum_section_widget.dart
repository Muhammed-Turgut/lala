import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_join_request_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/curriculum_progress_model.dart';
import 'package:lala/core/models/curriculum_unit_model.dart';
import 'package:lala/presentation/features/teacher/views/teacher_curriculum_roadmap_view.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_switch.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:lala/presentation/widgets/curriculum/curriculum_path_widget.dart';
import 'package:lala/presentation/widgets/curriculum/curriculum_subject_selector.dart';
import 'package:lala/presentation/widgets/curriculum/curriculum_unit_header_widget.dart';
import 'package:provider/provider.dart';

class TeacherCurriculumSectionWidget extends StatelessWidget {
  const TeacherCurriculumSectionWidget({
    super.key,
    required this.selectedClass,
    this.isFullPage = false,
  });

  final ClassModel? selectedClass;
  final bool isFullPage;

  void _navigateToTeacherRoadmap(BuildContext context) {
    try {
      context.push('/teacher_curriculum_roadmap');
    } catch (_) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const TeacherCurriculumRoadmapView(),
        ),
      );
    }
  }

  String _resolveActorName(BuildContext context, User? user) {
    final teacher = context.read<TeacherProfileViewModel>().state.teacher;
    if (teacher != null && teacher.fullName.isNotEmpty) {
      return teacher.fullName;
    }
    return user?.displayName ?? 'Öğretmen';
  }

  void _showUnitEditorSheet(
    BuildContext context, {
    CurriculumUnitModel? existingUnit,
  }) {
    final titleController =
        TextEditingController(text: existingUnit?.title ?? '');
    final descController =
        TextEditingController(text: existingUnit?.description ?? '');
    bool isChest = existingUnit?.isChestUnit ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final insets = MediaQuery.of(sheetContext).viewInsets.bottom;
            final padBottom = MediaQuery.of(sheetContext).padding.bottom;

            return Container(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                insets > 0 ? insets + 16 : padBottom + 16,
              ),
              decoration: const BoxDecoration(
                color: AppColors.scaffoldColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                border: Border(
                  top: BorderSide(color: AppColors.activeBorderColor, width: 3),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        existingUnit == null
                            ? 'Müfredata Yeni Konu Ekle'
                            : 'Konuyu Düzenle',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(sheetContext).pop(),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: SvgPicture.asset(
                            AppAssets.cancelIcon,
                            width: 18,
                            height: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: titleController,
                    labelText: 'Ünite / Konu Başlığı',
                    hintText: 'Örn: Kesirlerle Toplama ve Çıkarma',
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: descController,
                    labelText: 'Kazanım Açıklaması (Opsiyonel)',
                    hintText: 'Örn: Paydaları eşit kesirlerle işlemler yapar.',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kontrol Sandığı (Ödül Noktası)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Sora',
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              'Ünite sonu değerlendirme sandığı olarak gösterilir.',
                              style: TextStyle(
                                fontSize: 11,
                                fontFamily: 'Sora',
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CustomSwitch(
                        value: isChest,
                        onChanged: (val) => setModalState(() => isChest = val),
                      ),
                    ],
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
                    onPressButton: () async {
                      final title = titleController.text.trim();
                      if (title.isEmpty) {
                        CommonMessageBar.showError(
                          context,
                          'Lütfen konu başlığını girin.',
                        );
                        return;
                      }
                      final user = FirebaseAuth.instance.currentUser;
                      if (user == null) return;
                      final actorName = _resolveActorName(context, user);

                      final ok = await context
                          .read<CurriculumViewModel>()
                          .addOrUpdateUnit(
                            existingUnitId: existingUnit?.id,
                            title: title,
                            description: descController.text,
                            isChestUnit: isChest,
                            actorUid: user.uid,
                            actorName: actorName,
                          );

                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      if (context.mounted) {
                        CommonMessageBar.showError(
                          context,
                          ok
                              ? (existingUnit == null
                                  ? 'Konu müfredat yoluna eklendi.'
                                  : 'Konu güncellendi.')
                              : 'İşlem sırasında yetki veya bağlantı hatası oluştu.',
                        );
                      }
                    },
                    child: Text(
                      existingUnit == null
                          ? '+ Konuyu Yola Ekle'
                          : 'Değişiklikleri Kaydet',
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
            );
          },
        );
      },
    );
  }

  void _showNodeActionSheet(
    BuildContext context, {
    required CurriculumNodeItem nodeItem,
    required bool canEdit,
    required int totalCount,
    required int indexInList,
  }) {
    final unit = nodeItem.unit;
    final status = nodeItem.status;
    int selectedStars = unit.stars.clamp(1, 3);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final padBottom = MediaQuery.of(sheetContext).padding.bottom;

            return Container(
              padding: EdgeInsets.fromLTRB(20, 20, 20, padBottom + 20),
              decoration: const BoxDecoration(
                color: AppColors.scaffoldColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                border: Border(
                  top: BorderSide(color: AppColors.secondaryColor, width: 3),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: status == CurriculumNodeStatus.completed
                              ? AppColors.approveColor
                              : (status == CurriculumNodeStatus.active
                                  ? AppColors.secondaryColor
                                  : AppColors.inactiveBorder),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          status == CurriculumNodeStatus.completed
                              ? 'TAMAMLANDI'
                              : (status == CurriculumNodeStatus.active
                                  ? 'AKTİF KONU'
                                  : 'SIRADAKİ / KİLİTLİ'),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: status == CurriculumNodeStatus.locked
                                ? Colors.black54
                                : Colors.white,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(sheetContext).pop(),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: SvgPicture.asset(
                            AppAssets.cancelIcon,
                            width: 18,
                            height: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    unit.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.black87,
                    ),
                  ),
                  if (unit.description != null &&
                      unit.description!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      unit.description!,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Sora',
                        color: Colors.black54,
                      ),
                    ),
                  ],
                  if (unit.updatedByName != null &&
                      unit.updatedByName!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Son düzenleyen: ${unit.updatedByName}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Sora',
                        color: Colors.black54,
                      ),
                    ),
                  ],
                  if (canEdit) ...[
                    const Divider(height: 24),
                    if (status != CurriculumNodeStatus.completed &&
                        !unit.isChestUnit) ...[
                      const Text(
                        'Sınıf Kazanım Yıldızı:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(3, (i) {
                          final starVal = i + 1;
                          final filled = starVal <= selectedStars;
                          return GestureDetector(
                            onTap: () =>
                                setModalState(() => selectedStars = starVal),
                            child: Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: SvgPicture.asset(
                                filled
                                    ? AppAssets.starIcon
                                    : AppAssets.starEmptyIcon,
                                width: 30,
                                height: 30,
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (status != CurriculumNodeStatus.completed)
                      CustomButton(
                        borderRadius: 16,
                        borderColor: AppColors.approveBorderColor,
                        borderWidth: 2,
                        backgroundColor: AppColors.approveColor,
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.approveBorderColor,
                            offset: Offset(2, 2),
                            blurRadius: 0,
                          ),
                        ],
                        onPressButton: () async {
                          final user = FirebaseAuth.instance.currentUser;
                          if (user == null) return;
                          final actorName = _resolveActorName(context, user);
                          final ok = await context
                              .read<CurriculumViewModel>()
                              .markUnitCompleted(
                                unitId: unit.id,
                                actorUid: user.uid,
                                actorName: actorName,
                                stars: selectedStars,
                              );
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                          if (context.mounted && ok) {
                            CommonMessageBar.showError(
                              context,
                              'Konu tamamlandı! Sınıf bir sonraki konuya ilerledi.',
                            );
                          }
                        },
                        child: const Text(
                          'Konuyu Tamamlandı İşaretle',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.white,
                          ),
                        ),
                      )
                    else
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
                        onPressButton: () async {
                          final user = FirebaseAuth.instance.currentUser;
                          if (user == null) return;
                          final actorName = _resolveActorName(context, user);
                          final ok = await context
                              .read<CurriculumViewModel>()
                              .reopenUnit(
                                unitId: unit.id,
                                actorUid: user.uid,
                                actorName: actorName,
                              );
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                          if (context.mounted && ok) {
                            CommonMessageBar.showError(
                              context,
                              'Konu yeniden aktif edildi.',
                            );
                          }
                        },
                        child: const Text(
                          'Konuyu Yeniden Aç (Aktif Yap)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.white,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (indexInList > 0)
                          Expanded(
                            child: CustomButton(
                              borderRadius: 14,
                              borderColor: AppColors.borderColor,
                              borderWidth: 2,
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black87,
                              vertical: 8,
                              onPressButton: () async {
                                final user = FirebaseAuth.instance.currentUser;
                                if (user == null) return;
                                await context
                                    .read<CurriculumViewModel>()
                                    .moveUnit(
                                      unitId: unit.id,
                                      delta: -1,
                                      actorUid: user.uid,
                                      actorName:
                                          _resolveActorName(context, user),
                                    );
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                              child: const Text(
                                'Yukarı Taşı',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                ),
                              ),
                            ),
                          ),
                        if (indexInList > 0 && indexInList < totalCount - 1)
                          const SizedBox(width: 8),
                        if (indexInList < totalCount - 1)
                          Expanded(
                            child: CustomButton(
                              borderRadius: 14,
                              borderColor: AppColors.borderColor,
                              borderWidth: 2,
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black87,
                              vertical: 8,
                              onPressButton: () async {
                                final user = FirebaseAuth.instance.currentUser;
                                if (user == null) return;
                                await context
                                    .read<CurriculumViewModel>()
                                    .moveUnit(
                                      unitId: unit.id,
                                      delta: 1,
                                      actorUid: user.uid,
                                      actorName:
                                          _resolveActorName(context, user),
                                    );
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                              child: const Text(
                                'Aşağı Taşı',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            borderRadius: 14,
                            borderColor: AppColors.purpleBorderColor,
                            borderWidth: 2,
                            backgroundColor: AppColors.purpleColor,
                            vertical: 8,
                            onPressButton: () {
                              Navigator.of(sheetContext).pop();
                              _showUnitEditorSheet(
                                context,
                                existingUnit: unit,
                              );
                            },
                            child: const Text(
                              'Düzenle',
                              style: TextStyle(
                                fontSize: 12.5,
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
                            borderRadius: 14,
                            borderColor: AppColors.turkishBorderColor,
                            borderWidth: 2,
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.turkishColor,
                            vertical: 8,
                            onPressButton: () async {
                              final user = FirebaseAuth.instance.currentUser;
                              if (user == null) return;
                              final ok = await context
                                  .read<CurriculumViewModel>()
                                  .deleteUnit(
                                    unitId: unit.id,
                                    actorUid: user.uid,
                                    actorName: _resolveActorName(context, user),
                                  );
                              if (sheetContext.mounted) {
                                Navigator.of(sheetContext).pop();
                              }
                              if (context.mounted && ok) {
                                CommonMessageBar.showError(
                                  context,
                                  'Konu silindi.',
                                );
                              }
                            },
                            child: const Text(
                              'Sil',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Sora',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCourseAssignmentsSheet(BuildContext context) {
    final customCourseController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final insets = MediaQuery.of(sheetContext).viewInsets.bottom;
        final padBottom = MediaQuery.of(sheetContext).padding.bottom;

        return Consumer<CurriculumViewModel>(
          builder: (ctx, vm, _) {
            final user = FirebaseAuth.instance.currentUser;
            final assignments = vm.state.assignments;

            return Container(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                insets > 0 ? insets + 16 : padBottom + 16,
              ),
              decoration: const BoxDecoration(
                color: AppColors.scaffoldColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                border: Border(
                  top: BorderSide(color: AppColors.purpleBorderColor, width: 3),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Dersler ve Öğretmen Atamaları',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(sheetContext).pop(),
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: SvgPicture.asset(
                              AppAssets.cancelIcon,
                              width: 18,
                              height: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Sınıf öğretmeni olarak dersleri kendinize alabilir, boşa çıkararak branş öğretmenine açabilir veya sınıfa özel ders ekleyebilirsiniz.',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontFamily: 'Sora',
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: assignments.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final a = assignments[i];
                          final isMine =
                              user != null && a.teacherUid == user.uid;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.borderColor,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        a.weeklyHours != null
                                            ? '${a.displayName} (${a.weeklyHours} Saat)'
                                            : a.displayName,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          fontFamily: 'Sora',
                                          color: Colors.black87,
                                        ),
                                      ),
                                      Text(
                                        a.hasTeacher
                                            ? 'Öğretmen: ${a.teacherName}'
                                            : 'Öğretmen bekleniyor',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'Sora',
                                          color: a.hasTeacher
                                              ? Colors.black54
                                              : AppColors.activeBorderColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                CustomButton(
                                  minimumSize: const Size(0, 30),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  borderRadius: 12,
                                  borderColor: isMine
                                      ? AppColors.borderColor
                                      : AppColors.approveBorderColor,
                                  borderWidth: 2,
                                  backgroundColor: isMine
                                      ? Colors.white
                                      : AppColors.approveColor,
                                  foregroundColor:
                                      isMine ? Colors.black87 : Colors.white,
                                  vertical: 4,
                                  horizontal: 10,
                                  onPressButton: user == null
                                      ? null
                                      : () async {
                                          if (isMine) {
                                            await vm.assignTeacher(
                                              assignment: a,
                                              teacherUid: null,
                                              teacherName: null,
                                              actorUid: user.uid,
                                            );
                                          } else {
                                            await vm.assignTeacher(
                                              assignment: a,
                                              teacherUid: user.uid,
                                              teacherName: _resolveActorName(
                                                context,
                                                user,
                                              ),
                                              actorUid: user.uid,
                                            );
                                          }
                                        },
                                  child: Text(
                                    isMine ? 'Boşa Çıkar' : 'Üstlen',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Sora',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(height: 24),
                    const Text(
                      'Sınıfa Özel Ders Ekle',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: customCourseController,
                            hintText: 'Örn: Robotik Kodlama, Almanca',
                            labelText: 'Özel Ders Adı',
                          ),
                        ),
                        const SizedBox(width: 10),
                        CustomButton(
                          borderRadius: 14,
                          borderColor: AppColors.purpleBorderColor,
                          borderWidth: 2,
                          backgroundColor: AppColors.purpleColor,
                          vertical: 14,
                          horizontal: 14,
                          onPressButton: user == null
                              ? null
                              : () async {
                                  final name =
                                      customCourseController.text.trim();
                                  if (name.isEmpty) return;
                                  final ok = await vm.addCustomCourse(
                                    courseName: name,
                                    actorUid: user.uid,
                                    assignedTeacherUid: user.uid,
                                    assignedTeacherName:
                                        _resolveActorName(context, user),
                                  );
                                  if (ok) {
                                    customCourseController.clear();
                                    if (context.mounted) {
                                      CommonMessageBar.showError(
                                        context,
                                        '$name özel dersi eklendi.',
                                      );
                                    }
                                  }
                                },
                          child: const Text(
                            '+ Ekle',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (selectedClass == null) return const SizedBox.shrink();

    final curriculumVm = context.watch<CurriculumViewModel>();
    final state = curriculumVm.state;
    final user = FirebaseAuth.instance.currentUser;
    final currentUid = user?.uid;

    final canManage = curriculumVm.canManageAssignments(currentUid);
    final canEdit = curriculumVm.canEditSelectedCourse(currentUid);
    final pendingRequests = state.pendingJoinRequests;
    final selectedAssignment = state.selectedAssignment;
    final nodes = state.nodes;

    if (!isFullPage) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Müfredat Yolu',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              GestureDetector(
                onTap: () => _navigateToTeacherRoadmap(context),
                child: const Text(
                  'Haritayı Aç ➔',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: AppColors.secondaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _navigateToTeacherRoadmap(context),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.secondaryColor,
                  width: 2.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.activeBorderColor,
                    offset: Offset(3, 3),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ders Yol Haritası',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${state.assignments.length} Ders · Müfredat İlerleme Takibi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Sora',
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  CustomButton(
                    height: 46,
                    borderRadius: 24,
                    backgroundColor: AppColors.secondaryColor,
                    borderColor: AppColors.activeBorderColor,
                    borderWidth: 2,
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.activeBorderColor,
                        offset: Offset(2, 2),
                        blurRadius: 0,
                      ),
                    ],
                    onPressButton: () => _navigateToTeacherRoadmap(context),
                    child: const Text(
                      'Müfredat Yol Haritasını Aç',
                      style: TextStyle(
                        fontSize: 15,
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
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Sınıf öğretmeni için bekleyen branş öğretmeni katılım başvuruları
        if (canManage && pendingRequests.isNotEmpty) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.purpleBorderColor, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.purpleBorderColor,
                  offset: Offset(2, 2),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bekleyen Branş Öğretmeni Başvuruları (${pendingRequests.length})',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: AppColors.purpleColor,
                  ),
                ),
                const SizedBox(height: 10),
                ...pendingRequests.map(
                  (req) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${req.teacherName} · ${req.courseDisplayName}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        CustomButton(
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          borderRadius: 10,
                          borderColor: AppColors.approveBorderColor,
                          borderWidth: 2,
                          backgroundColor: AppColors.approveColor,
                          vertical: 4,
                          horizontal: 10,
                          onPressButton: currentUid == null
                              ? null
                              : () async {
                                  await curriculumVm.resolveJoinRequest(
                                    request: req,
                                    decision: JoinRequestStatus.approved,
                                    actorUid: currentUid,
                                  );
                                },
                          child: const Text(
                            'Onayla',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        CustomButton(
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          borderRadius: 10,
                          borderColor: AppColors.turkishBorderColor,
                          borderWidth: 2,
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.turkishColor,
                          vertical: 4,
                          horizontal: 10,
                          onPressButton: currentUid == null
                              ? null
                              : () async {
                                  await curriculumVm.resolveJoinRequest(
                                    request: req,
                                    decision: JoinRequestStatus.rejected,
                                    actorUid: currentUid,
                                  );
                                },
                          child: const Text(
                            'Reddet',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Başlık + Ders Atamaları Butonu
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Müfredat Yolu',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    canManage
                        ? 'Sınıf Öğretmeni · Tüm branşları düzenleyebilirsiniz'
                        : (canEdit
                            ? 'Branş Öğretmeni · Dersinizi yönetebilirsiniz'
                            : 'Diğer branş dersi · Salt okunur görünüm'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Sora',
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            if (canManage)
              CustomButton(
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                borderRadius: 14,
                borderColor: AppColors.purpleBorderColor,
                borderWidth: 2,
                backgroundColor: Colors.white,
                foregroundColor: AppColors.purpleColor,
                vertical: 4,
                horizontal: 12,
                onPressButton: () => _showCourseAssignmentsSheet(context),
                child: const Text(
                  'Ders & Branş Atama',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Ders Seçici Çipleri
        CurriculumSubjectSelector(
          assignments: state.assignments,
          selectedCourseKey: state.selectedCourseKey,
          onCourseSelected: (course) {
            curriculumVm.selectCourse(course.courseKey);
          },
        ),
        const SizedBox(height: 14),

        // Üst Duolingo Ünite Bandı
        CurriculumUnitHeaderWidget(
          assignment: selectedAssignment,
          activeNode: state.activeNode,
          progressPercent: state.progressPercent,
          isAllCompleted: state.isCurriculumCompleted,
          totalUnitCount: nodes.length,
          lastUpdatedByName: state.progress?.updatedByName,
        ),
        const SizedBox(height: 12),

        // Düzenleme Aksiyon Çubuğu
        if (canEdit) ...[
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
                  onPressButton: () => _showUnitEditorSheet(context),
                  child: const Text(
                    '+ Konu Ekle',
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
                  borderColor: AppColors.borderColor,
                  borderWidth: 2,
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.borderColor,
                      offset: Offset(2, 2),
                      blurRadius: 0,
                    ),
                  ],
                  vertical: 6,
                  isLoading: state.isSaving,
                  onPressButton: state.isSaving || currentUid == null
                      ? null
                      : () async {
                          final seeded = await curriculumVm.applyMebTemplate(
                            actorUid: currentUid,
                            actorName: _resolveActorName(context, user),
                          );
                          if (context.mounted) {
                            CommonMessageBar.showError(
                              context,
                              seeded
                                  ? 'MEB ${selectedClass!.gradeLevel}. sınıf müfredat şablonu yüklendi!'
                                  : 'Bu ders için hazır şablon bulunmuyor; "+ Konu Ekle" ile oluşturabilirsiniz.',
                            );
                          }
                        },
                  child: const Text(
                    'MEB Şablonundan Yükle',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],

        // Kıvrımlı Duolingo Yolu veya Boş Durum
        if (nodes.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderColor, width: 2),
            ),
            child: Text(
              canEdit
                  ? 'Bu derse henüz ünite eklenmedi. "MEB Şablonundan Yükle" veya "+ Konu Ekle" butonunu kullanabilirsiniz.'
                  : (selectedAssignment?.hasTeacher == true
                      ? '${selectedAssignment!.teacherName} tarafından henüz müfredat konusu eklenmedi.'
                      : 'Bu ders için henüz branş öğretmeni atanmadı (Öğretmen bekleniyor).'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                fontFamily: 'Sora',
                color: Colors.black54,
              ),
            ),
          )
        else
          CurriculumPathWidget(
            nodes: nodes,
            colorKey: selectedAssignment?.colorKey ??
                selectedAssignment?.displayName ??
                'default',
            onNodeTap: (nodeItem) {
              final idx =
                  nodes.indexWhere((e) => e.unit.id == nodeItem.unit.id);
              _showNodeActionSheet(
                context,
                nodeItem: nodeItem,
                canEdit: canEdit,
                totalCount: nodes.length,
                indexInList: idx,
              );
            },
          ),
      ],
    );
  }
}
