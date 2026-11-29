import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lala/core/models/ai_chat_message_model.dart';
import 'package:lala/core/models/teacher_memory_graph_model.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/data/repositories/teacher_memory_graph_repository.dart';
import 'package:lala/data/services/deep_seek_ai_service.dart';
import 'package:lala/presentation/view_models/teacher_ai_chat_view_model.dart';

class _FakeMemoryGraphRepository implements TeacherMemoryGraphRepository {
  final Map<String, List<AiChatMessage>> storedMessages = {};
  final Map<String, StreamController<List<AiChatMessage>>> _msgControllers = {};
  final Map<String, StreamController<TeacherMemoryGraphModel>>
      _graphControllers = {};

  StreamController<List<AiChatMessage>> controllerFor(String teacherId) {
    return _msgControllers.putIfAbsent(
      teacherId,
      () => StreamController<List<AiChatMessage>>.broadcast(),
    );
  }

  @override
  Future<TeacherMemoryGraphModel> getMemoryGraph(String teacherId) async {
    return TeacherMemoryGraphModel(teacherId: teacherId);
  }

  @override
  Stream<TeacherMemoryGraphModel> streamMemoryGraph(String teacherId) {
    return _graphControllers
        .putIfAbsent(
          teacherId,
          () => StreamController<TeacherMemoryGraphModel>.broadcast(),
        )
        .stream;
  }

  @override
  Future<void> saveMemoryGraph(TeacherMemoryGraphModel graph) async {}

  @override
  Future<List<AiChatMessage>> getAiMessages(String teacherId) async {
    final list = List<AiChatMessage>.from(storedMessages[teacherId] ?? const []);
    list.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return list;
  }

  @override
  Stream<List<AiChatMessage>> streamAiMessages(String teacherId) {
    return controllerFor(teacherId).stream;
  }

  @override
  Future<void> saveAiMessage(String teacherId, AiChatMessage message) async {
    final list = storedMessages.putIfAbsent(teacherId, () => []);
    list.removeWhere((m) => m.id == message.id);
    list.add(message);
    controllerFor(teacherId).add(List<AiChatMessage>.from(list));
  }
}

class _FakeDeepSeekService extends DeepSeekAiService {
  _FakeDeepSeekService(TeacherMemoryGraphRepository repo)
      : super(graphRepository: repo);

  List<Map<String, String>> lastHistory = const [];

  @override
  Future<String> askDeepSeek({
    required TeacherModel teacher,
    required String userQuery,
    List<Map<String, String>> previousHistory = const [],
  }) async {
    lastHistory = previousHistory;
    return 'AI yanıtı: $userQuery';
  }
}

void main() {
  final teacherA = TeacherModel(
    uid: 'teacher_1',
    firstName: 'Canan',
    lastName: 'Arslan',
    email: 'canan@okul.k12.tr',
    createdAt: DateTime(2026, 1, 1),
  );

  final teacherB = TeacherModel(
    uid: 'teacher_2',
    firstName: 'Mehmet',
    lastName: 'Kaya',
    email: 'mehmet@okul.k12.tr',
    createdAt: DateTime(2026, 1, 1),
  );

  test('loads past AI messages in chronological order on initialize', () async {
    final repo = _FakeMemoryGraphRepository();
    repo.storedMessages['teacher_1'] = [
      AiChatMessage(
        id: 'ai_100',
        text: 'Kesir ödevi analizi hazır.',
        isUser: false,
        timestamp: DateTime(2026, 11, 28, 14, 5),
      ),
      AiChatMessage(
        id: 'welcome_1',
        text: 'Hoş geldiniz!',
        isUser: false,
        timestamp: DateTime(2026, 11, 28, 14, 0),
      ),
      AiChatMessage(
        id: 'usr_99',
        text: '4-A sınıfı ödev durumu nedir?',
        isUser: true,
        timestamp: DateTime(2026, 11, 28, 14, 4),
      ),
    ];

    final service = _FakeDeepSeekService(repo);
    final vm = TeacherAiChatViewModel(
      deepSeekService: service,
      graphRepository: repo,
    );

    await vm.initialize(teacherA);

    expect(vm.state.isLoading, isFalse);
    expect(vm.state.messages.map((m) => m.id).toList(), [
      'welcome_1',
      'usr_99',
      'ai_100',
    ]);
    expect(vm.state.latestConversationMessage?.id, 'ai_100');
  });

  test('persists user and AI messages and survives ViewModel recreation', () async {
    final repo = _FakeMemoryGraphRepository();
    final service = _FakeDeepSeekService(repo);
    final vm1 = TeacherAiChatViewModel(
      deepSeekService: service,
      graphRepository: repo,
    );

    await vm1.initialize(teacherA);
    expect(vm1.state.messages.length, 1);
    expect(vm1.state.messages.first.id, 'welcome_1');

    await vm1.sendMessage(
      teacher: teacherA,
      userText: 'Zeynep için kazanım önerisi ver',
    );

    expect(vm1.state.messages.length, 3);
    expect(vm1.state.messages[1].isUser, isTrue);
    expect(vm1.state.messages[2].isUser, isFalse);

    // Simulate app restart with a brand new ViewModel instance
    final vm2 = TeacherAiChatViewModel(
      deepSeekService: service,
      graphRepository: repo,
    );
    await vm2.initialize(teacherA);

    expect(vm2.state.messages.length, 3);
    expect(vm2.state.messages[1].text, 'Zeynep için kazanım önerisi ver');
    expect(
      vm2.state.messages[2].text,
      'AI yanıtı: Zeynep için kazanım önerisi ver',
    );
  });

  test('clears previous teacher messages on reset and account switch', () async {
    final repo = _FakeMemoryGraphRepository();
    final service = _FakeDeepSeekService(repo);
    final vm = TeacherAiChatViewModel(
      deepSeekService: service,
      graphRepository: repo,
    );

    await vm.initialize(teacherA);
    await vm.sendMessage(teacher: teacherA, userText: 'Merhaba A');
    expect(vm.state.messages.length, 3);

    vm.reset();
    expect(vm.state.messages, isEmpty);

    await vm.initialize(teacherB);
    expect(vm.state.messages.length, 1);
    expect(vm.state.messages.first.text, contains('Mehmet Öğretmenim'));
  });
}
