import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/ai_chat_message_model.dart';
import 'package:lala/core/models/teacher_memory_graph_model.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/data/repositories/teacher_memory_graph_repository.dart';
import 'package:lala/data/services/deep_seek_ai_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

class TeacherAiChatState extends BaseState {
  const TeacherAiChatState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.messages = const [],
    this.isTyping = false,
    this.memoryGraph,
  });

  final List<AiChatMessage> messages;
  final bool isTyping;
  final TeacherMemoryGraphModel? memoryGraph;

  AiChatMessage? get latestConversationMessage {
    if (messages.isEmpty) return null;
    for (var i = messages.length - 1; i >= 0; i--) {
      if (messages[i].id != 'welcome_1') {
        return messages[i];
      }
    }
    return messages.last;
  }

  @override
  TeacherAiChatState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
    List<AiChatMessage>? messages,
    bool? isTyping,
    TeacherMemoryGraphModel? memoryGraph,
  }) {
    return TeacherAiChatState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
          clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      error: clearError ? null : error ?? this.error,
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      memoryGraph: memoryGraph ?? this.memoryGraph,
    );
  }
}

class TeacherAiChatViewModel extends BaseViewModel<TeacherAiChatState> {
  TeacherAiChatViewModel({
    required DeepSeekAiService deepSeekService,
    required TeacherMemoryGraphRepository graphRepository,
  })  : _deepSeekService = deepSeekService,
        _graphRepository = graphRepository,
        super(const TeacherAiChatState());

  final DeepSeekAiService _deepSeekService;
  final TeacherMemoryGraphRepository _graphRepository;

  StreamSubscription<TeacherMemoryGraphModel>? _graphSub;
  StreamSubscription<List<AiChatMessage>>? _messagesSub;
  String? _activeTeacherUid;
  bool _isMessagesStreamActive = false;
  bool _isInitializing = false;

  static int _compareMessages(AiChatMessage a, AiChatMessage b) {
    if (a.id == 'welcome_1' && b.id != 'welcome_1') return -1;
    if (b.id == 'welcome_1' && a.id != 'welcome_1') return 1;
    final cmp = a.timestamp.compareTo(b.timestamp);
    if (cmp != 0) return cmp;
    return a.id.compareTo(b.id);
  }

  AiChatMessage _buildWelcomeMessage(String firstName) {
    final cleanName = firstName.trim().isNotEmpty ? firstName.trim() : 'Değerli';
    return AiChatMessage(
      id: 'welcome_1',
      text:
          'Merhaba $cleanName Öğretmenim! 🤖\n\nBen DeepSeek yapay zekâ altyapısıyla çalışan Lala AI Asistanınız. Sınıflarınızın ödev analizleri, öğrenci kazanım eksikleri ve sorularınız öğretmen hafıza sistemimle anlık işlenmektedir.',
      isUser: false,
      timestamp: DateTime.now(),
    );
  }

  List<AiChatMessage> _mergeMessages(
    List<AiChatMessage> existing,
    List<AiChatMessage> incoming,
  ) {
    final mergedMap = <String, AiChatMessage>{};
    for (final m in existing) {
      mergedMap[m.id] = m;
    }
    for (final m in incoming) {
      mergedMap[m.id] = m;
    }
    return mergedMap.values.toList()..sort(_compareMessages);
  }

  Future<void> initialize(TeacherModel teacher) async {
    final uid = teacher.uid.trim();
    if (uid.isEmpty || uid == 'guest_teacher') {
      if (state.messages.isEmpty) {
        state = state.copyWith(
          messages: [_buildWelcomeMessage(teacher.firstName)],
          isLoading: false,
        );
      }
      return;
    }

    if (_activeTeacherUid == uid &&
        (_isInitializing || (_isMessagesStreamActive && _messagesSub != null))) {
      return;
    }

    if (_activeTeacherUid != uid) {
      _graphSub?.cancel();
      _messagesSub?.cancel();
      _isMessagesStreamActive = false;
      _activeTeacherUid = uid;
      state = const TeacherAiChatState(isLoading: true);
    } else if (state.messages.isEmpty) {
      state = state.copyWith(isLoading: true);
    }

    _isInitializing = true;

    _graphSub?.cancel();
    _graphSub = _graphRepository.streamMemoryGraph(uid).listen(
      (graph) {
        if (_activeTeacherUid != uid) return;
        state = state.copyWith(memoryGraph: graph);
      },
      onError: (e) {
        debugPrint('TeacherAiChatViewModel.streamMemoryGraph error: $e');
      },
    );

    try {
      final initialRemote = await _graphRepository.getAiMessages(uid);
      if (_activeTeacherUid != uid) return;

      if (initialRemote.isNotEmpty) {
        state = state.copyWith(
          messages: _mergeMessages(state.messages, initialRemote),
          isLoading: false,
          clearError: true,
          clearErrorMessage: true,
        );
      } else if (state.messages.isEmpty) {
        final welcome = _buildWelcomeMessage(teacher.firstName);
        state = state.copyWith(
          messages: [welcome],
          isLoading: false,
          clearError: true,
          clearErrorMessage: true,
        );
        unawaited(
          _graphRepository.saveAiMessage(uid, welcome).catchError((e) {
            debugPrint('Failed to save initial welcome AI message: $e');
          }),
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      debugPrint('TeacherAiChatViewModel.initialize fetch error: $e');
      if (_activeTeacherUid == uid) {
        state = state.copyWith(
          messages: state.messages.isEmpty
              ? [_buildWelcomeMessage(teacher.firstName)]
              : state.messages,
          isLoading: false,
        );
      }
    } finally {
      if (_activeTeacherUid == uid) {
        _isInitializing = false;
      }
    }

    if (_activeTeacherUid != uid) return;

    _messagesSub?.cancel();
    _isMessagesStreamActive = true;
    _messagesSub = _graphRepository.streamAiMessages(uid).listen(
      (remoteMsgs) {
        if (_activeTeacherUid != uid) return;
        if (remoteMsgs.isNotEmpty) {
          state = state.copyWith(
            messages: _mergeMessages(state.messages, remoteMsgs),
            isLoading: false,
          );
        } else if (state.messages.isEmpty) {
          final welcome = _buildWelcomeMessage(teacher.firstName);
          state = state.copyWith(
            messages: [welcome],
            isLoading: false,
          );
        }
      },
      onError: (e) {
        debugPrint('TeacherAiChatViewModel.streamAiMessages error: $e');
        _isMessagesStreamActive = false;
        if (_activeTeacherUid == uid) {
          state = state.copyWith(
            messages: state.messages.isEmpty
                ? [_buildWelcomeMessage(teacher.firstName)]
                : state.messages,
            isLoading: false,
          );
        }
      },
      onDone: () {
        _isMessagesStreamActive = false;
      },
    );
  }

  Future<void> sendMessage({
    required TeacherModel teacher,
    required String userText,
  }) async {
    final text = userText.trim();
    if (text.isEmpty) return;

    final userNow = DateTime.now();
    final userMsg = AiChatMessage(
      id: 'usr_${userNow.microsecondsSinceEpoch}',
      text: text,
      isUser: true,
      timestamp: userNow,
    );

    // 1. Optimistically update local UI state immediately
    final updatedList = _mergeMessages(state.messages, [userMsg]);
    state = state.copyWith(
      messages: updatedList,
      isTyping: true,
    );

    // 2. Save user message to Firestore
    if (teacher.uid.isNotEmpty && teacher.uid != 'guest_teacher') {
      unawaited(
        _graphRepository.saveAiMessage(teacher.uid, userMsg).catchError((e) {
          debugPrint('Failed to save user AI message to Firestore: $e');
        }),
      );
    }

    // 3. Build recent history (last 10 messages) for DeepSeek API
    final priorMessages = state.messages
        .where((m) => m.id != userMsg.id && m.id != 'welcome_1')
        .toList();
    final recentSlice = priorMessages.length > 10
        ? priorMessages.sublist(priorMessages.length - 10)
        : priorMessages;
    final history = recentSlice
        .map(
          (m) => {
            'role': m.isUser ? 'user' : 'assistant',
            'content': m.text,
          },
        )
        .toList();

    // 4. Call DeepSeek API
    final aiReply = await _deepSeekService.askDeepSeek(
      teacher: teacher,
      userQuery: text,
      previousHistory: history,
    );

    final rawAiNow = DateTime.now();
    final aiTime = rawAiNow.isAfter(userMsg.timestamp)
        ? rawAiNow
        : userMsg.timestamp.add(const Duration(milliseconds: 1));

    final aiMsg = AiChatMessage(
      id: 'ai_${aiTime.microsecondsSinceEpoch}',
      text: aiReply,
      isUser: false,
      timestamp: aiTime,
    );

    // 5. Optimistically update local UI state with AI response immediately
    final finalList = _mergeMessages(state.messages, [aiMsg]);
    state = state.copyWith(
      messages: finalList,
      isTyping: false,
    );

    // 6. Save AI response to Firestore
    if (teacher.uid.isNotEmpty && teacher.uid != 'guest_teacher') {
      unawaited(
        _graphRepository.saveAiMessage(teacher.uid, aiMsg).catchError((e) {
          debugPrint('Failed to save AI response message to Firestore: $e');
        }),
      );
    }
  }

  void reset() {
    _graphSub?.cancel();
    _graphSub = null;
    _messagesSub?.cancel();
    _messagesSub = null;
    _activeTeacherUid = null;
    _isMessagesStreamActive = false;
    _isInitializing = false;
    state = const TeacherAiChatState();
  }

  @override
  void dispose() {
    _graphSub?.cancel();
    _messagesSub?.cancel();
    super.dispose();
  }
}
