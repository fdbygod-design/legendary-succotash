/// A single screenplay block in a cinematic chat transcript.
///
/// Each message is either a [MessageBlockType.dialogue] line (centered
/// character name + nested dialogue) or a [MessageBlockType.action] block
/// (full-width scene direction), mirroring standard screenplay formatting.
class ChatMessage {
  final String id;
  final String sceneId;
  final String speaker;
  final MessageRole role;
  final MessageBlockType blockType;
  final String content;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.sceneId,
    required this.speaker,
    required this.role,
    required this.blockType,
    required this.content,
    required this.timestamp,
  });

  factory ChatMessage.fromMap(String id, Map<String, dynamic> map) {
    return ChatMessage(
      id: id,
      sceneId: (map['sceneId'] ?? '') as String,
      speaker: (map['speaker'] ?? '') as String,
      role: MessageRole.fromName(map['role'] as String?),
      blockType: MessageBlockType.fromName(map['blockType'] as String?),
      content: (map['content'] ?? '') as String,
      timestamp: _parseTimestamp(map['timestamp']),
    );
  }

  Map<String, dynamic> toMap() => {
        'sceneId': sceneId,
        'speaker': speaker,
        'role': role.name,
        'blockType': blockType.name,
        'content': content,
        'timestamp': timestamp.toIso8601String(),
      };

  ChatMessage copyWith({
    String? id,
    String? sceneId,
    String? speaker,
    MessageRole? role,
    MessageBlockType? blockType,
    String? content,
    DateTime? timestamp,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      sceneId: sceneId ?? this.sceneId,
      speaker: speaker ?? this.speaker,
      role: role ?? this.role,
      blockType: blockType ?? this.blockType,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

DateTime _parseTimestamp(Object? raw) {
  if (raw is DateTime) return raw;
  if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
  if (raw is String && raw.isNotEmpty) {
    return DateTime.tryParse(raw) ?? DateTime.now();
  }
  return DateTime.now();
}

enum MessageRole {
  user,
  assistant;

  static MessageRole fromName(String? name) {
    return MessageRole.values.firstWhere(
      (r) => r.name == name,
      orElse: () => MessageRole.assistant,
    );
  }
}

enum MessageBlockType {
  dialogue,
  action;

  static MessageBlockType fromName(String? name) {
    return MessageBlockType.values.firstWhere(
      (b) => b.name == name,
      orElse: () => MessageBlockType.dialogue,
    );
  }
}
