import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/presentation/features/parent/taps/chat_detail_view.dart';
import 'package:lala/presentation/features/teacher/views/teacher_homework_analytics_view.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/view_models/notification_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:provider/provider.dart';

class NotificationDeepLinker {
  NotificationDeepLinker._();

  static void navigateForNotification(
    BuildContext context,
    AppNotificationModel item, {
    bool popCurrentScreen = false,
  }) {
    final chatVm = context.read<ChatViewModel>();

    if (item.recipientRole == NotificationRecipientRole.parent) {
      final parentVm = context.read<ParentProfileViewModel>();
      final curriculumVm = context.read<CurriculumViewModel>();

      // Varsa ilgili öğrenciyi aktif seç
      if (item.studentId != null && item.studentId!.isNotEmpty) {
        final idx = parentVm.state.children
            .indexWhere((s) => s.uid == item.studentId);
        if (idx >= 0) {
          parentVm.selectStudent(idx);
        }
      }

      if (item.type == AppNotificationType.chatMessage) {
        ChatItemModel? matchedChat;
        for (final c in chatVm.state.chats) {
          if (c.id == item.targetEntityId) {
            matchedChat = c;
            break;
          }
        }
        if (popCurrentScreen && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        if (matchedChat != null) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ChatDetailView(chatItem: matchedChat!),
            ),
          );
        } else {
          parentVm.setTabIndex(3);
        }
        return;
      }

      switch (item.type) {
        case AppNotificationType.attendanceAbsent:
        case AppNotificationType.attendanceExcused:
        case AppNotificationType.attendancePresent:
        case AppNotificationType.smartBagReminder:
          parentVm.setTabIndex(0);
        case AppNotificationType.curriculumCompleted:
          if (item.targetEntityId != null && item.targetEntityId!.isNotEmpty) {
            curriculumVm.selectCourse(item.targetEntityId!);
          }
          parentVm.setTabIndex(1);
        case AppNotificationType.announcement:
        case AppNotificationType.homeworkAssigned:
          parentVm.setTabIndex(2);
        default:
          parentVm.setTabIndex(0);
      }

      if (popCurrentScreen && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      return;
    }

    // Öğretmen rolü yönlendirmeleri
    final teacherVm = context.read<TeacherProfileViewModel>();
    final classVm = context.read<ClassViewModel>();

    if (item.classId != null && item.classId!.isNotEmpty) {
      classVm.selectClass(item.classId!);
    }

    if (item.type == AppNotificationType.chatMessage) {
      ChatItemModel? matchedChat;
      for (final c in chatVm.state.chats) {
        if (c.id == item.targetEntityId) {
          matchedChat = c;
          break;
        }
      }
      if (popCurrentScreen && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      if (matchedChat != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChatDetailView(chatItem: matchedChat!),
          ),
        );
      } else {
        teacherVm.setTabIndex(3);
      }
      return;
    }

    if (item.type == AppNotificationType.homeworkCompleted) {
      ClassHomeworkModel? matchedHw;
      for (final hw in classVm.state.homeworks) {
        if (hw.id == item.targetEntityId) {
          matchedHw = hw;
          break;
        }
      }
      if (popCurrentScreen && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      if (matchedHw != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TeacherHomeworkAnalyticsView(homework: matchedHw!),
          ),
        );
      } else {
        teacherVm.setTabIndex(1);
      }
      return;
    }

    switch (item.type) {
      case AppNotificationType.teacherJoinRequest:
      case AppNotificationType.teacherJoinApproved:
        teacherVm.setTabIndex(1);
      case AppNotificationType.lessonReminder:
        teacherVm.setTabIndex(2);
      default:
        teacherVm.setTabIndex(0);
    }

    if (popCurrentScreen && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}

class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  ({String icon, Color accent, Color border}) _visualsForType(
    AppNotificationType type,
  ) {
    switch (type) {
      case AppNotificationType.attendanceAbsent:
        return (
          icon: AppAssets.userCheckIcon,
          accent: AppColors.turkishColor,
          border: AppColors.turkishBorderColor,
        );
      case AppNotificationType.attendanceExcused:
        return (
          icon: AppAssets.userCheckIcon,
          accent: AppColors.socialStudiesColor,
          border: AppColors.socialStudiesBorderColor,
        );
      case AppNotificationType.attendancePresent:
        return (
          icon: AppAssets.userCheckIcon,
          accent: AppColors.approveColor,
          border: AppColors.approveBorderColor,
        );
      case AppNotificationType.announcement:
        return (
          icon: AppAssets.notificationIcon,
          accent: AppColors.purpleColor,
          border: AppColors.purpleBorderColor,
        );
      case AppNotificationType.homeworkAssigned:
      case AppNotificationType.smartBagReminder:
        return (
          icon: AppAssets.schoolBagIcon,
          accent: AppColors.secondaryColor,
          border: AppColors.activeBorderColor,
        );
      case AppNotificationType.homeworkCompleted:
      case AppNotificationType.teacherJoinApproved:
        return (
          icon: AppAssets.okIcon,
          accent: AppColors.approveColor,
          border: AppColors.approveBorderColor,
        );
      case AppNotificationType.curriculumCompleted:
        return (
          icon: AppAssets.starIcon,
          accent: AppColors.socialStudiesColor,
          border: AppColors.socialStudiesBorderColor,
        );
      case AppNotificationType.chatMessage:
        return (
          icon: AppAssets.messageIcon,
          accent: AppColors.purpleColor,
          border: AppColors.purpleBorderColor,
        );
      case AppNotificationType.teacherJoinRequest:
        return (
          icon: AppAssets.classIcon,
          accent: AppColors.secondaryColor,
          border: AppColors.activeBorderColor,
        );
      case AppNotificationType.lessonReminder:
        return (
          icon: AppAssets.reminderBellIcon,
          accent: AppColors.secondaryColor,
          border: AppColors.activeBorderColor,
        );
    }
  }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    if (isToday) return 'Bugün $hh:$mm';
    final dd = dt.day.toString().padLeft(2, '0');
    final mo = dt.month.toString().padLeft(2, '0');
    return '$dd.$mo.${dt.year} · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final notificationVm = context.watch<NotificationViewModel>();
    final nState = notificationVm.state;
    final items = nState.filteredNotifications;
    final isParent = nState.activeRole == NotificationRecipientRole.parent;

    final filters = <({String label, NotificationCategoryFilter value})>[
      (label: 'Tümü', value: NotificationCategoryFilter.all),
      (label: 'Okunmamış', value: NotificationCategoryFilter.unread),
      if (isParent)
        (label: 'Yoklama', value: NotificationCategoryFilter.attendance),
      (label: 'Sınıf & Ödev', value: NotificationCategoryFilter.classroom),
      (label: 'Mesajlar', value: NotificationCategoryFilter.messages),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  if (nState.unreadCount > 0)
                    CustomButton(
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      borderRadius: 14,
                      borderColor: AppColors.activeBorderColor,
                      borderWidth: 2,
                      backgroundColor: AppColors.secondaryColor,
                      vertical: 4,
                      horizontal: 10,
                      onPressButton: () {
                        notificationVm.markAllAsRead();
                      },
                      child: const Text(
                        'Tümünü Okundu Yap',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  clipBehavior: Clip.none,
                  scrollDirection: Axis.horizontal,
                  itemCount: filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final f = filters[index];
                    final isSelected = nState.filter == f.value;
                    return GestureDetector(
                      onTap: () => notificationVm.setFilter(f.value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        alignment: Alignment.center,
                        margin: const EdgeInsets.only(top: 2, bottom: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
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
                            width: isSelected ? 2.5 : 2,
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
                          f.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              if (nState.isLoading && nState.notifications.isEmpty)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.secondaryColor,
                    ),
                  ),
                )
              else if (items.isEmpty) ...[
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
                          'Yoklama, ödev, duyuru veya mesajlarınızla ilgili yeni bir bildirim geldiğinde burada görüntülenecektir.',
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
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final visuals = _visualsForType(item.type);
                      final isUnread = !item.isRead;
                      final cardBorderColor =
                          isUnread ? visuals.border : AppColors.borderColor;

                      return GestureDetector(
                        onTap: () {
                          if (isUnread) {
                            notificationVm.markAsRead(item.id);
                          }
                          NotificationDeepLinker.navigateForNotification(
                            context,
                            item,
                            popCurrentScreen: true,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: cardBorderColor,
                              width: isUnread ? 2.5 : 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: cardBorderColor,
                                offset: Offset(isUnread ? 2.5 : 1.5, isUnread ? 2.5 : 1.5),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: visuals.accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: visuals.border,
                                    width: 1.5,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(9.0),
                                  child: SvgPicture.asset(
                                    visuals.icon,
                                    colorFilter: ColorFilter.mode(
                                      visuals.accent,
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
                                    Row(
                                      children: [
                                        if (isUnread) ...[
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: AppColors.secondaryColor,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Expanded(
                                          child: Text(
                                            item.title,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: isUnread
                                                  ? FontWeight.w800
                                                  : FontWeight.w700,
                                              fontFamily: 'Sora',
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.body,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: isUnread
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        fontFamily: 'Sora',
                                        color: Colors.black87,
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _formatTimestamp(item.createdAt),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: 'Sora',
                                            color: Colors.black54,
                                          ),
                                        ),
                                        if (item.className != null &&
                                            item.className!.isNotEmpty)
                                          Text(
                                            item.className!,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              fontFamily: 'Sora',
                                              color: visuals.accent,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () =>
                                    notificationVm.deleteNotification(item.id),
                                child: Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: SvgPicture.asset(
                                    AppAssets.cancelIcon,
                                    width: 16,
                                    height: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
