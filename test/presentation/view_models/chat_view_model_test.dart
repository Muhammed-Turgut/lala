import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/core/models/attendance_model.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/chat_message_model.dart';
import 'package:lala/core/models/parent_preference_model.dart';
import 'package:lala/core/models/schedule_item_model.dart';
import 'package:lala/data/repositories/chat_repository.dart';
import 'package:lala/data/repositories/notification_repository.dart';
import 'package:lala/data/services/chat_service.dart';
import 'package:lala/data/services/local_notification_service.dart';
import 'package:lala/data/services/notification_service.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/notification_view_model.dart';

class _FakeChatRepository implements ChatRepository {
  final _chatsController = StreamController<List<ChatItemModel>>.broadcast();
  final List<ChatMessageModel> sentMessages = [];
  List<String> lastRecipientUids = const [];
  int _counter = 0;

  void emitChats(List<ChatItemModel> chats) {
    _chatsController.add(chats);
  }

  @override
  Stream<List<ChatItemModel>> streamUserChats(String userUid) =>
      _chatsController.stream;

  @override
  Stream<List<ChatMessageModel>> streamChatMessages({
    required String chatId,
    String? currentUserId,
  }) =>
      const Stream.empty();

  @override
  Future<ChatMessageModel> sendMessage({
    required String chatId,
    required ChatMessageModel message,
    List<String> recipientUids = const [],
  }) async {
    _counter++;
    lastRecipientUids = recipientUids;
    final saved = message.copyWith(id: 'msg_$_counter');
    sentMessages.add(saved);
    return saved;
  }

  @override
  Future<ChatItemModel> createOrGetIndividualChat({
    required String teacherUid,
    required String teacherName,
    String? teacherBranch,
    required String parentUid,
    required String parentName,
    String? studentId,
    required String studentName,
    required String className,
  }) async {
    return ChatItemModel(
      id: 'chat_${parentUid}_$teacherUid',
      studentIndex: 0,
      title: parentName,
      subtitle: className,
      lastMessage: 'Sohbet başlatıldı.',
      time: '12:00',
      category: ChatCategory.teachers,
      participantUids: [teacherUid, parentUid],
      teacherUid: teacherUid,
      teacherName: teacherName,
      parentUid: parentUid,
      parentName: parentName,
    );
  }

  @override
  Future<void> markChatAsRead({
    required String chatId,
    required String userUid,
  }) async {}
}

class _FakeNotificationRepository implements NotificationRepository {
  final _inboxController =
      StreamController<List<AppNotificationModel>>.broadcast();
  final List<AppNotificationModel> sentBatch = [];
  final List<AppNotificationModel> sentSingle = [];
  bool throwOnBatch = false;

  void emitInbox(List<AppNotificationModel> items) {
    _inboxController.add(items);
  }

  @override
  Stream<List<AppNotificationModel>> streamNotifications({
    required String uid,
    required NotificationRecipientRole role,
    int limit = 60,
  }) =>
      _inboxController.stream;

  @override
  Future<void> sendNotification(AppNotificationModel notification) async {
    sentSingle.add(notification);
  }

  @override
  Future<void> sendNotificationsBatch(
    List<AppNotificationModel> notifications,
  ) async {
    if (throwOnBatch) {
      throw Exception('Simulated notification write failure');
    }
    sentBatch.addAll(notifications);
  }

  @override
  Future<void> sendToClassParents({
    required String classId,
    required AppNotificationType type,
    required String title,
    required String body,
    String? className,
    String? targetEntityId,
    String? senderUid,
    String? senderName,
  }) async {}

  @override
  Future<int> sendAttendanceAlertsToParents({
    required String classId,
    String? className,
    required List<AttendanceRecordModel> records,
    String? senderUid,
    String? senderName,
  }) async =>
      0;

  @override
  Future<void> markAsRead({
    required String uid,
    required NotificationRecipientRole role,
    required String notificationId,
  }) async {}

  @override
  Future<void> markAllAsRead({
    required String uid,
    required NotificationRecipientRole role,
  }) async {}

  @override
  Future<void> deleteNotification({
    required String uid,
    required NotificationRecipientRole role,
    required String notificationId,
  }) async {}

  @override
  Future<void> registerFcmToken({
    required String uid,
    required NotificationRecipientRole role,
    required String token,
  }) async {}

  @override
  Future<void> unregisterFcmToken({
    required String uid,
    required NotificationRecipientRole role,
    required String token,
  }) async {}
}

class _FakeLocalGateway implements LocalNotificationGateway {
  final List<AppNotificationModel> shownBanners = [];

  @override
  Stream<AppNotificationModel> get onNotificationTap => const Stream.empty();

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> getFcmToken() async => null;

  @override
  Future<void> showInstantNotification(
    AppNotificationModel notification,
  ) async {
    shownBanners.add(notification);
  }

  @override
  Future<void> syncParentSmartBagReminders({
    required bool enabled,
    required String studentName,
    required List<ScheduleItemModel> scheduleItems,
    String? classId,
  }) async {}

  @override
  Future<void> syncTeacherLessonReminders({
    required bool enabled,
    required List<ScheduleItemModel> scheduleItems,
  }) async {}

  @override
  Future<void> cancelAllScheduled() async {}
}

void main() {
  group('ChatItemModel unreadCountFor', () {
    test('returns 0 for sender and accurate count for recipient', () {
      const item = ChatItemModel(
        id: 'chat_p1_t1',
        studentIndex: 0,
        title: 'Ali Veli',
        subtitle: '4-A Velisi',
        lastMessage: 'Merhaba hocam',
        time: '14:20',
        category: ChatCategory.teachers,
        unreadCount: 2,
        unreadByUser: {'p1': 0, 't1': 2},
        lastSenderUid: 'p1',
      );

      expect(item.unreadCountFor('p1'), 0);
      expect(item.unreadCountFor('t1'), 2);
    });
  });

  group('ChatViewModel & NotificationViewModel message notifications', () {
    late _FakeChatRepository chatRepo;
    late _FakeNotificationRepository notifRepo;
    late _FakeLocalGateway localGateway;
    late NotificationViewModel notificationVm;
    late ChatViewModel chatVm;

    setUp(() {
      chatRepo = _FakeChatRepository();
      notifRepo = _FakeNotificationRepository();
      localGateway = _FakeLocalGateway();
      final notifService = NotificationService(notifRepo);
      notificationVm = NotificationViewModel(
        notificationService: notifService,
        localNotificationService: localGateway,
      );
      chatVm = ChatViewModel(
        ChatService(chatRepo),
        notificationService: notifService,
        onIncomingChatActivity: notificationVm.handleIncomingChatActivity,
      );
    });

    tearDown(() {
      chatVm.dispose();
      notificationVm.dispose();
    });

    test(
        'sendMessage resolves recipient even without participantUids and creates deterministic notification',
        () async {
      const legacyChat = ChatItemModel(
        id: 'chat_parent1_teacher1',
        studentIndex: 0,
        title: 'Selin Kaya',
        subtitle: '4-A Velisi',
        lastMessage: 'Sohbet başlatıldı.',
        time: '10:00',
        category: ChatCategory.teachers,
        participantUids: [],
        teacherUid: 'teacher1',
        parentUid: 'parent1',
      );

      final ok = await chatVm.sendMessage(
        chatId: legacyChat.id,
        senderId: 'teacher1',
        senderName: 'Canan Arslan',
        text: 'Yarın veli toplantımız var.',
        isTeacher: true,
        chatItem: legacyChat,
      );

      expect(ok, isTrue);
      expect(chatRepo.lastRecipientUids, ['parent1']);
      expect(notifRepo.sentBatch.length, 1);
      expect(notifRepo.sentBatch.first.id, 'chat_msg_msg_1');
      expect(notifRepo.sentBatch.first.recipientUid, 'parent1');
      expect(
        notifRepo.sentBatch.first.recipientRole,
        NotificationRecipientRole.parent,
      );
    });

    test('sendMessage still succeeds if notification write fails', () async {
      notifRepo.throwOnBatch = true;
      const chat = ChatItemModel(
        id: 'chat_p1_t1',
        studentIndex: 0,
        title: 'Selin Kaya',
        subtitle: '4-A Velisi',
        lastMessage: '',
        time: '10:00',
        category: ChatCategory.teachers,
        participantUids: ['p1', 't1'],
      );

      final ok = await chatVm.sendMessage(
        chatId: chat.id,
        senderId: 'p1',
        senderName: 'Selin Kaya',
        text: 'Teşekkürler öğretmenim',
        isTeacher: false,
        chatItem: chat,
      );

      expect(ok, isTrue);
      expect(chatRepo.sentMessages.length, 1);
    });

    test(
        'fires fallback banner when chat stream delivers incoming message and deduplicates with inbox stream',
        () async {
      await notificationVm.bindUser(
        uid: 'parent1',
        role: NotificationRecipientRole.parent,
        parentPrefs: const ParentPreferenceModel(quietHoursEnabled: false),
      );
      notifRepo.emitInbox(const []);

      chatVm.listenToUserChats('parent1');
      chatRepo.emitChats([
        ChatItemModel(
          id: 'chat_parent1_teacher1',
          studentIndex: 0,
          title: 'Canan Arslan',
          subtitle: '4-A Sınıf Öğretmeni',
          lastMessage: 'Sohbet başlatıldı.',
          time: '09:00',
          category: ChatCategory.teachers,
          participantUids: const ['parent1', 'teacher1'],
          teacherUid: 'teacher1',
          teacherName: 'Canan Arslan',
          parentUid: 'parent1',
          lastMessageTime: DateTime.utc(2026, 11, 27, 9, 0),
        ),
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(localGateway.shownBanners, isEmpty);

      // Karşı taraftan yeni mesaj düşüyor (inbox bildirimi olmadan sadece chat güncellemesi gelse bile)
      chatRepo.emitChats([
        ChatItemModel(
          id: 'chat_parent1_teacher1',
          studentIndex: 0,
          title: 'Canan Arslan',
          subtitle: '4-A Sınıf Öğretmeni',
          lastMessage: 'Ödev kontrol edildi, tebrikler!',
          time: '14:30',
          category: ChatCategory.teachers,
          participantUids: const ['parent1', 'teacher1'],
          teacherUid: 'teacher1',
          teacherName: 'Canan Arslan',
          parentUid: 'parent1',
          lastMessageId: 'm_99',
          lastSenderUid: 'teacher1',
          lastSenderName: 'Canan Arslan',
          lastMessageTime: DateTime.utc(2026, 11, 27, 14, 30),
        ),
      ]);

      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(localGateway.shownBanners.length, 1);
      expect(localGateway.shownBanners.first.id, 'chat_msg_m_99');
      expect(notificationVm.state.unreadCount, 1);

      // Sonradan inbox stream aynı bildirimi getirse bile ikinci kez banner fırlatmamalı
      notifRepo.emitInbox([localGateway.shownBanners.first]);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(localGateway.shownBanners.length, 1);
    });
  });
}
