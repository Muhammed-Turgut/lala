import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';

enum AttendanceStatus { present, absent, excused }

class TeacherAttendanceView extends StatefulWidget {
  const TeacherAttendanceView({super.key});

  @override
  State<TeacherAttendanceView> createState() => _TeacherAttendanceViewState();
}

class _TeacherAttendanceViewState extends State<TeacherAttendanceView> {
  int _selectedCourseIndex = 0;

  static const List<({String className, String courseName, String time})>
      _courses = [
    (className: '4-A Sınıfı', courseName: 'Matematik', time: '1. Ders · 09:00 - 09:40'),
    (className: '2-B Sınıfı', courseName: 'Matematik', time: '3. Ders · 10:40 - 11:20'),
    (className: '3-C Sınıfı', courseName: 'Matematik', time: '5. Ders · 13:00 - 13:40'),
  ];

  late Map<int, List<({String id, String name, String avatar, AttendanceStatus status})>>
      _studentAttendanceMap;

  @override
  void initState() {
    super.initState();
    _studentAttendanceMap = {
      0: [
        (id: 's1', name: 'Zeynep Yılmaz', avatar: 'Z', status: AttendanceStatus.present),
        (id: 's2', name: 'Ali Demir', avatar: 'A', status: AttendanceStatus.absent),
        (id: 's3', name: 'Can Öztürk', avatar: 'C', status: AttendanceStatus.present),
        (id: 's4', name: 'Deniz Kaya', avatar: 'D', status: AttendanceStatus.excused),
        (id: 's5', name: 'Elif Şahin', avatar: 'E', status: AttendanceStatus.present),
        (id: 's6', name: 'Emre Çelik', avatar: 'E', status: AttendanceStatus.present),
        (id: 's7', name: 'Hakan Arslan', avatar: 'H', status: AttendanceStatus.present),
      ],
      1: [
        (id: 's8', name: 'Ahmet Kaya', avatar: 'A', status: AttendanceStatus.present),
        (id: 's9', name: 'Ayşe Çelik', avatar: 'A', status: AttendanceStatus.present),
        (id: 's10', name: 'Burak Şahin', avatar: 'B', status: AttendanceStatus.absent),
        (id: 's11', name: 'Ceren Yılmaz', avatar: 'C', status: AttendanceStatus.present),
      ],
      2: [
        (id: 's12', name: 'Demet Öztürk', avatar: 'D', status: AttendanceStatus.present),
        (id: 's13', name: 'Eren Yılmaz', avatar: 'E', status: AttendanceStatus.present),
      ],
    };
  }

  void _markAllPresent() {
    final currentList = _studentAttendanceMap[_selectedCourseIndex] ?? [];
    setState(() {
      _studentAttendanceMap[_selectedCourseIndex] = currentList
          .map((student) => (
                id: student.id,
                name: student.name,
                avatar: student.avatar,
                status: AttendanceStatus.present,
              ))
          .toList();
    });
    CommonMessageBar.showError(
      context,
      'Tüm öğrenciler VAR olarak işaretlendi.',
    );
  }

  void _updateStudentStatus(int index, AttendanceStatus newStatus) {
    final currentList = _studentAttendanceMap[_selectedCourseIndex] ?? [];
    if (index >= 0 && index < currentList.length) {
      setState(() {
        final item = currentList[index];
        currentList[index] = (
          id: item.id,
          name: item.name,
          avatar: item.avatar,
          status: newStatus,
        );
      });
    }
  }

  void _saveAttendance() {
    final currentList = _studentAttendanceMap[_selectedCourseIndex] ?? [];
    final absentCount =
        currentList.where((s) => s.status == AttendanceStatus.absent).length;
    final course = _courses[_selectedCourseIndex];

    CommonMessageBar.showError(
      context,
      '${course.className} yoklaması kaydedildi. $absentCount öğrenci velisine devamsızlık bildirimi gönderildi.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentCourse = _courses[_selectedCourseIndex];
    final students = _studentAttendanceMap[_selectedCourseIndex] ?? [];
    final absentCount =
        students.where((s) => s.status == AttendanceStatus.absent).length;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'Ders Yoklaması ve Devamsızlık',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Ders/Sınıf Seçici Çipleri
                    _buildCourseSelectorChips(),
                    const SizedBox(height: 16),

                    // Ders Bilgi & Özet Kartı
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: _buildAttendanceSummaryCard(
                        course: currentCourse,
                        totalStudents: students.length,
                        absentCount: absentCount,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Öğrenci Yoklama Listesi
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Öğrenci Listesi',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                '${students.length} Öğrenci',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Sora',
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (students.isEmpty)
                            _buildEmptyStateCard('Bu ders için öğrenci bulunmuyor.')
                          else
                            ...List.generate(
                              students.length,
                              (index) => _buildStudentTile(
                                index,
                                students[index],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sabit Alt Aksiyon Barı
            _buildBottomActionBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseSelectorChips() {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        clipBehavior: Clip.none,
        padding: const EdgeInsets.only(left: 16, right: 16, top: 2, bottom: 6),
        scrollDirection: Axis.horizontal,
        itemCount: _courses.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = index == _selectedCourseIndex;
          final course = _courses[index];
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCourseIndex = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                  '${course.className} · ${course.courseName}',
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
    );
  }

  Widget _buildAttendanceSummaryCard({
    required ({String className, String courseName, String time}) course,
    required int totalStudents,
    required int absentCount,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor, width: 2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.borderColor,
            offset: Offset(2.5, 2.5),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${course.className} — ${course.courseName}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  course.time,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Sora',
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryColor.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$totalStudents Öğrenci',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Sora',
                          color: AppColors.secondaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (absentCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.turkishColor.withAlpha(30),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$absentCount Devamsız',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Sora',
                            color: AppColors.turkishColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CustomButton(
            minimumSize: const Size(0, 34),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            borderRadius: 14,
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
            vertical: 4,
            horizontal: 10,
            onPressButton: _markAllPresent,
            child: const Text(
              'Tümünü VAR Yap',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white,
                fontFamily: 'Sora',
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentTile(
    int index,
    ({String id, String name, String avatar, AttendanceStatus status}) student,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.secondaryColor.withAlpha(25),
                  child: Text(
                    student.avatar,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Sora',
                      color: AppColors.secondaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    student.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              _buildStatusButton(
                index: index,
                label: 'VAR',
                targetStatus: AttendanceStatus.present,
                currentStatus: student.status,
                activeBgColor: AppColors.approveColor,
                activeBorderColor: AppColors.approveBorderColor,
              ),
              const SizedBox(width: 4),
              _buildStatusButton(
                index: index,
                label: 'YOK',
                targetStatus: AttendanceStatus.absent,
                currentStatus: student.status,
                activeBgColor: AppColors.turkishColor,
                activeBorderColor: AppColors.turkishBorderColor,
              ),
              const SizedBox(width: 4),
              _buildStatusButton(
                index: index,
                label: 'İZİNLİ',
                targetStatus: AttendanceStatus.excused,
                currentStatus: student.status,
                activeBgColor: AppColors.socialStudiesColor,
                activeBorderColor: AppColors.socialStudiesBorderColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButton({
    required int index,
    required String label,
    required AttendanceStatus targetStatus,
    required AttendanceStatus currentStatus,
    required Color activeBgColor,
    required Color activeBorderColor,
  }) {
    final isSelected = targetStatus == currentStatus;
    return CustomButton(
      minimumSize: const Size(0, 30),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      borderRadius: 12,
      borderColor: isSelected ? activeBorderColor : AppColors.borderColor,
      borderWidth: isSelected ? 2.5 : 1.5,
      backgroundColor: isSelected ? activeBgColor : Colors.white,
      foregroundColor: isSelected ? Colors.white : Colors.black87,
      boxShadow: isSelected
          ? [
              BoxShadow(
                color: activeBorderColor,
                offset: const Offset(1.5, 1.5),
                blurRadius: 0,
              ),
            ]
          : null,
      vertical: 2,
      horizontal: 10,
      onPressButton: () => _updateStudentStatus(index, targetStatus),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          fontFamily: 'Sora',
          color: isSelected ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: CustomButton(
        width: double.infinity,
        onPressButton: _saveAttendance,
        height: 48,
        backgroundColor: AppColors.mathColor,
        borderColor: AppColors.mathBorderColor,
        borderWidth: 3,
        boxShadow: const [
          BoxShadow(
            color: AppColors.mathBorderColor,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
        child: const Text(
          'Yoklamayı Kaydet & Velilere Bildir',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyStateCard(String text) {
    return Container(
      padding: const EdgeInsets.all(20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.inactiveBorder, width: 2),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.grey,
          fontFamily: 'Sora',
          fontSize: 13,
        ),
      ),
    );
  }
}
