import 'dart:convert';

import 'package:frontal/features/chat/chat_kv.dart';
import 'package:frontal/features/chat/chat_models.dart';

class ChatSnapshot {
  ChatSnapshot({
    required this.threads,
    required this.activeId,
    required this.modelInstalled,
    required this.seq,
  });

  final List<ChatThread> threads;
  final String activeId;
  final bool modelInstalled;
  final int seq;
}

class ChatStore {
  ChatStore._();

  static const _prefsKey = 'frontal.chat.v1';

  static ChatSnapshot? load() {
    final raw = ChatKv.read(_prefsKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      return _decode(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  static void save(ChatSnapshot snapshot) {
    try {
      ChatKv.write(_prefsKey, jsonEncode(_encode(snapshot)));
    } catch (_) {}
  }

  static void clear() {
    ChatKv.remove(_prefsKey);
  }

  static Map<String, dynamic> _encode(ChatSnapshot snapshot) {
    return {
      'activeId': snapshot.activeId,
      'modelInstalled': snapshot.modelInstalled,
      'seq': snapshot.seq,
      'threads': [
        for (final thread in snapshot.threads)
          if (!thread.isLocal) _threadToJson(thread),
      ],
    };
  }

  static ChatSnapshot _decode(Map<String, dynamic> json) {
    final threadMaps = (json['threads'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
    final threads = threadMaps.map(_threadFromJson).toList(growable: false);
    return ChatSnapshot(
      threads: threads,
      activeId: json['activeId'] as String? ?? 'open',
      modelInstalled: json['modelInstalled'] as bool? ?? false,
      seq: json['seq'] as int? ?? 100,
    );
  }

  static Map<String, dynamic> _threadToJson(ChatThread thread) {
    return {
      'id': thread.id,
      'title': thread.title,
      'updatedAt': thread.updatedAt.toUtc().toIso8601String(),
      'messages': [
        for (final message in thread.messages) _messageToJson(message),
      ],
    };
  }

  static ChatThread _threadFromJson(Map<String, dynamic> json) {
    final messageMaps = (json['messages'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item));
    return ChatThread(
      id: json['id'] as String,
      title: json['title'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      messages: messageMaps.map(_messageFromJson).toList(growable: true),
    );
  }

  static Map<String, dynamic> _messageToJson(ChatMessage message) {
    return {
      'id': message.id,
      'role': message.role.name,
      'body': message.body,
      'sentAt': message.sentAt.toUtc().toIso8601String(),
    };
  }

  static ChatMessage _messageFromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String;
    final role = ChatRole.values.firstWhere((item) => item.name == roleName);
    return ChatMessage(
      id: json['id'] as String,
      role: role,
      body: json['body'] as String,
      sentAt: DateTime.parse(json['sentAt'] as String),
    );
  }
}
