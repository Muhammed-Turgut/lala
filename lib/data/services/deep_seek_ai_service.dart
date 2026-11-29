import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:lala/core/models/teacher_memory_graph_model.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/data/repositories/teacher_memory_graph_repository.dart';

class DeepSeekAiService {
  DeepSeekAiService({
    required TeacherMemoryGraphRepository graphRepository,
    http.Client? httpClient,
  })  : _graphRepository = graphRepository,
        _httpClient = httpClient ?? http.Client();

  final TeacherMemoryGraphRepository _graphRepository;
  final http.Client _httpClient;

  static const String _apiKey = 'sk-8641967b94f34c2893dbf6634da278d4';
  static const String _apiUrl = 'https://api.deepseek.com/chat/completions';
  static const String _model = 'deepseek-chat';

  Future<String> askDeepSeek({
    required TeacherModel teacher,
    required String userQuery,
    List<Map<String, String>> previousHistory = const [],
  }) async {
    try {
      // 1. Fetch Teacher Memory Graph
      final memoryGraph =
          await _graphRepository.getMemoryGraph(teacher.uid);

      // 2. Build System Prompt with injected Teacher Memory System
      final systemContent = _buildSystemPrompt(
        teacher: teacher,
        memoryGraph: memoryGraph,
      );

      final messagesList = <Map<String, String>>[
        {'role': 'system', 'content': systemContent},
        ...previousHistory,
        {'role': 'user', 'content': userQuery},
      ];

      // 3. Request DeepSeek REST API
      final response = await _httpClient.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': messagesList,
          'temperature': 0.7,
          'max_tokens': 1024,
        }),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        final choices = decoded['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          final replyMessage = choices.first['message'];
          final replyText = replyMessage['content']?.toString().trim() ?? '';

          // 4. Background Memory Distillation (Süzme & Hafıza Grafiğini Güncelleme)
          _distillAndSaveMemoryGraph(
            teacher: teacher,
            graph: memoryGraph,
            userQuery: userQuery,
            aiReply: replyText,
          );

          return replyText;
        }
      }

      debugPrint(
        'DeepSeek API error: Status ${response.statusCode}, Body: ${response.body}',
      );
      return 'DeepSeek API şu an yanıt veremiyor (${response.statusCode}). Lütfen bağlantınızı kontrol edip tekrar deneyin.';
    } catch (e) {
      debugPrint('DeepSeekAiService.askDeepSeek error: $e');
      return 'Yapay Zekâ servisi ile bağlantı kurulurken bir hata oluştu. Lütfen tekrar deneyin.';
    }
  }

  String _buildSystemPrompt({
    required TeacherModel teacher,
    required TeacherMemoryGraphModel memoryGraph,
  }) {
    final name = '${teacher.firstName} ${teacher.lastName}'.trim();
    final branch = teacher.subject ?? teacher.title ?? 'Sınıf Öğretmeni';
    final school = teacher.schoolName ?? 'Okul';

    final sb = StringBuffer();
    sb.writeln('Sen Lala uygulamasının Öğretmen Yapay Zekâ Asistanısın. 🤖');
    sb.writeln('Konuştuğun Öğretmen: $name ($branch - $school)');
    sb.writeln('Görevin: İlkokul/Ortaokul öğretmenimize ödev fikirleri, sınıf kazanım değerlendirmeleri, öğrenci özelinde pedagojik tavsiyeler sunmaktır.');
    sb.writeln('Yanıtların Türkçe, yapıcı, pedagojik ilkelere uygun ve doğrudan eyleme dönüştürülebilir neobrutalist dilde olmalıdır.');

    final graphContext = memoryGraph.toFormattedPromptContext();
    if (graphContext.trim().isNotEmpty) {
      sb.writeln('\n--- ÖĞRETMEN HAFIZA SİSTEMİ (TEACHER MEMORY GRAPH) ---');
      sb.writeln(graphContext);
      sb.writeln('Yukarıdaki hafıza grafiğini dikkate alarak öğretmenimizin sınıf ve öğrenciler hakkındaki geçmiş tespitleriyle uyumlu yanıt ver.');
    }

    return sb.toString();
  }

  void _distillAndSaveMemoryGraph({
    required TeacherModel teacher,
    required TeacherMemoryGraphModel graph,
    required String userQuery,
    required String aiReply,
  }) async {
    try {
      final updatedStudentInsights =
          Map<String, List<String>>.from(graph.studentInsights);
      final updatedCourseInsights =
          Map<String, List<String>>.from(graph.courseInsights);

      final qLower = userQuery.toLowerCase();
      bool modified = false;

      // Süzme mantığı: Eğer soruda özel bir öğrenci veya ders kazanımı tespit edilirse hafıza düğümlerine ekle
      if (qLower.contains('zeynep')) {
        final list = updatedStudentInsights['Zeynep Yılmaz'] ?? [];
        if (!list.contains('Kesirlerde payda eşitleme kazanım desteği gerekiyor')) {
          list.add('Kesirlerde payda eşitleme kazanım desteği gerekiyor');
          updatedStudentInsights['Zeynep Yılmaz'] = list;
          modified = true;
        }
      }

      if (qLower.contains('4-a') || qLower.contains('matematik')) {
        final list = updatedCourseInsights['4-A Matematik'] ?? [];
        if (!list.contains('Sınıf genelinde kesirlerde payda eşitleme tekrarı önerildi')) {
          list.add('Sınıf genelinde kesirlerde payda eşitleme tekrarı önerildi');
          updatedCourseInsights['4-A Matematik'] = list;
          modified = true;
        }
      }

      if (modified) {
        final newGraph = graph.copyWith(
          studentInsights: updatedStudentInsights,
          courseInsights: updatedCourseInsights,
          summary: 'Öğretmen $teacher.fullName (${teacher.subject ?? "Sınıf Öğretmeni"}) için aktif öğrenci ve ders kazanım tespitleri mevcuttur.',
          updatedAt: DateTime.now(),
        );
        await _graphRepository.saveMemoryGraph(newGraph);
      }
    } catch (e) {
      debugPrint('_distillAndSaveMemoryGraph error: $e');
    }
  }
}
