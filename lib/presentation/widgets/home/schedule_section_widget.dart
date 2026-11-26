import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/schedule_item_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/view_models/schedule_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/day_selector_widget.dart';
import 'package:lala/presentation/widgets/common/student_selector_widget.dart';
import 'package:lala/presentation/widgets/dialogs/join_class_dialog.dart';
import 'package:lala/presentation/widgets/home/schedule_card_widget.dart';
import 'package:provider/provider.dart';

class ScheduleSectionWidget extends StatefulWidget {
  const ScheduleSectionWidget({super.key});

  @override
  State<ScheduleSectionWidget> createState() => _ScheduleSectionWidgetState();
}

class _ScheduleSectionWidgetState extends State<ScheduleSectionWidget> {
  late int _selectedDayIndex;
  String? _lastListenedClassId;

  @override
  void initState() {
    super.initState();
    final weekday = DateTime.now().weekday; // 1 = Pzt .. 7 = Paz
    _selectedDayIndex = (weekday >= 1 && weekday <= 5) ? weekday - 1 : 0;
  }

  int? _parseMinutes(String hhmm) {
    final trimmed = hhmm.trim();
    if (!trimmed.contains(':')) return null;
    final parts = trimmed.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0].trim());
    final m = int.tryParse(parts[1].trim());
    if (h == null || m == null) return null;
    return h * 60 + m;
  }

  ScheduleStatus _resolveLiveStatus(ScheduleItemModel item, int dayIndex) {
    final now = DateTime.now();
    final todayIdx = now.weekday - 1; // 0..6

    if (todayIdx >= 0 && todayIdx <= 4) {
      if (dayIndex < todayIdx) return ScheduleStatus.completed;
      if (dayIndex > todayIdx) return ScheduleStatus.upcoming;

      final startMins = _parseMinutes(item.startTime);
      final endMins = _parseMinutes(item.endTime);
      final nowMins = now.hour * 60 + now.minute;

      if (startMins != null) {
        final effectiveEnd = endMins ?? (startMins + 40);
        if (nowMins >= startMins && nowMins <= effectiveEnd) {
          return ScheduleStatus.active;
        }
        if (nowMins > effectiveEnd) {
          return ScheduleStatus.completed;
        }
        return ScheduleStatus.upcoming;
      }
    }

    return item.status;
  }

  void _ensureClassScheduleBound(String? classId) {
    if (classId == null || classId.isEmpty) return;
    if (_lastListenedClassId == classId) return;
    _lastListenedClassId = classId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ScheduleViewModel>().listenToClassSchedule(classId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final parentVm = context.watch<ParentProfileViewModel>();
    final scheduleVm = context.watch<ScheduleViewModel>();
    final profileState = parentVm.state;

    _ensureClassScheduleBound(profileState.selectedClassId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SvgPicture.asset(
              AppAssets.classIcon,
              width: 20,
              height: 20,
              colorFilter: const ColorFilter.mode(
                AppColors.secondaryColor,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Ders Programı',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                fontFamily: 'Sora',
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (profileState.isChildrenLoading && profileState.children.isEmpty)
          _buildLoadingCard()
        else if (profileState.children.isEmpty)
          _buildNoStudentLinkedCard(context)
        else
          _buildScheduleContent(
            context: context,
            parentVm: parentVm,
            scheduleState: scheduleVm.state,
          ),
      ],
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderColor, width: 2),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: AppColors.secondaryColor),
      ),
    );
  }

  Widget _buildNoStudentLinkedCard(BuildContext context) {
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
            AppAssets.schoolBagIcon,
            width: 38,
            height: 38,
            colorFilter: const ColorFilter.mode(
              AppColors.secondaryColor,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Öğrencinizi Sınıfa Bağlayın',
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
            'Çocuğunuzun canlı ders programını, ödevlerini ve kazanım yolunu görmek için öğretmeninizin paylaştığı sınıf davet kodunu girin.',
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
              'Davet Kodu İle Öğrenci Bağla',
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

  Widget _buildScheduleContent({
    required BuildContext context,
    required ParentProfileViewModel parentVm,
    required ScheduleState scheduleState,
  }) {
    final profileState = parentVm.state;
    final selectedStudent = profileState.selectedStudent!;
    final selectorItems = profileState.selectorItems;

    final dayItems = scheduleState.items
        .where((item) => item.dayIndex == _selectedDayIndex)
        .map(
          (item) => item.copyWith(
            status: _resolveLiveStatus(item, _selectedDayIndex),
          ),
        )
        .toList();

    final activeItem = dayItems.cast<ScheduleItemModel?>().firstWhere(
          (item) => item?.status == ScheduleStatus.active,
          orElse: () => null,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudentSelectorWidget(
          students: selectorItems,
          selectedIndex: profileState.safeSelectedIndex,
          onStudentSelected: (index) {
            parentVm.selectStudent(index);
          },
        ),
        const SizedBox(height: 12),
        DaySelectorWidget(
          selectedIndex: _selectedDayIndex,
          onDaySelected: (index) {
            setState(() {
              _selectedDayIndex = index;
            });
          },
        ),
        const SizedBox(height: 14),
        if (activeItem != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.approveColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.approveBorderColor,
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.approveBorderColor,
                  offset: Offset(2, 2),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              children: [
                Image.asset(
                  AppAssets.clockImage,
                  width: 40,
                  height: 40,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ŞU AN DERSTE (${selectedStudent.firstName})',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
                          letterSpacing: 1.1,
                        ),
                      ),
                      Text(
                        '${activeItem.courseName} - ${activeItem.classroom}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    activeItem.endTime.isNotEmpty
                        ? '${activeItem.startTime} - ${activeItem.endTime}'
                        : activeItem.startTime,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: AppColors.approveBorderColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (scheduleState.isLoading && dayItems.isEmpty)
          _buildLoadingCard()
        else if (dayItems.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderColor, width: 2),
            ),
            child: Center(
              child: Text(
                '${DaySelectorWidget.defaultDays[_selectedDayIndex].name} günü için öğretmen tarafından eklenmiş ders kaydı bulunmuyor.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                  fontFamily: 'Sora',
                ),
              ),
            ),
          )
        else
          ...dayItems.map((item) => ScheduleCardWidget(item: item)),
      ],
    );
  }
}
