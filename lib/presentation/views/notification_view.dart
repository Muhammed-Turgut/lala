import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/attendance_model.dart';
import 'package:lala/presentation/view_models/attendance_view_model.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:provider/provider.dart';

typedef _NotificationItem = ({
  String title,
  String subtitle,
  String meta,
  String iconAsset,
  Color accentColor,
  Color borderColor,
  DateTime sortTime,
});

class NotificationView extends StatefulWidget {
  const NotificationView({super.key});

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final profileState = context.read<ParentProfileViewModel>().state;
      final student = profileState.selectedStudent;
      final classId = profileState.selectedClassId;
      if (student != null && classId != null && classId.isNotEmpty) {
        context.read<AttendanceViewModel>().loadRecentStudentAttendance(
              classId: classId,
              studentId: student.uid,
              days: 7,
            );
      }
    });
  }

  List<_NotificationItem> _buildNotifications({
    required String? currentUid,
    required ParentProfileState profileState,
    required AttendanceState attendanceState,
    required ClassState classState,
    required ChatState chatState,
  }) {
    final items = <_NotificationItem>[];
    final student = profileState.selectedStudent;

    // 1. Yoklama bildirimleri
    final attendanceRecords = attendanceState.studentHistory.isNotEmpty
        ? attendanceState.studentHistory
        : (attendanceState.todayStudentRecord != null
            ? [attendanceState.todayStudentRecord!]
            : const <AttendanceRecordModel>[]);

    for (final rec in attendanceRecords) {
      final String statusTitle;
      final Color accent;
      final Color border;
      switch (rec.status) {
        case AttendanceStatus.absent:
          statusTitle = '${rec.studentName} · Devamsızlık Bildirimi';
          accent = AppColors.turkishColor;
          border = AppColors.turkishBorderColor;
        case AttendanceStatus.excused:
          statusTitle = '${rec.studentName} · İzinli Yoklama Kaydı';
          accent = AppColors.socialStudiesColor;
          border = AppColors.socialStudiesBorderColor;
        case AttendanceStatus.present:
          statusTitle = '${rec.studentName} · Yoklama Alındı (Derste)';
          accent = AppColors.approveColor;
          border = AppColors.approveBorderColor;
      }

      items.add((
        title: statusTitle,
        subtitle: '${rec.courseName} · Saat ${rec.time}',
        meta: rec.date,
        iconAsset: AppAssets.userCheckIcon,
        accentColor: accent,
        borderColor: border,
        sortTime: rec.createdAt ??
            DateTime.tryParse(rec.date) ??
            DateTime.fromMillisecondsSinceEpoch(0),
      ));
    }

    // 2. Sınıf duyuruları
    for (final feed in classState.feeds.take(10)) {
      items.add((
        title: 'Sınıf Duyurusu: ${feed.title}',
        subtitle: feed.content,
        meta: '${feed.teacherName} · ${feed.date}',
        iconAsset: AppAssets.notificationIcon,
        accentColor: AppColors.purpleColor,
        borderColor: AppColors.purpleBorderColor,
        sortTime: feed.createdAt ??
            DateTime.tryParse(feed.date) ??
            DateTime.fromMillisecondsSinceEpoch(0),
      ));
    }

    // 3. Aktif ödevler
    for (final hw in classState.homeworks.take(10)) {
      final isDone = hw.isCompletedFor(student?.uid);
      items.add((
        title: isDone
            ? '${hw.courseName} Ödevi Tamamlandı'
            : 'Yeni ${hw.courseName} Ödevi',
        subtitle: hw.description,
        meta: 'Son Teslim: ${hw.dueDate}',
        iconAsset: AppAssets.schoolBagIcon,
        accentColor:
            isDone ? AppColors.approveColor : AppColors.secondaryColor,
        borderColor: isDone
            ? AppColors.approveBorderColor
            : AppColors.activeBorderColor,
        sortTime: hw.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
      ));
    }

    // 4. Okunmamış mesajlar
    for (final chat in chatState.chats.where((c) => c.unreadCount > 0)) {
      items.add((
        title: 'Yeni Mesaj: ${chat.displayTitleFor(currentUid)}',
        subtitle: chat.lastMessage,
        meta: chat.time,
        iconAsset: AppAssets.messageIcon,
        accentColor: AppColors.secondaryColor,
        borderColor: AppColors.activeBorderColor,
        sortTime:
            chat.lastMessageTime ?? DateTime.fromMillisecondsSinceEpoch(0),
      ));
    }

    items.sort((a, b) => b.sortTime.compareTo(a.sortTime));
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final profileState = context.watch<ParentProfileViewModel>().state;
    final attendanceState = context.watch<AttendanceViewModel>().state;
    final classState = context.watch<ClassViewModel>().state;
    final chatState = context.watch<ChatViewModel>().state;

    final notifications = _buildNotifications(
      currentUid: currentUid,
      profileState: profileState,
      attendanceState: attendanceState,
      classState: classState,
      chatState: chatState,
    );

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  const Text(
                    'Bildirimler',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (notifications.isEmpty) ...[
                const Spacer(),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        AppAssets.noNotificationImage,
                        height: 180,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Henüz Bildiriminiz Yok',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.0),
                        child: Text(
                          'Okul, öğretmenleriniz veya çocuğunuzun ders durumu ile ilgili yeni bir bildirim geldiğinde burada görüntülenecektir.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Sora',
                            color: Colors.black54,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
              ] else
                Expanded(
                  child: ListView.separated(
                    itemCount: notifications.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = notifications[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: item.borderColor,
                            width: 2.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: item.borderColor,
                              offset: const Offset(2.5, 2.5),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color:
                                    item.accentColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: item.borderColor,
                                  width: 1.5,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: SvgPicture.asset(
                                  item.iconAsset,
                                  colorFilter: ColorFilter.mode(
                                    item.accentColor,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Sora',
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.subtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: 'Sora',
                                      color: Colors.black87,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.meta,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Sora',
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
