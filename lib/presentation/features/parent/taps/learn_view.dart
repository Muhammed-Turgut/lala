import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/curriculum_progress_model.dart';
import 'package:lala/presentation/features/parent/views/curriculum_roadmap_view.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/student_selector_widget.dart';
import 'package:lala/presentation/widgets/curriculum/curriculum_subject_selector.dart';
import 'package:lala/presentation/widgets/curriculum/curriculum_unit_header_widget.dart';
import 'package:lala/presentation/widgets/dialogs/join_class_dialog.dart';
import 'package:provider/provider.dart';

class ParentLearnView extends StatefulWidget {
  const ParentLearnView({super.key});

  @override
  State<ParentLearnView> createState() => _ParentLearnViewState();
}

class _ParentLearnViewState extends State<ParentLearnView> {
  String? _lastBoundClassId;

  void _ensureCurriculumBound(ClassModel? selectedClass) {
    if (selectedClass == null || selectedClass.id.isEmpty) return;
    if (_lastBoundClassId == selectedClass.id) return;
    _lastBoundClassId = selectedClass.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CurriculumViewModel>().bindToClass(selectedClass);
    });
  }

  void _navigateToRoadmap(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CurriculumRoadmapView(),
      ),
    );
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Güncel Dönem';
    return '${dt.day.toString().padLeft(2, '0')}.'
        '${dt.month.toString().padLeft(2, '0')}.'
        '${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final parentVm = context.watch<ParentProfileViewModel>();
    final profileState = parentVm.state;
    final curriculumVm = context.watch<CurriculumViewModel>();
    final cState = curriculumVm.state;

    _ensureCurriculumBound(profileState.selectedClass);

    final selectedStudent = profileState.selectedStudent;
    final selectedAssignment = cState.selectedAssignment;
    final nodes = cState.nodes;

    final completedGains = nodes
        .where(
          (n) =>
              n.status == CurriculumNodeStatus.completed &&
              !n.unit.isChestUnit,
        )
        .map((n) {
      final stars = n.unit.stars;
      return '${n.unit.title} ($stars/3 Yıldız)';
    }).toList();

    final activeNode = cState.activeNode;
    final focusTopics = <String>[];
    if (!cState.isCurriculumCompleted && activeNode != null) {
      if (activeNode.unit.isChestUnit) {
        focusTopics.add('${activeNode.unit.title} (Pekiştirme Etkinliği)');
      } else {
        focusTopics.add('${activeNode.unit.title} (Şu An İşleniyor)');
        final desc = activeNode.unit.description?.trim() ?? '';
        if (desc.isNotEmpty) {
          focusTopics.add(desc);
        }
      }
    }

    final teacherName = selectedAssignment?.hasTeacher == true
        ? selectedAssignment!.teacherName!
        : 'Öğretmen Ataması Bekleniyor';
    final teacherBranch = selectedAssignment != null
        ? '${selectedAssignment.displayName} Dersi'
        : 'Ders Bilgisi';
    final noteDate = _formatDate(cState.progress?.updatedAt);

    final String teacherNote;
    if (cState.isCurriculumCompleted) {
      teacherNote =
          '${selectedAssignment?.displayName ?? "Bu ders"} müfredatındaki tüm ünite kazanımları tamamlandı. Genel tekrar çalışmalarıyla konuları pekiştirebilirsiniz.';
    } else if (activeNode != null) {
      final desc = activeNode.unit.description?.trim() ?? '';
      teacherNote = desc.isNotEmpty
          ? 'Sınıfta şu an "${activeNode.unit.title}" konusu işleniyor. Kazanım odağı: $desc'
          : 'Sınıfta şu an "${activeNode.unit.title}" ünitesi işlenmektedir. Günlük kısa tekrarlarla öğrencinizi destekleyebilirsiniz.';
    } else if (selectedAssignment?.hasTeacher == true) {
      teacherNote =
          '${selectedAssignment!.teacherName} tarafından ünite ilerlemesi güncellendikçe kazanım detayları burada yer alacaktır.';
    } else {
      teacherNote =
          'Bu ders için sınıf öğretmeni veya branş öğretmeni atandığında güncel değerlendirme burada görüntülenecektir.';
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        title: const Text(
          'Öğrenme',
          style: TextStyle(
            fontFamily: 'Sora',
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildHeaderBar(),
            ),
            const SizedBox(height: 24),
            if (profileState.isChildrenLoading && profileState.children.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.secondaryColor,
                  ),
                ),
              )
            else if (selectedStudent == null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildNoStudentCard(context),
              )
            else ...[
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Öğrenci Seçimi',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                    fontFamily: 'Sora',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              StudentSelectorWidget(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                students: profileState.selectorItems,
                selectedIndex: profileState.safeSelectedIndex,
                onStudentSelected: (index) {
                  parentVm.selectStudent(index);
                },
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  '${selectedStudent.fullName} - Dersler ve Müfredat Yolu',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CurriculumSubjectSelector(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                assignments: cState.assignments,
                selectedCourseKey: cState.selectedCourseKey,
                onCourseSelected: (assignment) {
                  curriculumVm.selectCourse(assignment.courseKey);
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    CurriculumUnitHeaderWidget(
                      assignment: selectedAssignment,
                      activeNode: activeNode,
                      progressPercent: cState.progressPercent,
                      isAllCompleted: cState.isCurriculumCompleted,
                      totalUnitCount: nodes.length,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ünite İlerleme Yolu',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.black87,
                          ),
                        ),
                        if (nodes.isNotEmpty)
                          GestureDetector(
                            onTap: () => _navigateToRoadmap(context),
                            child: const Text(
                              'Yol Haritasını Aç ->',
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
                    if (nodes.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.borderColor,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          selectedAssignment?.hasTeacher == true
                              ? '${selectedAssignment!.teacherName} tarafından bu ders için henüz ünite yolu yayınlanmadı.'
                              : 'Bu ders için henüz branş öğretmeni atanmadı (Öğretmen bekleniyor).',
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
                      GestureDetector(
                        onTap: () => _navigateToRoadmap(context),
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
                                    '${cState.assignments.length} Aktif Ders · ${completedGains.length} Tamamlanan Kazanım',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Sora',
                                      color: Colors.black54,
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
                                onPressButton: () =>
                                    _navigateToRoadmap(context),
                                child: const Text(
                                  'Yol Haritasını Aç',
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
                    const SizedBox(height: 24),
                    Text(
                      '${selectedAssignment?.displayName ?? "Ders"} - Detaylı Kazanımlar',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Tamamlanan Kazanımlar Kartı
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.purpleBorderColor,
                          width: 2,
                        ),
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
                            children: [
                              SvgPicture.asset(
                                AppAssets.okIcon,
                                width: 18,
                                height: 18,
                                colorFilter: const ColorFilter.mode(
                                  AppColors.approveBorderColor,
                                  BlendMode.srcIn,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Tamamlanan Kazanımlar',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Sora',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (completedGains.isEmpty)
                            const Text(
                              'Henüz tamamlanan ünite bulunmuyor. Öğretmen ünite tamamladıkça burada listelenir.',
                              style: TextStyle(
                                fontSize: 13,
                                fontFamily: 'Sora',
                                color: Colors.black54,
                              ),
                            )
                          else
                            ...completedGains.map(
                              (gain) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Text(
                                  '• $gain',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Sora',
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Aktif Odak & Destek Konuları Kartı
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.activeBorderColor,
                          width: 2,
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Şu An Çalışılan & Odak Konu',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Sora',
                              color: AppColors.activeBorderColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (focusTopics.isEmpty)
                            Text(
                              cState.isCurriculumCompleted
                                  ? 'Bu dersteki tüm üniteler başarıyla tamamlandı!'
                                  : 'Aktif ünite bilgisi henüz yayınlanmadı.',
                              style: const TextStyle(
                                fontSize: 14,
                                fontFamily: 'Sora',
                                color: Colors.black54,
                              ),
                            )
                          else
                            ...focusTopics.map(
                              (topic) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Text(
                                  '• $topic',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Sora',
                                    color: AppColors.activeBorderColor,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Öğretmen Değerlendirmesi & Ders Bilgisi Kartı
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: AppColors.borderColor, width: 2),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.borderColor,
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
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: AppColors.secondaryColor,
                                      child: SvgPicture.asset(
                                        AppAssets.userIcon,
                                        width: 16,
                                        height: 16,
                                        colorFilter: const ColorFilter.mode(
                                          Colors.white,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            teacherName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              fontFamily: 'Sora',
                                            ),
                                          ),
                                          Text(
                                            teacherBranch,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Sora',
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                noteDate,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                  fontFamily: 'Sora',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          const Text(
                            'Öğretmen Değerlendirmesi & Ders Odağı',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Sora',
                              color: AppColors.secondaryColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            teacherNote,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNoStudentCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.activeBorderColor, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.activeBorderColor,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          SvgPicture.asset(
            AppAssets.learnIcon,
            width: 38,
            height: 38,
            colorFilter: const ColorFilter.mode(
              AppColors.secondaryColor,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Kazanım Yolu İçin Öğrenci Bağlayın',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFamily: 'Sora',
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Çocuğunuzun sınıf derslerini ve MEB ünite ilerleme yolunu görüntülemek için sınıf davet kodunu girin.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Sora',
              color: Colors.black54,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          CustomButton(
            borderRadius: 16,
            borderColor: AppColors.activeBorderColor,
            borderWidth: 2,
            backgroundColor: AppColors.secondaryColor,
            boxShadow: const [
              BoxShadow(
                color: AppColors.activeBorderColor,
                offset: Offset(3, 3),
                blurRadius: 0,
              ),
            ],
            onPressButton: () {
              JoinClassDialog.show(context);
            },
            child: const Text(
              'Davet Kodu İle Katıl',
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
    );
  }

  Widget _buildHeaderBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.secondaryColor, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.secondaryColor,
            offset: Offset(4, 4),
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
                const Text(
                  'Öğrenme ve Kazanım',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Çocuğunuzun ders ilerlemesini, ünite yolunu ve öğretmen tavsiyelerini takip edin.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Sora',
                    color: Colors.black.withAlpha(230),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(
            AppAssets.learnHeaderBarImage,
            height: 120,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}
