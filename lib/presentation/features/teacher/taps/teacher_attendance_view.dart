import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/attendance_model.dart' as model;
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/presentation/view_models/attendance_view_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/dialogs/add_student_dialog.dart';
import 'package:lala/presentation/widgets/dialogs/create_class_dialog.dart';
import 'package:lala/presentation/widgets/dialogs/student_attendance_detail_sheet.dart';
import 'package:provider/provider.dart';

enum AttendanceStatus { present, absent, excused }

class TeacherAttendanceView extends StatefulWidget {
  const TeacherAttendanceView({super.key});

  @override
  State<TeacherAttendanceView> createState() => _TeacherAttendanceViewState();
}

class _TeacherAttendanceViewState extends State<TeacherAttendanceView> {
  String? _selectedClassId;
  String? _selectedCourseName;
  final Map<String, AttendanceStatus> _attendanceStatusMap = {};
  String _lastSyncedClassKey = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        context.read<TeacherProfileViewModel>().listenToProfile(user.uid);
        context.read<ClassViewModel>().loadTeacherClasses(user.uid);
      }
    });
  }

  void _syncSavedRecords(List<model.AttendanceRecordModel> records) {
    for (final r in records) {
      if (!_attendanceStatusMap.containsKey(r.studentId)) {
        final uiStatus = r.status == model.AttendanceStatus.absent
            ? AttendanceStatus.absent
            : (r.status == model.AttendanceStatus.excused
                ? AttendanceStatus.excused
                : AttendanceStatus.present);
        _attendanceStatusMap[r.studentId] = uiStatus;
      }
    }
  }

  void _markAllPresent(List<StudentModel> students) {
    setState(() {
      for (final student in students) {
        _attendanceStatusMap[student.uid] = AttendanceStatus.present;
      }
    });
    CommonMessageBar.showError(
      context,
      'Sınıftaki tüm öğrenciler VAR olarak işaretlendi.',
    );
  }

  void _updateStudentStatus(String studentUid, AttendanceStatus newStatus) {
    setState(() {
      _attendanceStatusMap[studentUid] = newStatus;
    });
  }

  Future<void> _saveAttendance(
      ClassModel? selectedClass, List<StudentModel> students) async {
    if (selectedClass == null) {
      CommonMessageBar.showError(context, 'Lütfen yoklama için bir sınıf seçin.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    final todayStr = DateTime.now().toIso8601String().split('T').first;
    final course = _selectedCourseName ??
        (selectedClass.courses.isNotEmpty
            ? selectedClass.courses.first
            : 'Matematik');

    final records = students.map((s) {
      final uiStatus = _attendanceStatusMap[s.uid] ?? AttendanceStatus.present;
      final modelStatus = uiStatus == AttendanceStatus.absent
          ? model.AttendanceStatus.absent
          : (uiStatus == AttendanceStatus.excused
              ? model.AttendanceStatus.excused
              : model.AttendanceStatus.present);

      return model.AttendanceRecordModel(
        id: s.uid,
        classId: selectedClass.id,
        studentId: s.uid,
        studentName: s.fullName,
        date: todayStr,
        courseName: course,
        time: '1. Ders',
        status: modelStatus,
        teacherUid: user?.uid,
      );
    }).toList();

    final absentCount =
        records.where((r) => r.status == model.AttendanceStatus.absent).length;

    final teacherName =
        context.read<TeacherProfileViewModel>().state.displayName;

    await context.read<AttendanceViewModel>().saveAttendance(
          classId: selectedClass.id,
          date: todayStr,
          records: records,
          className: selectedClass.name,
          teacherName: teacherName.isNotEmpty ? teacherName : null,
        );

    if (!mounted) return;

    CommonMessageBar.showError(
      context,
      '${selectedClass.name} $course dersi yoklaması kaydedildi. $absentCount öğrenci velisine anlık devamsızlık bildirimi gönderildi.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final classVm = context.watch<ClassViewModel>();
    final attendanceVm = context.watch<AttendanceViewModel>();
    final classes = classVm.state.classes;

    if (_selectedClassId == null && classes.isNotEmpty) {
      _selectedClassId = classes.first.id;
    }

    final selectedClass = classes.cast<ClassModel?>().firstWhere(
          (c) => c?.id == _selectedClassId,
          orElse: () => classes.isNotEmpty ? classes.first : null,
        );

    final todayStr = DateTime.now().toIso8601String().split('T').first;
    if (selectedClass != null) {
      final syncKey = '${selectedClass.id}|$todayStr';
      if (_lastSyncedClassKey != syncKey) {
        _lastSyncedClassKey = syncKey;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          context.read<AttendanceViewModel>().listenToAttendanceForDate(
                classId: selectedClass.id,
                date: todayStr,
              );
        });
      }
      _syncSavedRecords(attendanceVm.state.records);
    }

    final List<String> activeCourses = selectedClass != null && selectedClass.courses.isNotEmpty
        ? selectedClass.courses
        : (selectedClass?.isMiddleSchool == true
            ? const [
                'Matematik',
                'Türkçe',
                'Fen Bilimleri',
                'Sosyal Bilgiler',
                'İngilizce',
                'Din Kültürü',
                'T.C. İnkılap Tarihi',
              ]
            : const [
                'Matematik',
                'Türkçe',
                'Hayat Bilgisi',
                'Fen Bilimleri',
                'Görsel Sanatlar',
                'Müzik',
              ]);

    if (_selectedCourseName == null && activeCourses.isNotEmpty) {
      _selectedCourseName = activeCourses.first;
    }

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
                    const SizedBox(height: 14),

                    // Sınıf Seçim Çipleri
                    if (classes.isNotEmpty) ...[
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          clipBehavior: Clip.none,
                          padding: const EdgeInsets.only(left: 16, right: 16, top: 2, bottom: 6),
                          scrollDirection: Axis.horizontal,
                          itemCount: classes.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cls = classes[index];
                            final isSelected = cls.id == selectedClass?.id;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedClassId = cls.id;
                                  _attendanceStatusMap.clear();
                                  if (cls.courses.isNotEmpty) {
                                    _selectedCourseName = cls.courses.first;
                                  }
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
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.activeBorderColor
                                        : AppColors.borderColor,
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isSelected
                                          ? AppColors.activeBorderColor
                                          : AppColors.borderColor,
                                      offset: const Offset(2.5, 2.5),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    cls.name,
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
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Sınıfın Ders Çipleri
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          clipBehavior: Clip.none,
                          padding: const EdgeInsets.only(left: 16, right: 16, top: 2, bottom: 6),
                          scrollDirection: Axis.horizontal,
                          itemCount: activeCourses.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final course = activeCourses[index];
                            final isSelected = course == _selectedCourseName;
                            final color = AppColors.getCourseColor(course);
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedCourseName = course;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected ? color : Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected ? color : AppColors.borderColor,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isSelected ? color : AppColors.borderColor,
                                      offset: const Offset(2, 2),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    course,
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
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Sınıfa Ait Gerçek Öğrenci Listesi Stream
                    if (selectedClass != null)
                      StreamBuilder<List<StudentModel>>(
                        stream: context
                            .read<ClassViewModel>()
                            .streamStudentsForClass(selectedClass.id),
                        builder: (context, snapshot) {
                          final students = snapshot.data ?? const [];

                          final absentCount = students.where((s) {
                            final status =
                                _attendanceStatusMap[s.uid] ?? AttendanceStatus.present;
                            return status == AttendanceStatus.absent;
                          }).length;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Ders Bilgi & Özet Kartı
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: _buildAttendanceSummaryCard(
                                  className: selectedClass.name,
                                  courseName: _selectedCourseName ?? 'Matematik',
                                  totalStudents: students.length,
                                  absentCount: absentCount,
                                  onMarkAllPresent: () => _markAllPresent(students),
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Öğrenci Listesi Başlığı
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: Row(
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
                                    Row(
                                      children: [
                                        Text(
                                          '${students.length} Öğrenci',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: 'Sora',
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        GestureDetector(
                                          onTap: () => AddStudentDialog.show(
                                            context,
                                            classId: selectedClass.id,
                                            className: selectedClass.name,
                                          ),
                                          child: const Row(
                                            children: [
                                              Icon(
                                                Icons.add_rounded,
                                                size: 14,
                                                color: AppColors.secondaryColor,
                                              ),
                                              Text(
                                                'Ekle',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                  fontFamily: 'Sora',
                                                  color: AppColors.secondaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),

                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                child: students.isEmpty
                                    ? _buildEmptyStateCard(
                                        'Bu sınıfa henüz öğrenci eklenmedi.',
                                        onAddStudent: () => AddStudentDialog.show(
                                          context,
                                          classId: selectedClass.id,
                                          className: selectedClass.name,
                                        ),
                                      )
                                    : Column(
                                        children: students
                                            .map(
                                              (student) => _buildStudentTile(
                                                student,
                                                selectedClass.name,
                                              ),
                                            )
                                            .toList(),
                                      ),
                              ),
                            ],
                          );
                        },
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: _buildEmptyStateCard(
                          'Henüz okulunuza tanımlı sınıf bulunmuyor. Yeni sınıf oluşturabilirsiniz.',
                          onAddStudent: () => CreateClassDialog.show(context),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Sabit Alt Aksiyon Barı
            if (selectedClass != null)
              StreamBuilder<List<StudentModel>>(
                stream: context
                    .read<ClassViewModel>()
                    .streamStudentsForClass(selectedClass.id),
                builder: (context, snapshot) {
                  final students = snapshot.data ?? const [];
                  return _buildBottomActionBar(
                    selectedClass: selectedClass,
                    students: students,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceSummaryCard({
    required String className,
    required String courseName,
    required int totalStudents,
    required int absentCount,
    required VoidCallback onMarkAllPresent,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.activeBorderColor, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.activeBorderColor,
            offset: Offset(3, 3),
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
                  '$className — $courseName',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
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
            onPressButton: onMarkAllPresent,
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

  Widget _buildStudentTile(StudentModel student, String? className) {
    final currentStatus =
        _attendanceStatusMap[student.uid] ?? AttendanceStatus.present;

    final noText = student.studentNo != null && student.studentNo!.isNotEmpty
        ? 'No: ${student.studentNo} · '
        : '';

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
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => StudentAttendanceDetailSheet.show(
                context,
                student: student,
                className: className,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'Sora',
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                      children: [
                        if (noText.isNotEmpty) TextSpan(text: noText),
                        const TextSpan(
                          text: 'Takvimi Gör ➔',
                          style: TextStyle(
                            color: AppColors.secondaryColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatusButton(
                studentUid: student.uid,
                label: 'VAR',
                targetStatus: AttendanceStatus.present,
                currentStatus: currentStatus,
                activeBgColor: AppColors.approveColor,
                activeBorderColor: AppColors.approveBorderColor,
              ),
              const SizedBox(width: 4),
              _buildStatusButton(
                studentUid: student.uid,
                label: 'YOK',
                targetStatus: AttendanceStatus.absent,
                currentStatus: currentStatus,
                activeBgColor: AppColors.turkishColor,
                activeBorderColor: AppColors.turkishBorderColor,
              ),
              const SizedBox(width: 4),
              _buildStatusButton(
                studentUid: student.uid,
                label: 'İZİNLİ',
                targetStatus: AttendanceStatus.excused,
                currentStatus: currentStatus,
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
    required String studentUid,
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
      onPressButton: () => _updateStudentStatus(studentUid, targetStatus),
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

  Widget _buildBottomActionBar({
    required ClassModel? selectedClass,
    required List<StudentModel> students,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: CustomButton(
        width: double.infinity,
        onPressButton: () => _saveAttendance(selectedClass, students),
        height: 50,
        borderRadius: 20,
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

  Widget _buildEmptyStateCard(String text, {VoidCallback? onAddStudent}) {
    return Container(
      padding: const EdgeInsets.all(20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor, width: 2),
      ),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontFamily: 'Sora',
              fontSize: 13,
            ),
          ),
          if (onAddStudent != null) ...[
            const SizedBox(height: 12),
            CustomButton(
              minimumSize: const Size(0, 32),
              borderRadius: 12,
              borderColor: AppColors.activeBorderColor,
              borderWidth: 2,
              backgroundColor: AppColors.secondaryColor,
              onPressButton: onAddStudent,
              child: const Text(
                '+ Öğrenci Ekle',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
