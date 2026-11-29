class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'timestampMs': timestamp.millisecondsSinceEpoch,
    };
  }

  factory AiChatMessage.fromMap(Map<String, dynamic> map, [String? docId]) {
    DateTime parsedTimestamp = DateTime.fromMillisecondsSinceEpoch(0);
    final rawMs = map['timestampMs'];
    final rawTime = map['timestamp'] ?? map['createdAt'];

    if (rawMs is num) {
      parsedTimestamp = DateTime.fromMillisecondsSinceEpoch(rawMs.toInt());
    } else if (rawTime != null) {
      if (rawTime is String) {
        parsedTimestamp =
            DateTime.tryParse(rawTime) ?? DateTime.fromMillisecondsSinceEpoch(0);
      } else if (rawTime is num) {
        parsedTimestamp = DateTime.fromMillisecondsSinceEpoch(rawTime.toInt());
      } else {
        try {
          parsedTimestamp = (rawTime as dynamic).toDate() as DateTime;
        } catch (_) {}
      }
    }

    return AiChatMessage(
      id: docId ?? (map['id']?.toString() ?? ''),
      text: map['text']?.toString() ?? '',
      isUser: map['isUser'] as bool? ?? false,
      timestamp: parsedTimestamp,
    );
  }
}
