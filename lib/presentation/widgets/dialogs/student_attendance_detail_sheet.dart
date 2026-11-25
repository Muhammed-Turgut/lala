import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/attendance_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/presentation/view_models/attendance_view_model.dart';
import 'package:provider/provider.dart';

enum CalendarDayType { present, absent, excused, weekend, noData }

class StudentAttendanceDetailSheet extends StatefulWidget {
  const StudentAttendanceDetailSheet({
    required this.student,
    this.className,
    super.key,
  });

  final StudentModel student;
  final String? className;

  static void show(
    BuildContext context, {
    required StudentModel student,
    String? className,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StudentAttendanceDetailSheet(
        student: student,
        className: className,
      ),
    );
  }

  @override
  State<StudentAttendanceDetailSheet> createState() =>
      _StudentAttendanceDetailSheetState();
}

class _StudentAttendanceDetailSheetState
    extends State<StudentAttendanceDetailSheet> {
  int _selectedMonthIndex = 1; // 0: Ekim, 1: Kasım, 2: Aralık...

  static const List<String> _months = [
    'Ekim 2026',
    'Kasım 2026',
    'Aralık 2026',
    'Ocak 2027',
    'Şubat 2027',
    'Mart 2027',
    'Nisan 2027',
    'Mayıs 2027',
  ];

  static const List<String> _weekDays = [
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];

  int get _selectedYear {
    final monthStr = _months[_selectedMonthIndex];
    return monthStr.contains('2027') ? 2027 : 2026;
  }

  int get _selectedMonth {
    switch (_selectedMonthIndex) {
      case 0:
        return 10; // Ekim
      case 1:
        return 11; // Kasım
      case 2:
        return 12; // Aralık
      case 3:
        return 1; // Ocak
      case 4:
        return 2; // Şubat
      case 5:
        return 3; // Mart
      case 6:
        return 4; // Nisan
      case 7:
        return 5; // Mayıs
      default:
        return 11;
    }
  }

  int get _daysInSelectedMonth =>
      DateUtils.getDaysInMonth(_selectedYear, _selectedMonth);

  int get _leadingOffset =>
      (DateTime(_selectedYear, _selectedMonth, 1).weekday - 1);

  CalendarDayType _resolveDayType(
    int day,
    List<AttendanceRecordModel> records,
  ) {
    final date = DateTime(_selectedYear, _selectedMonth, day);
    final monthStr = date.month.toString().padLeft(2, '0');
    final dayStr = date.day.toString().padLeft(2, '0');
    final targetDateStr = '${date.year}-$monthStr-$dayStr';

    if (date.weekday == DateTime.saturday || date.weekday == DateTime.sunday) {
      return CalendarDayType.weekend;
    }

    final match = records.cast<AttendanceRecordModel?>().firstWhere(
          (r) => r?.date == targetDateStr,
          orElse: () => null,
        );

    if (match != null) {
      switch (match.status) {
        case AttendanceStatus.absent:
          return CalendarDayType.absent;
        case AttendanceStatus.excused:
          return CalendarDayType.excused;
        case AttendanceStatus.present:
          return CalendarDayType.present;
      }
    }

    return CalendarDayType.noData;
  }

  @override
  Widget build(BuildContext context) {
    final viewPaddingBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      padding: EdgeInsets.fromLTRB(20, 16, 20, viewPaddingBottom + 16),
      decoration: const BoxDecoration(
        color: AppColors.scaffoldColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.student.fullName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    '${widget.className ?? 'Sınıf Öğrencisi'} · No: ${widget.student.studentNo ?? '104'}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Sora',
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: SvgPicture.asset(
                  AppAssets.cancelIcon,
                  width: 32,
                  height: 32,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Expanded(
            child: StreamBuilder<List<AttendanceRecordModel>>(
              stream: context
                  .read<AttendanceViewModel>()
                  .streamStudentAttendanceHistory(widget.student.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.secondaryColor,
                    ),
                  );
                }

                final records = snapshot.data ?? const [];
                final presentCount =
                    records.where((r) => r.status == AttendanceStatus.present).length;
                final absentCount =
                    records.where((r) => r.status == AttendanceStatus.absent).length;
                final excusedCount =
                    records.where((r) => r.status == AttendanceStatus.excused).length;

                final historyRecords =
                    records.where((r) => r.status != AttendanceStatus.present).toList();

                return SingleChildScrollView(
                  padding: const EdgeInsets.only(right: 6, bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Özet Devamsızlık İstatistik Kartı
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.activeBorderColor,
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatBox(
                              count: '$presentCount Gün',
                              label: 'Derse Katıldı',
                              color: AppColors.approveColor,
                              bgColor: const Color(0xFFE8F5E9),
                            ),
                            Container(
                              width: 1.5,
                              height: 38,
                              color: AppColors.borderColor,
                            ),
                            _buildStatBox(
                              count: '$absentCount Gün',
                              label: 'Devamsız',
                              color: AppColors.turkishColor,
                              bgColor: const Color(0xFFFFEBEE),
                            ),
                            Container(
                              width: 1.5,
                              height: 38,
                              color: AppColors.borderColor,
                            ),
                            _buildStatBox(
                              count: '$excusedCount Gün',
                              label: 'İzinli',
                              color: AppColors.socialStudiesColor,
                              bgColor: const Color(0xFFFFF8E1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Ay Seçici Çipleri
                      SizedBox(
                        height: 46,
                        child: ListView.separated(
                          clipBehavior: Clip.none,
                          padding: const EdgeInsets.only(
                            top: 2,
                            bottom: 6,
                            left: 2,
                            right: 8,
                          ),
                          scrollDirection: Axis.horizontal,
                          itemCount: _months.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final isSelected = index == _selectedMonthIndex;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedMonthIndex = index;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.secondaryColor
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.activeBorderColor
                                        : AppColors.borderColor,
                                    width: 2,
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
                                child: Text(
                                  _months[index],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Renk Kodlu Canlı Aylık Takvim Kartı
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.borderColor,
                            width: 2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.borderColor,
                              offset: Offset(2.5, 2.5),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Haftanın Günleri Başlığı (Pzt - Paz)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: _weekDays
                                  .map(
                                    (day) => SizedBox(
                                      width: 32,
                                      child: Text(
                                        day,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          fontFamily: 'Sora',
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 10),
                            const Divider(height: 1, color: AppColors.borderColor),
                            const SizedBox(height: 10),

                            // Doğru Hizalanmış Aylık Takvim Günler Grid'i
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 7,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 1.1,
                              ),
                              itemCount: _leadingOffset + _daysInSelectedMonth,
                              itemBuilder: (context, index) {
                                if (index < _leadingOffset) {
                                  return const SizedBox.shrink();
                                }
                                final day = index - _leadingOffset + 1;
                                final type = _resolveDayType(day, records);
                                final bgAndBorder = _getDayColors(type);

                                return Container(
                                  decoration: BoxDecoration(
                                    color: bgAndBorder.bgColor,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: bgAndBorder.borderColor,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      day.toString(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        fontFamily: 'Sora',
                                        color: bgAndBorder.textColor,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Devamsızlık ve İzin Tarih Geçmişi (Gerçek Veri)
                      const Text(
                        '📋 Devamsızlık & İzin Geçmişi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 10),

                      if (historyRecords.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderColor, width: 2),
                          ),
                          child: const Center(
                            child: Text(
                              'Öğrencinin kayıtlı devamsızlık veya izin kaydı bulunmuyor.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey,
                                fontFamily: 'Sora',
                              ),
                            ),
                          ),
                        )
                      else
                        ...historyRecords.map((r) {
                          final isAbsent = r.status == AttendanceStatus.absent;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: _buildHistoryTile(
                              date: r.date,
                              status: isAbsent ? 'Devamsız' : 'İzinli',
                              detail: isAbsent
                                  ? '${r.courseName} dersinde sınıfta bulunmadı (Veliye Bildirildi)'
                                  : '${r.courseName} dersinde mazeretli izinli sayıldı',
                              color: isAbsent
                                  ? AppColors.turkishColor
                                  : AppColors.socialStudiesColor,
                              borderColor: isAbsent
                                  ? AppColors.turkishBorderColor
                                  : AppColors.socialStudiesBorderColor,
                              icon: isAbsent
                                  ? Icons.cancel_rounded
                                  : Icons.info_rounded,
                            ),
                          );
                        }),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required String count,
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            fontFamily: 'Sora',
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            fontFamily: 'Sora',
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryTile({
    required String date,
    required String status,
    required String detail,
    required Color color,
    required Color borderColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: borderColor,
            offset: const Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'Sora',
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ({Color bgColor, Color borderColor, Color textColor}) _getDayColors(
    CalendarDayType type,
  ) {
    switch (type) {
      case CalendarDayType.present:
        return (
          bgColor: const Color(0xFFE8F5E9),
          borderColor: AppColors.approveBorderColor,
          textColor: AppColors.approveColor,
        );
      case CalendarDayType.absent:
        return (
          bgColor: const Color(0xFFFFEBEE),
          borderColor: AppColors.turkishBorderColor,
          textColor: AppColors.turkishColor,
        );
      case CalendarDayType.excused:
        return (
          bgColor: const Color(0xFFFFF8E1),
          borderColor: AppColors.socialStudiesBorderColor,
          textColor: AppColors.socialStudiesColor,
        );
      case CalendarDayType.weekend:
        return (
          bgColor: Colors.grey[100]!,
          borderColor: Colors.transparent,
          textColor: Colors.grey[400]!,
        );
      case CalendarDayType.noData:
        return (
          bgColor: Colors.white,
          borderColor: AppColors.borderColor,
          textColor: Colors.black87,
        );
    }
  }
}
