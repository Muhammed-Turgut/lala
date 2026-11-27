import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/constants/meb_curriculum_data.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/schedule_item_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/schedule_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:lala/presentation/widgets/common/day_selector_widget.dart';
import 'package:lala/presentation/widgets/dialogs/create_class_dialog.dart';
import 'package:provider/provider.dart';

class TeacherEditScheduleView extends StatefulWidget {
  const TeacherEditScheduleView({super.key});

  @override
  State<TeacherEditScheduleView> createState() =>
      _TeacherEditScheduleViewState();
}

class _TeacherEditScheduleViewState extends State<TeacherEditScheduleView> {
  int _selectedDayIndex = 0; // 0: Pzt, 1: Sal, 2: Çar, 3: Per, 4: Cum
  bool _isSaving = false;
  bool _filterOnlySelectedClass = true;

  String? _selectedClassId;
  String? _selectedCourseName;

  final TextEditingController _topicController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _classroomController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        context.read<ScheduleViewModel>().listenToTeacherSchedule(user.uid);
        context.read<TeacherProfileViewModel>().listenToProfile(user.uid);
        context.read<ClassViewModel>().loadTeacherClasses(user.uid);
      }
    });
  }

  @override
  void dispose() {
    _topicController.dispose();
    _timeController.dispose();
    _classroomController.dispose();
    super.dispose();
  }

  Future<void> _pickTimeRange() async {
    CommonMessageBar.showError(
      context,
      'Lütfen önce dersin BAŞLANGIÇ saatini seçiniz.',
    );

    final startTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 30),
      helpText: 'DERS BAŞLANGIÇ SAATİ',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.secondaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (startTime == null) return;
    if (!mounted) return;

    CommonMessageBar.showError(
      context,
      'Lütfen şimdi dersin BİTİŞ saatini seçiniz.',
    );

    final endTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: (startTime.hour + (startTime.minute >= 20 ? 1 : 0)) % 24,
        minute: (startTime.minute + 40) % 60,
      ),
      helpText: 'DERS BİTİŞ SAATİ',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.secondaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    final startStr =
        '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
    final endStr = endTime != null
        ? '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}'
        : '';

    setState(() {
      _timeController.text = endStr.isNotEmpty ? '$startStr - $endStr' : startStr;
    });
  }

  Future<void> _addScheduleItem(ClassModel? selectedClass) async {
    if (_isSaving) return;

    if (selectedClass == null) {
      CommonMessageBar.showError(
        context,
        'Lütfen ders eklemek için bir sınıf seçiniz veya yeni sınıf oluşturunuz.',
      );
      return;
    }

    final courseName = _selectedCourseName ??
        (selectedClass.courses.isNotEmpty
            ? selectedClass.courses.first
            : 'Matematik');

    final topic = _topicController.text.trim();
    final time = _timeController.text.trim();
    final room = _classroomController.text.trim();

    if (time.isEmpty) {
      CommonMessageBar.showError(
        context,
        'Lütfen ders saatini belirleyiniz.',
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      CommonMessageBar.showError(
        context,
        'Oturum açmış kullanıcı bulunamadı.',
      );
      return;
    }

    final teacher = context.read<TeacherProfileViewModel>().state.teacher;
    final teacherName = teacher?.fullName.isNotEmpty == true
        ? teacher!.fullName
        : (user.displayName ?? 'Öğretmen');

    final times = time.split('-');
    final startTime = times.isNotEmpty ? times[0].trim() : time;
    final endTime = times.length > 1 ? times[1].trim() : '';

    final item = ScheduleItemModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      dayIndex: _selectedDayIndex,
      startTime: startTime,
      endTime: endTime,
      courseName: courseName,
      className: selectedClass.name,
      topicTitle: topic.isNotEmpty ? topic : 'Genel Konu İşlenişi',
      classroom: room.isNotEmpty ? room : 'Derslik 102',
      teacherName: teacherName,
      teacherUid: user.uid,
      classId: selectedClass.id,
      status: ScheduleStatus.upcoming,
    );

    setState(() {
      _isSaving = true;
    });

    final success = await context.read<ScheduleViewModel>().saveItem(
          item: item,
          classId: selectedClass.id,
        );

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      _topicController.clear();
      _timeController.clear();
      _classroomController.clear();

      CommonMessageBar.showError(
        context,
        'Yeni ders ${selectedClass.name} programa eklendi.',
      );
    } else {
      CommonMessageBar.showError(
        context,
        'Ders kaydedilirken hata oluştu. Lütfen tekrar deneyin.',
      );
    }
  }

  Future<void> _deleteScheduleItem(ScheduleItemModel item) async {
    final user = FirebaseAuth.instance.currentUser;
    final success = await context.read<ScheduleViewModel>().deleteItem(
          itemId: item.id,
          teacherUid: user?.uid,
          classId: item.classId,
        );

    if (!mounted) return;

    if (success) {
      CommonMessageBar.showError(context, 'Ders programdan kaldırıldı.');
    } else {
      CommonMessageBar.showError(context, 'Ders silinirken hata oluştu.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheduleVm = context.watch<ScheduleViewModel>();
    final classVm = context.watch<ClassViewModel>();
    final teacherVm = context.watch<TeacherProfileViewModel>();

    final classes = classVm.state.classes;
    final teacher = teacherVm.state.teacher;
    if (_selectedClassId == null && classes.isNotEmpty) {
      _selectedClassId = classes.first.id;
    }

    final selectedClass = classes.cast<ClassModel?>().firstWhere(
          (c) => c?.id == _selectedClassId,
          orElse: () => classes.isNotEmpty ? classes.first : null,
        );

    final schoolName = (teacher?.schoolName != null && teacher!.schoolName!.isNotEmpty)
        ? teacher.schoolName!
        : (selectedClass?.schoolName != null && selectedClass!.schoolName!.isNotEmpty
            ? selectedClass.schoolName!
            : 'Okul Belirtilmedi');

    final mebCourses = selectedClass != null
        ? MebCurriculumData.coursesForGrade(selectedClass.gradeLevel)
            .map((e) => e.displayName)
            .toList()
        : const <String>[];

    final List<String> activeCourses =
        selectedClass != null && selectedClass.courses.isNotEmpty
            ? selectedClass.courses
            : (mebCourses.isNotEmpty
                ? mebCourses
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

    final rawDayItems = scheduleVm.state.items
        .where((item) => item.dayIndex == _selectedDayIndex)
        .toList();

    final dayItems = rawDayItems.where((item) {
      if (!_filterOnlySelectedClass || selectedClass == null) return true;
      return item.classId == selectedClass.id ||
          item.className == selectedClass.name;
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: Column(
          children: [
            // Üst Bar (Header + Okul Rozeti)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Column(
                children: [
                  Row(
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
                      const Expanded(
                        child: Text(
                          'Ders Programımı Düzenle',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Okul Adı Rozeti
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryColor.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.secondaryColor, width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.school_rounded,
                          size: 16,
                          color: AppColors.secondaryColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          schoolName,
                          style: const TextStyle(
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
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Gün Seçici Çipleri
                    DaySelectorWidget(
                      selectedIndex: _selectedDayIndex,
                      useShortNames: false,
                      onDaySelected: (index) {
                        setState(() {
                          _selectedDayIndex = index;
                        });
                      },
                    ),
                    const SizedBox(height: 18),

                    // Yeni Ders Ekleme Kartı
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.add_circle_outline_rounded,
                                color: AppColors.secondaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${DaySelectorWidget.defaultDays[_selectedDayIndex].name} Gününe Ders Ekle',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Okulun Kayıtlı Sınıfları Çipler Ekrani
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Okul Sınıflarınız',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: Colors.black87,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => CreateClassDialog.show(context),
                                child: const Row(
                                  children: [
                                    Icon(Icons.add_rounded, size: 14, color: AppColors.secondaryColor),
                                    Text(
                                      'Yeni Sınıf Ekle',
                                      style: TextStyle(
                                        fontSize: 11,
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
                          const SizedBox(height: 8),

                          if (classes.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Henüz okulunuza kayıtlı sınıf bulunmuyor. Yandaki "Yeni Sınıf Ekle" butonuna tıklayabilirsiniz.',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'Sora',
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          else
                            SizedBox(
                              height: 46,
                              child: ListView.separated(
                                clipBehavior: Clip.none,
                                padding: const EdgeInsets.only(top: 2, bottom: 6, left: 2, right: 8),
                                scrollDirection: Axis.horizontal,
                                itemCount: classes.length,
                                separatorBuilder: (_, _) => const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final cls = classes[index];
                                  final isSelected = cls.id == selectedClass?.id || cls.id == _selectedClassId;
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedClassId = cls.id;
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
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColors.secondaryColor
                                              : AppColors.borderColor,
                                          width: 2,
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
                          const SizedBox(height: 14),

                          // Sınıfa Ait Ders Çipleri
                          const Text(
                            'Sınıfın Dersi',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 44,
                            child: ListView.separated(
                              clipBehavior: Clip.none,
                              padding: const EdgeInsets.only(top: 2, bottom: 6, left: 2, right: 8),
                              scrollDirection: Axis.horizontal,
                              itemCount: activeCourses.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final courseName = activeCourses[index];
                                final isSelected = _selectedCourseName == courseName;
                                final color = AppColors.getCourseColor(courseName);
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedCourseName = courseName;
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
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isSelected
                                            ? color
                                            : AppColors.borderColor,
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: isSelected
                                              ? color
                                              : AppColors.borderColor,
                                          offset: const Offset(2, 2),
                                          blurRadius: 0,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        courseName,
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
                          const SizedBox(height: 14),

                          // Ders Saati Seçici
                          GestureDetector(
                            onTap: _pickTimeRange,
                            child: AbsorbPointer(
                              child: CustomTextField(
                                controller: _timeController,
                                labelText: 'Ders Saati',
                                hintText: 'Saat Seçiniz (Örn: 08:30 - 09:10)',
                                suffixIcon: const Icon(
                                  Icons.access_time_filled_rounded,
                                  color: AppColors.secondaryColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          CustomTextField(
                            controller: _topicController,
                            labelText: 'Konu Kazanımı (Opsiyonel)',
                            hintText: 'Örn: Kesirlerle İşlemler',
                          ),
                          const SizedBox(height: 10),

                          CustomTextField(
                            controller: _classroomController,
                            labelText: 'Derslik / Sınıf (Opsiyonel)',
                            hintText: 'Örn: Derslik 102',
                          ),
                          const SizedBox(height: 16),

                          CustomButton(
                            height: 44,
                            backgroundColor: AppColors.secondaryColor,
                            borderColor: AppColors.activeBorderColor,
                            borderWidth: 2,
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.activeBorderColor,
                                offset: Offset(3, 3),
                                blurRadius: 0,
                              ),
                            ],
                            isLoading: _isSaving,
                            onPressButton: () => _addScheduleItem(selectedClass),
                            child: const Text(
                              '+ Bu Dersi Programa Ekle',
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
                    const SizedBox(height: 24),

                    // Mevcut Günün Ders Programı Listesi
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '📅 ${DaySelectorWidget.defaultDays[_selectedDayIndex].name} Çizelgesi (${dayItems.length} Ders)',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        if (selectedClass != null) ...[
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _filterOnlySelectedClass =
                                    !_filterOnlySelectedClass;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _filterOnlySelectedClass
                                    ? AppColors.secondaryColor.withAlpha(25)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _filterOnlySelectedClass
                                      ? AppColors.secondaryColor
                                      : AppColors.borderColor,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _filterOnlySelectedClass
                                        ? Icons.filter_alt_rounded
                                        : Icons.filter_alt_off_rounded,
                                    size: 14,
                                    color: _filterOnlySelectedClass
                                        ? AppColors.secondaryColor
                                        : Colors.grey[700],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _filterOnlySelectedClass
                                        ? selectedClass.name
                                        : 'Tüm Sınıflar',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Sora',
                                      color: _filterOnlySelectedClass
                                          ? AppColors.secondaryColor
                                          : Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (dayItems.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.borderColor,
                            width: 2,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Bu güne henüz ders eklenmedi.',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                              fontFamily: 'Sora',
                            ),
                          ),
                        ),
                      )
                    else
                      ...dayItems.map(
                        (item) {
                          final timeStr = item.endTime.isNotEmpty
                              ? '${item.startTime} - ${item.endTime}'
                              : item.startTime;
                          final titleStr =
                              '${item.className ?? item.classId ?? ''} · ${item.courseName}';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.borderColor,
                                width: 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.borderColor,
                                  offset: Offset(2, 2),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondaryColor
                                        .withAlpha(20),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.secondaryColor,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    timeStr,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Sora',
                                      color: AppColors.secondaryColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        titleStr,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          fontFamily: 'Sora',
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${item.topicTitle} · ${item.classroom}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontFamily: 'Sora',
                                          color: Colors.grey[700],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.turkishColor,
                                    size: 20,
                                  ),
                                  onPressed: () => _deleteScheduleItem(item),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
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
