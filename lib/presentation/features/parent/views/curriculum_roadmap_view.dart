import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/curriculum_progress_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/curriculum/curriculum_path_widget.dart';
import 'package:lala/presentation/widgets/curriculum/curriculum_unit_header_widget.dart';
import 'package:provider/provider.dart';

class CurriculumRoadmapView extends StatelessWidget {
  const CurriculumRoadmapView({super.key});

  void _showUnitDetailBottomSheet(
    BuildContext context,
    CurriculumNodeItem nodeItem,
    String? teacherName,
  ) {
    final unit = nodeItem.unit;
    final status = nodeItem.status;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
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
                              ? 'ŞU AN İŞLENİYOR'
                              : 'SONRAKİ KONU (KİLİTLİ)'),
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
              if (unit.description != null && unit.description!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  unit.description!,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Sora',
                    color: Colors.black54,
                  ),
                ),
              ],
              if (status == CurriculumNodeStatus.completed &&
                  !unit.isChestUnit) ...[
                const SizedBox(height: 12),
                Row(
                  children: List.generate(
                    3,
                    (i) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: SvgPicture.asset(
                        i < unit.stars
                            ? AppAssets.starIcon
                            : AppAssets.starEmptyIcon,
                        width: 22,
                        height: 22,
                      ),
                    ),
                  ),
                ),
              ],
              if (teacherName != null && teacherName.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Ders Öğretmeni: $teacherName',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final curriculumVm = context.watch<CurriculumViewModel>();
    final cState = curriculumVm.state;
    final selectedAssignment = cState.selectedAssignment;
    final nodes = cState.nodes;
    final courseName = selectedAssignment?.displayName ?? 'Ders';

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: Column(
          children: [
            // Üst Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Row(
                children: [
                  CustomBackButton(
                    onTap: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '$courseName - Ünite Yol Haritası',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Aktif Ünite Header Bandı
                    CurriculumUnitHeaderWidget(
                      assignment: selectedAssignment,
                      activeNode: cState.activeNode,
                      progressPercent: cState.progressPercent,
                      isAllCompleted: cState.isCurriculumCompleted,
                      totalUnitCount: nodes.length,
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Müfredat İlerleme Haritası',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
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
                      CurriculumPathWidget(
                        nodes: nodes,
                        colorKey: selectedAssignment?.colorKey ??
                            selectedAssignment?.displayName ??
                            'default',
                        onNodeTap: (nodeItem) => _showUnitDetailBottomSheet(
                          context,
                          nodeItem,
                          selectedAssignment?.teacherName,
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
