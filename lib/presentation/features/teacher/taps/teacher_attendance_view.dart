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
  String _selectedClass = '4-A Matematik (1. Ders)';
  final Map<int, AttendanceStatus> _attendanceMap = {};

  final List<String> _studentNames = const [
    'Ali Yılmaz',
    'Ayşe Demir',
    'Can Öztürk',
    'Deniz Kaya',
    'Elif Şahin',
    'Emre Çelik',
    'Zeynep Yılmaz',
  ];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < _studentNames.length; i++) {
      _attendanceMap[i] = AttendanceStatus.present;
    }
  }

  void _saveAttendance() {
    final absentCount = _attendanceMap.values
        .where((s) => s == AttendanceStatus.absent)
        .length;

    CommonMessageBar.showError(
      context,
      'Yoklama kaydedildi. $absentCount öğrenci velisine devamsızlık bildirimi gönderildi.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Ders Yoklaması',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Sora',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildHeaderSelector(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _studentNames.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final status = _attendanceMap[index] ?? AttendanceStatus.present;
                return _buildStudentTile(index, _studentNames[index], status);
              },
            ),
          ),
          _buildBottomActionArea(),
        ],
      ),
    );
  }

  Widget _buildHeaderSelector() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.borderColor),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ders ve Saat Seçimi',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontFamily: 'Sora',
            ),
          ),
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            initialValue: _selectedClass,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.borderColor),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: '4-A Matematik (1. Ders)',
                child: Text('4-A Matematik · 09:00 - 09:40'),
              ),
              DropdownMenuItem(
                value: '2-B Matematik (3. Ders)',
                child: Text('2-B Matematik · 10:40 - 11:20'),
              ),
              DropdownMenuItem(
                value: '3-C Matematik (5. Ders)',
                child: Text('3-C Matematik · 13:00 - 13:40'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedClass = value;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStudentTile(
      int index, String name, AttendanceStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: status == AttendanceStatus.absent
              ? AppColors.turkishColor
              : AppColors.borderColor,
          width: status == AttendanceStatus.absent ? 2 : 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.secondaryColor.withAlpha(30),
                child: Text(
                  name[0],
                  style: const TextStyle(
                    color: AppColors.secondaryColor,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Sora',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Sora',
                  fontSize: 14,
                ),
              ),
            ],
          ),
          Row(
            children: [
              _buildStatusButton(
                index: index,
                label: 'VAR',
                targetStatus: AttendanceStatus.present,
                currentStatus: status,
                activeColor: AppColors.approveColor,
              ),
              const SizedBox(width: 4),
              _buildStatusButton(
                index: index,
                label: 'YOK',
                targetStatus: AttendanceStatus.absent,
                currentStatus: status,
                activeColor: AppColors.turkishColor,
              ),
              const SizedBox(width: 4),
              _buildStatusButton(
                index: index,
                label: 'İZİNLİ',
                targetStatus: AttendanceStatus.excused,
                currentStatus: status,
                activeColor: AppColors.socialStudiesColor,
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
    required Color activeColor,
  }) {
    final isSelected = targetStatus == currentStatus;
    return InkWell(
      onTap: () {
        setState(() {
          _attendanceMap[index] = targetStatus;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 11,
            fontFamily: 'Sora',
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActionArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.borderColor)),
      ),
      child: CustomButton(
        onPressButton: _saveAttendance,
        height: 48,
        child: const Text(
          'Yoklamayı Kaydet & Veliye Bildir',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            fontFamily: 'Sora',
          ),
        ),
      ),
    );
  }
}
