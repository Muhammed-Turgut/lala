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

  Future<void> sendMessage({
    required String chatId,
    required ChatMessageModel message,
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
  Future<void> sendMessage({
    required String chatId,
    required ChatMessageModel message,
  }) async {
    try {
      final batch = _firestore.batch();
      final msgDocRef = message.id.isNotEmpty
          ? _messagesRef(chatId).doc(message.id)
          : _messagesRef(chatId).doc();

      final savedMsg = message.copyWith(id: msgDocRef.id);
      batch.set(msgDocRef, savedMsg.toMap(), SetOptions(merge: true));

      final chatDocRef = _chatsRef.doc(chatId);
      final now = DateTime.now();
      final hourStr = now.hour.toString().padLeft(2, '0');
      final minStr = now.minute.toString().padLeft(2, '0');
      final timeStr = '$hourStr:$minStr';

      batch.set(
        chatDocRef,
        {
          'lastMessage': message.text,
          'lastMessageTime': now.toIso8601String(),
          'time': timeStr,
          'unreadCount': FieldValue.increment(1),
        },
        SetOptions(merge: true),
      );

      await batch.commit().timeout(_requestTimeout);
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
      final snapshot = await _chatsRef
          .where('participantUids', arrayContains: parentUid)
          .get()
          .timeout(_requestTimeout);

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final participants =
            List<String>.from(data['participantUids'] as List? ?? []);
        if (participants.contains(teacherUid)) {
          final existing = ChatItemModel.fromMap(data, doc.id);
          // Eksik meta alanları varsa tamamla
          if (existing.teacherName == null || existing.parentName == null) {
            final enriched = existing.copyWith(
              teacherUid: teacherUid,
              teacherName: teacherName,
              teacherBranch: teacherBranch ?? existing.teacherBranch,
              parentUid: parentUid,
              parentName: parentName,
              studentId: studentId ?? existing.studentId,
              studentName: studentName,
              className: className,
            );
            await doc.reference
                .set(enriched.toMap(), SetOptions(merge: true))
                .timeout(_requestTimeout);
            return enriched;
          }
          return existing;
        }
      }

      final docRef = _chatsRef.doc();
      final now = DateTime.now();
      final hourStr = now.hour.toString().padLeft(2, '0');
      final minStr = now.minute.toString().padLeft(2, '0');

      final newChat = ChatItemModel(
        id: docRef.id,
        studentIndex: 0,
        title: '$parentName ($studentName Velisi)',
        subtitle: '$className Velisi',
        lastMessage: 'Sohbet başlatıldı.',
        time: '$hourStr:$minStr',
        category: ChatCategory.teachers,
        unreadCount: 0,
        isOnline: true,
        participantUids: [teacherUid, parentUid],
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
    try {
      await _chatsRef.doc(chatId).update({
        'unreadCount': 0,
      }).timeout(_requestTimeout);
    } catch (e) {
      debugPrint('markChatAsRead error: $e');
    }
  }
}
