import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/chat_message_model.dart';

abstract interface class ChatRepository {
  Stream<List<ChatItemModel>> streamUserChats(String userUid);

  Stream<List<ChatMessageModel>> streamChatMessages({
    required String chatId,
    String? currentUserId,
  });

  Future<ChatMessageModel> sendMessage({
    required String chatId,
    required ChatMessageModel message,
    List<String> recipientUids = const [],
  });

  Future<ChatItemModel> createOrGetIndividualChat({
    required String teacherUid,
    required String teacherName,
    String? teacherBranch,
    required String parentUid,
    required String parentName,
    String? studentId,
    required String studentName,
    required String className,
  });

  Future<void> markChatAsRead({
    required String chatId,
    required String userUid,
  });
}

class FirebaseChatRepository implements ChatRepository {
  static const _requestTimeout = Duration(seconds: 15);

  FirebaseChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _chatsRef =>
      _firestore.collection('chats');

  CollectionReference<Map<String, dynamic>> _messagesRef(String chatId) =>
      _chatsRef.doc(chatId).collection('messages');

  @override
  Stream<List<ChatItemModel>> streamUserChats(String userUid) {
    return _chatsRef
        .where('participantUids', arrayContains: userUid)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => ChatItemModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) {
        final tA = a.lastMessageTime ?? DateTime(2020);
        final tB = b.lastMessageTime ?? DateTime(2020);
        return tB.compareTo(tA);
      });
      return list;
    });
  }

  @override
  Stream<List<ChatMessageModel>> streamChatMessages({
    required String chatId,
    String? currentUserId,
  }) {
    return _messagesRef(chatId).snapshots().map((snapshot) {
      final list = snapshot.docs
          .map(
            (doc) => ChatMessageModel.fromMap(
              doc.data(),
              docId: doc.id,
              currentUserId: currentUserId,
            ),
          )
          .toList();
      list.sort((a, b) {
        final tA = a.createdAt ?? DateTime.now();
        final tB = b.createdAt ?? DateTime.now();
        return tA.compareTo(tB);
      });
      return list;
    });
  }

  @override
  Future<ChatMessageModel> sendMessage({
    required String chatId,
    required ChatMessageModel message,
    List<String> recipientUids = const [],
  }) async {
    try {
      final batch = _firestore.batch();
      final msgDocRef = message.id.isNotEmpty
          ? _messagesRef(chatId).doc(message.id)
          : _messagesRef(chatId).doc();

      final savedMsg = message.copyWith(id: msgDocRef.id);
      batch.set(msgDocRef, savedMsg.toMap(), SetOptions(merge: true));

      final chatDocRef = _chatsRef.doc(chatId);
      final now = savedMsg.createdAt ?? DateTime.now();
      final hourStr = now.hour.toString().padLeft(2, '0');
      final minStr = now.minute.toString().padLeft(2, '0');
      final timeStr = '$hourStr:$minStr';

      final unreadUpdates = <String, dynamic>{};
      final senderUid = savedMsg.senderUid?.trim() ?? '';
      if (senderUid.isNotEmpty) {
        unreadUpdates[senderUid] = 0;
      }
      for (final rawUid in recipientUids) {
        final rUid = rawUid.trim();
        if (rUid.isNotEmpty && rUid != senderUid) {
          unreadUpdates[rUid] = FieldValue.increment(1);
        }
      }

      batch.set(
        chatDocRef,
        {
          'lastMessage': savedMsg.text,
          'lastMessageTime': now.toIso8601String(),
          'lastMessageId': savedMsg.id,
          if (senderUid.isNotEmpty) 'lastSenderUid': senderUid,
          if (savedMsg.senderName.trim().isNotEmpty)
            'lastSenderName': savedMsg.senderName.trim(),
          'time': timeStr,
          'unreadCount': FieldValue.increment(1),
          if (unreadUpdates.isNotEmpty) 'unreadByUser': unreadUpdates,
        },
        SetOptions(merge: true),
      );

      await batch.commit().timeout(_requestTimeout);
      return savedMsg;
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    } catch (e) {
      debugPrint('sendMessage error: $e');
      throw const AppException(AppError.unknown);
    }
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
    try {
      final sortedUids = [teacherUid, parentUid]..sort();
      final chatId = 'chat_${sortedUids.join("_")}';
      final docRef = _chatsRef.doc(chatId);

      final docSnap = await docRef.get().timeout(_requestTimeout);
      final now = DateTime.now();
      final hourStr = now.hour.toString().padLeft(2, '0');
      final minStr = now.minute.toString().padLeft(2, '0');

      if (docSnap.exists && docSnap.data() != null) {
        final data = docSnap.data()!;
        final existing = ChatItemModel.fromMap(data, docSnap.id);
        final mergedParticipants = <String>{
          ...existing.participantUids,
          teacherUid,
          parentUid,
        }.where((u) => u.trim().isNotEmpty).toList();

        final enriched = existing.copyWith(
          participantUids: mergedParticipants,
          teacherUid: teacherUid,
          teacherName: teacherName,
          teacherBranch: teacherBranch ?? existing.teacherBranch,
          parentUid: parentUid,
          parentName: parentName,
          studentId: studentId ?? existing.studentId,
          studentName: studentName,
          className: className,
        );
        await docRef
            .set(enriched.toMap(), SetOptions(merge: true))
            .timeout(_requestTimeout);
        return enriched;
      }

      final newChat = ChatItemModel(
        id: chatId,
        studentIndex: 0,
        title: '$parentName ($studentName Velisi)',
        subtitle: '$className Velisi',
        lastMessage: 'Sohbet başlatıldı.',
        time: '$hourStr:$minStr',
        category: ChatCategory.teachers,
        unreadCount: 0,
        unreadByUser: {
          if (teacherUid.isNotEmpty) teacherUid: 0,
          if (parentUid.isNotEmpty) parentUid: 0,
        },
        isOnline: true,
        participantUids: [teacherUid, parentUid]
            .where((u) => u.trim().isNotEmpty)
            .toList(),
        studentId: studentId,
        studentName: studentName,
        className: className,
        teacherUid: teacherUid,
        teacherName: teacherName,
        teacherBranch: teacherBranch,
        parentUid: parentUid,
        parentName: parentName,
        lastMessageTime: now,
      );

      await docRef.set(newChat.toMap()).timeout(_requestTimeout);
      return newChat;
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> markChatAsRead({
    required String chatId,
    required String userUid,
  }) async {
    if (chatId.isEmpty || userUid.isEmpty) return;
    try {
      await _chatsRef.doc(chatId).set(
        {
          'unreadCount': 0,
          'unreadByUser': {userUid: 0},
        },
        SetOptions(merge: true),
      ).timeout(_requestTimeout);
    } catch (e) {
      debugPrint('markChatAsRead error: $e');
    }
  }
}
