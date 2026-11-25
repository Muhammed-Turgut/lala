import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/view_models/schedule_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/day_selector_widget.dart';
import 'package:lala/presentation/widgets/home/teacher_schedule_card_widget.dart';
import 'package:provider/provider.dart';

class TeacherScheduleSectionWidget extends StatefulWidget {
  const TeacherScheduleSectionWidget({super.key});

  @override
  State<TeacherScheduleSectionWidget> createState() =>
      _TeacherScheduleSectionWidgetState();
}

class _TeacherScheduleSectionWidgetState
    extends State<TeacherScheduleSectionWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        context.read<ScheduleViewModel>().listenToTeacherSchedule(user.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheduleVm = context.watch<ScheduleViewModel>();
    final allItems = scheduleVm.state.items;
    final filteredItems = scheduleVm.state.filteredItems;
    final activeItem = scheduleVm.state.activeItem;
    final availableClasses = scheduleVm.state.availableClasses;
    final selectedClassFilter = scheduleVm.state.selectedClassFilter;
    final selectedDayIndex = scheduleVm.state.selectedDayIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 20,
                  color: AppColors.secondaryColor,
                ),
                SizedBox(width: 8),
                Text(
                  'Ders Çizelgem',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.secondaryColor.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'ÖĞRETMEN PROGRAMI',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Sora',
                  color: AppColors.secondaryColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Eğer öğretmenin veritabanında hiç dersi yoksa -> Gerçek Boş Durum
        if (allItems.isEmpty && !scheduleVm.state.isLoading)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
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
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Henüz ders çizelgeniz bulunmuyor',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Haftalık ders programınızı oluşturarak gireceğiniz dersleri ve saatlerini buradan anlık takip edebilirsiniz.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Sora',
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),
                CustomButton(
                  height: 38,
                  backgroundColor: AppColors.secondaryColor,
                  borderColor: AppColors.activeBorderColor,
                  borderWidth: 2,
                  onPressButton: () {
                    context.push('/teacher_edit_schedule');
                  },
                  child: const Text(
                    '+ Ders Programı Ekle',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          )
        else ...[
          // Sınıf Seçici Çipleri (Gerçek sınıflar)
          if (availableClasses.length > 1) ...[
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: availableClasses.length,
                itemBuilder: (context, index) {
                  final className = availableClasses[index];
                  final isSelected = className == selectedClassFilter;
                  return GestureDetector(
                    onTap: () {
                      scheduleVm.setClassFilter(className);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin:
                          const EdgeInsets.only(right: 8, bottom: 2, top: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.secondaryColor
                              : AppColors.borderColor,
                          width: isSelected ? 3 : 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? AppColors.secondaryColor
                                : AppColors.borderColor,
                            offset: const Offset(2, 2),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          className,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: isSelected
                                ? AppColors.secondaryColor
                                : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Gün Seçici Çipleri (Pzt - Cum)
          DaySelectorWidget(
            selectedIndex: selectedDayIndex,
            onDaySelected: scheduleVm.setDayIndex,
          ),
          const SizedBox(height: 14),

          // Aktif Ders Uyarısı Banner'ı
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
                        const Text(
                          'ŞU AN DERSTESİNİZ',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.white,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Text(
                          '${activeItem.className ?? activeItem.classroom} · ${activeItem.courseName}',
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
                      '${activeItem.startTime} - ${activeItem.endTime}',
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

          // Ders Kartları Akışı
          if (filteredItems.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderColor, width: 2),
              ),
              child: const Center(
                child: Text(
                  'Bu gün için kayıtlı bir ders bulunmuyor.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                    fontFamily: 'Sora',
                  ),
                ),
              ),
            )
          else
            ...filteredItems.map(
              (item) => TeacherScheduleCardWidget(item: item),
            ),
        ],
      ],
    );
  }
}
