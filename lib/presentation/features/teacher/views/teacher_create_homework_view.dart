import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_switch.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

class TeacherCreateHomeworkView extends StatefulWidget {
  const TeacherCreateHomeworkView({this.existingHomework, super.key});

  final ClassHomeworkModel? existingHomework;

  @override
  State<TeacherCreateHomeworkView> createState() =>
      _TeacherCreateHomeworkViewState();
}

class _TeacherCreateHomeworkViewState
    extends State<TeacherCreateHomeworkView> {
  final _pageRangeController = TextEditingController();
  final _descController = TextEditingController();
  final _dueDateController = TextEditingController();
  bool _isLoading = false;
  bool _aiEvaluationEnabled = true;
  String? _selectedCourseName;
  String? _attachedPdfName;
  DateTime? _selectedDateTime;

  @override
  void initState() {
    super.initState();
    if (widget.existingHomework != null) {
      _selectedCourseName = widget.existingHomework!.courseName;
      _descController.text = widget.existingHomework!.description;
      _dueDateController.text = widget.existingHomework!.dueDate;
      _pageRangeController.text = widget.existingHomework!.pageRange ?? '';
      _aiEvaluationEnabled = widget.existingHomework!.aiEvaluationEnabled;
      if (widget.existingHomework!.pdfUrl != null) {
        _attachedPdfName = 'calisma_yapragi_odev.pdf';
      }
    }

    _pageRangeController.addListener(_onTextChanged);
    _descController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _pageRangeController.removeListener(_onTextChanged);
    _descController.removeListener(_onTextChanged);
    _pageRangeController.dispose();
    _descController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _selectedCourseName != null &&
      _selectedCourseName!.isNotEmpty &&
      _descController.text.trim().isNotEmpty;

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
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

    if (pickedDate == null) return;
    if (!mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime ?? now),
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

    final finalDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime?.hour ?? 17,
      pickedTime?.minute ?? 0,
    );

    setState(() {
      _selectedDateTime = finalDateTime;
      final dayStr = finalDateTime.day.toString().padLeft(2, '0');
      final monthStr = finalDateTime.month.toString().padLeft(2, '0');
      final yearStr = finalDateTime.year.toString();
      final hourStr = finalDateTime.hour.toString().padLeft(2, '0');
      final minStr = finalDateTime.minute.toString().padLeft(2, '0');

      _dueDateController.text =
          '$dayStr.$monthStr.$yearStr · Saat: $hourStr:$minStr';
    });
  }

  void _attachPdfDocument() {
    setState(() {
      _attachedPdfName =
          'odev_calisma_yapragi_${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}.pdf';
    });
    CommonMessageBar.showError(
      context,
      'Çalışma yaprağı PDF olarak ödeve eklendi.',
    );
  }

  void _addNewCourseToSelectedClass(String classId) {
    final courseController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.scaffoldColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.borderColor, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Sınıfa Yeni Ders Ekle',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                  ),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: courseController,
                  labelText: 'Ders Adı',
                  hintText: 'Örn: Bilişim Teknolojileri',
                ),
                const SizedBox(height: 18),
                CustomButton(
                  borderRadius: 14,
                  borderColor: AppColors.activeBorderColor,
                  borderWidth: 2,
                  backgroundColor: AppColors.secondaryColor,
                  onPressButton: () async {
                    final text = courseController.text.trim();
                    if (text.isEmpty) return;
                    Navigator.pop(dialogContext);
                    await context.read<ClassViewModel>().addCourseToClass(
                          classId: classId,
                          courseName: text,
                        );
                    setState(() {
                      _selectedCourseName = text;
                    });
                    if (!mounted) return;
                    if (context.mounted) {
                      CommonMessageBar.showError(
                        context,
                        '$text dersi sınıfa eklendi.',
                      );
                    }
                  },
                  child: const Text(
                    'Dersi Ekle',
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
        );
      },
    );
  }

  Future<void> _delete() async {
    if (widget.existingHomework == null || _isLoading) return;

    final classId = context.read<ClassViewModel>().state.selectedClassId;
    if (classId == null || classId.isEmpty) return;

    setState(() => _isLoading = true);

    final success = await context.read<ClassViewModel>().deleteHomework(
          classId: classId,
          homeworkId: widget.existingHomework!.id,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      CommonMessageBar.showError(context, 'Ödev başarıyla silindi.');
      if (context.canPop()) {
        context.pop();
      } else {
        Navigator.of(context).pop();
      }
    } else {
      CommonMessageBar.showError(
        context,
        'Ödev silinirken hata oluştu. Lütfen tekrar deneyin.',
      );
    }
  }

  Future<void> _submit() async {
    if (!_isValid || _isLoading) return;

    final courseName = _selectedCourseName!;
    final desc = _descController.text.trim();
    final pageRange = _pageRangeController.text.trim();
    final dueDate = _dueDateController.text.trim().isNotEmpty
        ? _dueDateController.text.trim()
        : 'Yarın · Saat: 17:00';

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      CommonMessageBar.showError(context, 'Oturum açmış öğretmen bulunamadı.');
      return;
    }

    final classId = context.read<ClassViewModel>().state.selectedClassId;
    if (classId == null || classId.isEmpty) {
      CommonMessageBar.showError(
        context,
        'Lütfen ödev yayınlamak istediğiniz sınıfı seçin.',
      );
      return;
    }

    setState(() => _isLoading = true);

    final bool success;
    if (widget.existingHomework != null) {
      final updated = widget.existingHomework!.copyWith(
        courseName: courseName,
        description: desc,
        dueDate: dueDate,
        pageRange: pageRange.isNotEmpty ? pageRange : null,
        aiEvaluationEnabled: _aiEvaluationEnabled,
        pdfUrl: _attachedPdfName != null ? 'https://storage/pdf/odev.pdf' : null,
      );
      success = await context.read<ClassViewModel>().updateHomework(
            classId: classId,
            homework: updated,
          );
    } else {
      success = await context.read<ClassViewModel>().addHomework(
            classId: classId,
            courseName: courseName,
            description: desc,
            dueDate: dueDate,
            teacherUid: user.uid,
          );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      CommonMessageBar.showError(
        context,
        widget.existingHomework != null
            ? 'Ödev bilgileri başarıyla güncellendi.'
            : 'Yeni ödev başarıyla yayınlandı.',
      );
      if (context.canPop()) {
        context.pop();
      } else {
        Navigator.of(context).pop();
      }
    } else {
      CommonMessageBar.showError(
        context,
        'Ödev kaydedilirken hata oluştu. Lütfen tekrar deneyin.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final classVm = context.watch<ClassViewModel>();
    final classes = classVm.state.classes;
    final selectedClassId = classVm.state.selectedClassId;

    final selectedClass = classes.cast<ClassModel?>().firstWhere(
          (c) => c?.id == selectedClassId,
          orElse: () => classes.isNotEmpty ? classes.first : null,
        );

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
            // Header Bar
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
                  Text(
                    widget.existingHomework != null
                        ? 'Ödevi Düzenle'
                        : 'Yeni Ödev Yayınla',
                    style: const TextStyle(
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
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Target Class Selector (Hedef Sınıf)
                    if (classes.isNotEmpty) ...[
                      const Text(
                        'Hedef Sınıf Seçimi',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: classes.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cls = classes[index];
                            final isSelected = cls.id == selectedClassId;
                            return GestureDetector(
                              onTap: () {
                                context.read<ClassViewModel>().selectClass(cls.id);
                              },
                              child: Container(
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
                                ),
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
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],

                    // Dinamik Ders Seçim Çipleri
                    const Text(
                      'Sınıfa Ait Ders Seçimi',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        clipBehavior: Clip.none,
                        scrollDirection: Axis.horizontal,
                        children: [
                          ...activeCourses.map((courseName) {
                            final isSelected = _selectedCourseName == courseName;
                            final color = AppColors.getCourseColor(courseName);
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedCourseName = courseName;
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected ? color : Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isSelected
                                          ? color
                                          : AppColors.borderColor,
                                      width: 2,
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
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        fontFamily: 'Sora',
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                          if (selectedClass != null)
                            GestureDetector(
                              onTap: () =>
                                  _addNewCourseToSelectedClass(selectedClass.id),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.secondaryColor.withAlpha(20),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.secondaryColor,
                                    width: 2,
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.add_rounded,
                                      color: AppColors.secondaryColor,
                                      size: 18,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Ders Ekle',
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
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Ödev Detayları Kartı
                    Container(
                      padding: const EdgeInsets.all(18),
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
                          const Row(
                            children: [
                              Icon(
                                Icons.edit_note_rounded,
                                color: AppColors.secondaryColor,
                                size: 22,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Ödev Bilgileri',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          CustomTextField(
                            controller: _pageRangeController,
                            labelText: 'Konu / Sayfa Aralığı',
                            hintText: 'Örn: Sayfa 42 - 48 Alıştırmaları',
                          ),
                          const SizedBox(height: 14),

                          CustomTextField(
                            controller: _descController,
                            labelText: 'Ödev Açıklaması ve Detayları',
                            hintText:
                                '1-5 arası problemleri çözüp sistemden fotoğraflarını yükleyiniz...',
                            maxLines: 4,
                          ),
                          const SizedBox(height: 14),

                          // Tarih Seçici
                          GestureDetector(
                            onTap: _pickDateTime,
                            child: AbsorbPointer(
                              child: CustomTextField(
                                controller: _dueDateController,
                                labelText: 'Son Teslim Tarihi ve Saati',
                                hintText: 'Takvimden Tarih Seçiniz',
                                suffixIcon: const Icon(
                                  Icons.calendar_month_rounded,
                                  color: AppColors.secondaryColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // PDF / Çalışma Yaprağı Yükleme Butonu
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.scaffoldColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.borderColor,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.picture_as_pdf_rounded,
                                  color: AppColors.turkishColor,
                                  size: 24,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _attachedPdfName ?? 'PDF / Çözümlü Çalışma Yaprağı Ekle',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'Sora',
                                      color: _attachedPdfName != null
                                          ? AppColors.turkishColor
                                          : Colors.grey[700],
                                    ),
                                  ),
                                ),
                                CustomButton(
                                  minimumSize: const Size(0, 30),
                                  borderRadius: 10,
                                  borderColor: AppColors.turkishBorderColor,
                                  borderWidth: 1.5,
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.turkishColor,
                                  vertical: 4,
                                  horizontal: 10,
                                  onPressButton: _attachPdfDocument,
                                  child: Text(
                                    _attachedPdfName == null ? '+ PDF Ekle' : 'Değiştir',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Sora',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Yapay Zekâ Değerlendirme Şalteri Kartı
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.purpleBorderColor,
                          width: 2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.purpleBorderColor,
                            offset: Offset(2, 2),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: AppColors.purpleColor,
                            size: 26,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '🤖 Yapay Zekâ Kontrol Etsin',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Açıldığında öğrenciler ödev çözümlerinin fotoğrafını yükler, AI otomatik değerlendirip tüm sınıfı puanlar.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontFamily: 'Sora',
                                    color: Colors.grey[600],
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          CustomSwitch(
                            value: _aiEvaluationEnabled,
                            onChanged: (val) {
                              setState(() {
                                _aiEvaluationEnabled = val;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Actions Area (Yayınla / Sil & Kaydet)
                    if (widget.existingHomework != null)
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              borderRadius: 16,
                              borderColor: AppColors.turkishBorderColor,
                              borderWidth: 2,
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.turkishColor,
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.turkishBorderColor,
                                  offset: Offset(3, 3),
                                  blurRadius: 0,
                                ),
                              ],
                              isLoading: _isLoading,
                              onPressButton: _isLoading ? null : _delete,
                              child: const Text(
                                'Ödevi Sil',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomButton(
                              borderRadius: 16,
                              borderColor: _isValid
                                  ? AppColors.activeBorderColor
                                  : AppColors.borderColor,
                              borderWidth: 2,
                              backgroundColor:
                                  _isValid ? AppColors.secondaryColor : Colors.grey[300],
                              boxShadow: [
                                BoxShadow(
                                  color: _isValid
                                      ? AppColors.activeBorderColor
                                      : Colors.grey[400]!,
                                  offset: const Offset(3, 3),
                                  blurRadius: 0,
                                ),
                              ],
                              isLoading: _isLoading,
                              onPressButton: _isValid && !_isLoading ? _submit : null,
                              child: Text(
                                'Değişiklikleri Kaydet',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: _isValid ? Colors.white : Colors.grey[600],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      CustomButton(
                        borderRadius: 16,
                        borderColor: _isValid
                            ? AppColors.activeBorderColor
                            : AppColors.borderColor,
                        borderWidth: 2,
                        backgroundColor:
                            _isValid ? AppColors.secondaryColor : Colors.grey[300],
                        boxShadow: [
                          BoxShadow(
                            color: _isValid
                                ? AppColors.activeBorderColor
                                : Colors.grey[400]!,
                            offset: const Offset(3, 3),
                            blurRadius: 0,
                          ),
                        ],
                        isLoading: _isLoading,
                        onPressButton: _isValid && !_isLoading ? _submit : null,
                        child: Text(
                          'Ödevi Yayınla',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: _isValid ? Colors.white : Colors.grey[600],
                          ),
                        ),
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
