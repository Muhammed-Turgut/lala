import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/ai_chat_message_model.dart';
import 'package:lala/core/models/teacher_memory_graph_model.dart';

abstract interface class TeacherMemoryGraphRepository {
  Future<TeacherMemoryGraphModel> getMemoryGraph(String teacherId);
  Stream<TeacherMemoryGraphModel> streamMemoryGraph(String teacherId);
  Future<void> saveMemoryGraph(TeacherMemoryGraphModel graph);

  Future<List<AiChatMessage>> getAiMessages(String teacherId);
  Stream<List<AiChatMessage>> streamAiMessages(String teacherId);
  Future<void> saveAiMessage(String teacherId, AiChatMessage message);
}

class FirebaseTeacherMemoryGraphRepository
    implements TeacherMemoryGraphRepository {
  static const _requestTimeout = Duration(seconds: 15);

  FirebaseTeacherMemoryGraphRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Uses `/chats/ai_assistant_{teacherId}` (without `participantUids`, so
  /// regular `streamUserChats` never mixes it into parent/group chats) which is
  /// already authorized by deployed `firestore.rules` (`match /chats/{chatId}`).
  DocumentReference<Map<String, dynamic>> _aiChatDoc(String teacherId) {
    return _firestore.collection('chats').doc('ai_assistant_$teacherId');
  }

  DocumentReference<Map<String, dynamic>> _graphDoc(String teacherId) {
    return _aiChatDoc(teacherId).collection('memory_graph').doc('main');
  }

  CollectionReference<Map<String, dynamic>> _messagesRef(String teacherId) {
    return _aiChatDoc(teacherId).collection('messages');
  }

  /// Legacy path in case any messages were written after rules deploy.
  CollectionReference<Map<String, dynamic>> _legacyMessagesRef(
    String teacherId,
  ) {
    return _firestore
        .collection('teachers')
        .doc(teacherId)
        .collection('ai_messages');
  }

  static int _compareMessages(AiChatMessage a, AiChatMessage b) {
    if (a.id == 'welcome_1' && b.id != 'welcome_1') return -1;
    if (b.id == 'welcome_1' && a.id != 'welcome_1') return 1;
    final cmp = a.timestamp.compareTo(b.timestamp);
    if (cmp != 0) return cmp;
    return a.id.compareTo(b.id);
  }

  @override
  Future<TeacherMemoryGraphModel> getMemoryGraph(String teacherId) async {
    try {
      final doc = await _graphDoc(teacherId).get().timeout(_requestTimeout);
      if (!doc.exists || doc.data() == null) {
        return TeacherMemoryGraphModel(teacherId: teacherId);
      }
      return TeacherMemoryGraphModel.fromMap(doc.data()!, teacherId);
    } on FirebaseException catch (e) {
      debugPrint('getMemoryGraph error for $teacherId: $e');
      return TeacherMemoryGraphModel(teacherId: teacherId);
    } on TimeoutException {
      return TeacherMemoryGraphModel(teacherId: teacherId);
    }
  }

  @override
  Stream<TeacherMemoryGraphModel> streamMemoryGraph(String teacherId) {
    return _graphDoc(teacherId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) {
        return TeacherMemoryGraphModel(teacherId: teacherId);
      }
      return TeacherMemoryGraphModel.fromMap(doc.data()!, teacherId);
    });
  }

  @override
  Future<void> saveMemoryGraph(TeacherMemoryGraphModel graph) async {
    try {
      await _graphDoc(graph.teacherId)
          .set(graph.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
    } on FirebaseException catch (e) {
      debugPrint('saveMemoryGraph error for ${graph.teacherId}: $e');
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<List<AiChatMessage>> getAiMessages(String teacherId) async {
    final merged = <String, AiChatMessage>{};

    try {
      final primarySnap =
          await _messagesRef(teacherId).get().timeout(_requestTimeout);
      for (final doc in primarySnap.docs) {
        final msg = AiChatMessage.fromMap(doc.data(), doc.id);
        if (msg.text.trim().isNotEmpty) {
          merged[msg.id] = msg;
        }
      }
    } catch (e) {
      debugPrint('getAiMessages primary error for $teacherId: $e');
    }

    // Opportunistically migrate any legacy messages if readable.
    try {
      final legacySnap =
          await _legacyMessagesRef(teacherId).get().timeout(const Duration(seconds: 5));
      for (final doc in legacySnap.docs) {
        final msg = AiChatMessage.fromMap(doc.data(), doc.id);
        if (msg.text.trim().isNotEmpty && !merged.containsKey(msg.id)) {
          merged[msg.id] = msg;
          unawaited(saveAiMessage(teacherId, msg));
        }
      }
    } catch (_) {
      // Ignore if legacy path rules are not deployed on remote server.
    }

    final list = merged.values.toList()..sort(_compareMessages);
    return list;
  }

  @override
  Stream<List<AiChatMessage>> streamAiMessages(String teacherId) {
    return _messagesRef(teacherId).snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => AiChatMessage.fromMap(doc.data(), doc.id))
          .where((msg) => msg.text.trim().isNotEmpty)
          .toList()
        ..sort(_compareMessages);
      return list;
    });
  }

  @override
  Future<void> saveAiMessage(String teacherId, AiChatMessage message) async {
    try {
      final batch = _firestore.batch();
      final msgDoc = _messagesRef(teacherId).doc(message.id);
      batch.set(msgDoc, message.toMap(), SetOptions(merge: true));
      batch.set(
        _aiChatDoc(teacherId),
        {
          'id': 'ai_assistant_$teacherId',
          'type': 'ai_assistant',
          'teacherUid': teacherId,
          'lastMessage': message.text,
          'lastMessageTime': message.timestamp.toIso8601String(),
          'lastMessageIsUser': message.isUser,
          'updatedAt': message.timestamp.toIso8601String(),
        },
        SetOptions(merge: true),
      );
      await batch.commit().timeout(_requestTimeout);
    } on FirebaseException catch (e) {
      debugPrint('saveAiMessage FirebaseException for $teacherId: $e');
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('saveAiMessage TimeoutException for $teacherId: $e');
      rethrow;
    }
  }
}
