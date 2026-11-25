import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/chat_message_model.dart';

abstract interface class ChatRepository {
  Stream<List<ChatItemModel>> streamChats({required String userUid});
  Stream<List<ChatMessageModel>> streamMessages({
    required String chatId,
    required String currentUserId,
  });
  Future<void> sendMessage({
    required String chatId,
    required ChatMessageModel message,
  });
  Future<String> createOrGetDirectChat({
    required String teacherUid,
    required String parentUid,
    required String title,
    required String subtitle,
    String? studentId,
  });
  Future<void> markAsRead({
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
  Stream<List<ChatItemModel>> streamChats({required String userUid}) {
    return _chatsRef
        .where('participantUids', arrayContains: userUid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatItemModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Stream<List<ChatMessageModel>> streamMessages({
    required String chatId,
    required String currentUserId,
  }) {
    return _messagesRef(chatId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessageModel.fromMap(
                  doc.data(),
                  docId: doc.id,
                  currentUserId: currentUserId,
                ))
            .toList());
  }

  @override
  Future<void> sendMessage({
    required String chatId,
    required ChatMessageModel message,
  }) async {
    try {
      final batch = _firestore.batch();
      final msgRef = message.id.isNotEmpty
          ? _messagesRef(chatId).doc(message.id)
          : _messagesRef(chatId).doc();

      final now = DateTime.now();
      final messageData = message.copyWith(
        id: msgRef.id,
        chatId: chatId,
        createdAt: now,
      ).toMap();

      batch.set(msgRef, messageData);

      // Update chat last message & time
      batch.update(_chatsRef.doc(chatId), {
        'lastMessage': message.text,
        'time': message.time,
        'lastMessageTime': now.toIso8601String(),
      });

      await batch.commit().timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<String> createOrGetDirectChat({
    required String teacherUid,
    required String parentUid,
    required String title,
    required String subtitle,
    String? studentId,
  }) async {
    try {
      final participants = [teacherUid, parentUid]..sort();
      final query = await _chatsRef
          .where('participantUids', isEqualTo: participants)
          .limit(1)
          .get()
          .timeout(_requestTimeout);

      if (query.docs.isNotEmpty) {
        return query.docs.first.id;
      }

      final newChatRef = _chatsRef.doc();
      final chat = ChatItemModel(
        id: newChatRef.id,
        studentIndex: 0,
        title: title,
        subtitle: subtitle,
        lastMessage: '',
        time: '',
        category: ChatCategory.teachers,
        participantUids: participants,
        studentId: studentId,
        lastMessageTime: DateTime.now(),
      );

      await newChatRef.set(chat.toMap()).timeout(_requestTimeout);
      return newChatRef.id;
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> markAsRead({
    required String chatId,
    required String userUid,
  }) async {
    try {
      await _chatsRef.doc(chatId).update({
        'unreadCount': 0,
      }).timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }
}
