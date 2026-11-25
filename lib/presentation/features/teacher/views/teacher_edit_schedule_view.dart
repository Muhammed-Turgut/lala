import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/schedule_item_model.dart';
import 'package:lala/presentation/view_models/schedule_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:lala/presentation/widgets/common/day_selector_widget.dart';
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

  final TextEditingController _classAndCourseController =
      TextEditingController();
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
      }
    });
  }

  @override
  void dispose() {
    _classAndCourseController.dispose();
    _topicController.dispose();
    _timeController.dispose();
    _classroomController.dispose();
    super.dispose();
  }

  Future<void> _addScheduleItem() async {
    if (_isSaving) return;

    final classCourse = _classAndCourseController.text.trim();
    final topic = _topicController.text.trim();
    final time = _timeController.text.trim();
    final room = _classroomController.text.trim();

    if (classCourse.isEmpty || time.isEmpty) {
      CommonMessageBar.showError(
        context,
        'Lütfen en az Sınıf/Ders ve Ders Saatini giriniz.',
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

    final courseParts = classCourse.split('·');
    final className =
        courseParts.isNotEmpty ? courseParts[0].trim() : classCourse;
    final courseName =
        courseParts.length > 1 ? courseParts[1].trim() : 'Genel Ders';
    final rawClassId = className.replaceAll(' Sınıfı', '').trim();
    // Firebase doküman ID'sinde "/" işareti kullanılamaz. Örneğin "9/A" girilmişse "9-A" yapıyoruz.
    final classId = rawClassId.replaceAll('/', '-').replaceAll('\\', '-');

    final item = ScheduleItemModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      dayIndex: _selectedDayIndex,
      startTime: startTime,
      endTime: endTime,
      courseName: courseName,
      className: className,
      topicTitle: topic.isNotEmpty ? topic : 'Genel Konu İşlenişi',
      classroom: room.isNotEmpty ? room : 'Derslik 102',
      teacherName: teacherName,
      teacherUid: user.uid,
      classId: classId.isNotEmpty ? classId : null,
      status: ScheduleStatus.upcoming,
    );

    setState(() {
      _isSaving = true;
    });

    final success = await context.read<ScheduleViewModel>().saveItem(
          item: item,
          classId: classId.isNotEmpty ? classId : null,
        );

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      _classAndCourseController.clear();
      _topicController.clear();
      _timeController.clear();
      _classroomController.clear();

      CommonMessageBar.showError(
        context,
        'Yeni ders başarıyla programa eklendi.',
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
    final dayItems = scheduleVm.state.items
        .where((item) => item.dayIndex == _selectedDayIndex)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: Column(
          children: [
            // Üst Bar (Header)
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
                  const Text(
                    'Ders Programımı Düzenle',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.black87,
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
                          CustomTextField(
                            controller: _classAndCourseController,
                            labelText: 'Sınıf ve Ders',
                            hintText: 'Örn: 4-A · Matematik',
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            controller: _timeController,
                            labelText: 'Ders Saati',
                            hintText: 'Örn: 08:30 - 09:10',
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
                          const SizedBox(height: 14),
                          CustomButton(
                            height: 42,
                            backgroundColor: AppColors.secondaryColor,
                            borderColor: AppColors.activeBorderColor,
                            borderWidth: 2,
                            onPressButton: _addScheduleItem,
                            child: const Text(
                              '+ Bu Dersi Programa Ekle',
                              style: TextStyle(
                                fontSize: 13,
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
                    Text(
                      '📅 ${DaySelectorWidget.defaultDays[_selectedDayIndex].name} Ders Çizelgesi (${dayItems.length} Ders)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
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
