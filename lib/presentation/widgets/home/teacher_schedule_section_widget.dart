import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/schedule_item_model.dart';

class TeacherScheduleItemModel {
  const TeacherScheduleItemModel({
    required this.id,
    required this.dayIndex,
    required this.startTime,
    required this.endTime,
    required this.courseName,
    required this.topicTitle,
    required this.className,
    required this.classroom,
    required this.studentCount,
    required this.status,
  });

  final String id;
  final int dayIndex;
  final String startTime;
  final String endTime;
  final String courseName;
  final String topicTitle;
  final String className;
  final String classroom;
  final int studentCount;
  final ScheduleStatus status;
}

class TeacherScheduleSectionWidget extends StatefulWidget {
  const TeacherScheduleSectionWidget({super.key});

  @override
  State<TeacherScheduleSectionWidget> createState() =>
      _TeacherScheduleSectionWidgetState();
}

class _TeacherScheduleSectionWidgetState
    extends State<TeacherScheduleSectionWidget> {
  int _selectedClassIndex = 0; // 0: Tüm Sınıflarım, 1: 4-A, 2: 2-B, 3: 3-C
  int _selectedDayIndex = 2; // Çarşamba

  static const List<String> _classFilters = [
    'Tüm Sınıflarım',
    '4-A Sınıfı',
    '2-B Sınıfı',
    '3-C Sınıfı',
  ];

  static const List<({String name, String short})> _days = [
    (name: 'Pazartesi', short: 'Pzt'),
    (name: 'Salı', short: 'Sal'),
    (name: 'Çarşamba', short: 'Çar'),
    (name: 'Perşembe', short: 'Per'),
    (name: 'Cuma', short: 'Cum'),
  ];

  static const Map<int, List<TeacherScheduleItemModel>> _teacherSchedules = {
    0: [
      TeacherScheduleItemModel(
        id: 't101',
        dayIndex: 0,
        startTime: '08:30',
        endTime: '09:10',
        courseName: 'Matematik',
        topicTitle: 'Kesirlerle İşlemler',
        className: '4-A Sınıfı',
        classroom: 'Derslik 102',
        studentCount: 24,
        status: ScheduleStatus.completed,
      ),
      TeacherScheduleItemModel(
        id: 't102',
        dayIndex: 0,
        startTime: '09:20',
        endTime: '10:00',
        courseName: 'Matematik',
        topicTitle: 'Çarpım Tablosu Alıştırmaları',
        className: '2-B Sınıfı',
        classroom: 'Derslik 204',
        studentCount: 20,
        status: ScheduleStatus.completed,
      ),
    ],
    2: [
      TeacherScheduleItemModel(
        id: 't301',
        dayIndex: 2,
        startTime: '08:30',
        endTime: '09:10',
        courseName: 'Matematik',
        topicTitle: 'Kesirler ve Bölme İlişkisi',
        className: '4-A Sınıfı',
        classroom: 'Derslik 102',
        studentCount: 24,
        status: ScheduleStatus.completed,
      ),
      TeacherScheduleItemModel(
        id: 't302',
        dayIndex: 2,
        startTime: '09:20',
        endTime: '10:00',
        courseName: 'Matematik',
        topicTitle: 'Ritmik Sayma Etkinliği',
        className: '2-B Sınıfı',
        classroom: 'Derslik 204',
        studentCount: 20,
        status: ScheduleStatus.active,
      ),
      TeacherScheduleItemModel(
        id: 't303',
        dayIndex: 2,
        startTime: '10:10',
        endTime: '10:50',
        courseName: 'Matematik',
        topicTitle: 'Üç Basamaklı Sayılar',
        className: '3-C Sınıfı',
        classroom: 'Derslik 301',
        studentCount: 22,
        status: ScheduleStatus.upcoming,
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final allDayItems = _teacherSchedules[_selectedDayIndex] ?? [];
    final filteredItems = _selectedClassIndex == 0
        ? allDayItems
        : allDayItems
            .where((item) => item.className == _classFilters[_selectedClassIndex])
            .toList();

    final activeItem = allDayItems.cast<TeacherScheduleItemModel?>().firstWhere(
          (item) => item?.status == ScheduleStatus.active,
          orElse: () => null,
        );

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

        // Sınıf Seçici Çipleri
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _classFilters.length,
            itemBuilder: (context, index) {
              final isSelected = index == _selectedClassIndex;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedClassIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8, bottom: 2, top: 2),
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
                      _classFilters[index],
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

        // Gün Seçici Çipleri
        SizedBox(
          height: 42,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _days.length,
            itemBuilder: (context, index) {
              final day = _days[index];
              final isSelected = index == _selectedDayIndex;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDayIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8, bottom: 2, top: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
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
                      day.short,
                      style: TextStyle(
                        fontSize: 13,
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
                        '${activeItem.className} · ${activeItem.courseName}',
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
                'Seçilen filtrelere uygun ders bulunmuyor.',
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
          ...filteredItems.map(_buildTeacherScheduleCard),
      ],
    );
  }

  Widget _buildTeacherScheduleCard(TeacherScheduleItemModel item) {
    final courseColor = AppColors.getCourseColor(item.courseName);
    final courseBorderColor = AppColors.getCourseBorderColor(item.courseName);
    final isActive = item.status == ScheduleStatus.active;
    final isCompleted = item.status == ScheduleStatus.completed;

    Color cardBgColor = Colors.white;
    Color cardBorderColor = courseBorderColor;
    Color textColor = Colors.black87;
    Color subtitleColor = Colors.grey[700]!;
    Color badgeColor = Colors.grey[200]!;
    Color badgeTextColor = Colors.black87;
    String statusText = 'Sıradaki';
    IconData statusIcon = Icons.access_time_rounded;

    if (isActive) {
      cardBgColor = courseColor;
      cardBorderColor = courseBorderColor;
      textColor = Colors.white;
      subtitleColor = Colors.white.withAlpha(230);
      badgeColor = Colors.white.withAlpha(64);
      badgeTextColor = Colors.white;
      statusText = 'Devam Ediyor';
      statusIcon = Icons.play_circle_fill_rounded;
    } else if (isCompleted) {
      cardBgColor = AppColors.approveColor;
      cardBorderColor = AppColors.approveBorderColor;
      textColor = Colors.white;
      subtitleColor = Colors.white.withAlpha(230);
      badgeColor = Colors.white.withAlpha(64);
      badgeTextColor = Colors.white;
      statusText = 'Tamamlandı';
      statusIcon = Icons.check_circle_rounded;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 70,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.startTime,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: isActive ? courseColor : Colors.black87,
                  ),
                ),
                Text(
                  item.endTime,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? courseColor
                      : isCompleted
                          ? Colors.green
                          : Colors.grey[400],
                  border: Border.all(
                    color: isActive ? courseBorderColor : Colors.white,
                    width: 2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardBgColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: cardBorderColor,
                  width: isActive ? 3 : 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: cardBorderColor,
                    offset: const Offset(2, 2),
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
                        child: Text(
                          '${item.className} · ${item.courseName}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 13, color: badgeTextColor),
                            const SizedBox(width: 4),
                            Text(
                              statusText,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Sora',
                                color: badgeTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.topicTitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: subtitleColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.meeting_room_outlined,
                        size: 14,
                        color: subtitleColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.classroom,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: subtitleColor,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.people_outline_rounded,
                        size: 14,
                        color: subtitleColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${item.studentCount} Öğrenci',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
