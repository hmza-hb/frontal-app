enum ChatRole { user, assistant }

enum InferenceMode { cloud, local }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.body,
    required this.sentAt,
  });

  final String id;
  final ChatRole role;
  final String body;
  final DateTime sentAt;
}

class ChatThread {
  ChatThread({
    required this.id,
    required this.title,
    required this.updatedAt,
    List<ChatMessage>? messages,
    this.isLocal = false,
  }) : messages = messages ?? <ChatMessage>[];

  final String id;
  String title;
  DateTime updatedAt;
  final List<ChatMessage> messages;
  final bool isLocal;
}

enum ThreadBucket { today, yesterday, lastWeek, older }

ThreadBucket bucketFor(DateTime at, DateTime now) {
  final startToday = DateTime(now.year, now.month, now.day);
  final startYesterday = startToday.subtract(const Duration(days: 1));
  final startWeek = startToday.subtract(const Duration(days: 7));
  if (!at.isBefore(startToday)) {
    return ThreadBucket.today;
  }
  if (!at.isBefore(startYesterday)) {
    return ThreadBucket.yesterday;
  }
  if (!at.isBefore(startWeek)) {
    return ThreadBucket.lastWeek;
  }
  return ThreadBucket.older;
}

String bucketLabel(ThreadBucket bucket) {
  return switch (bucket) {
    ThreadBucket.today => 'Today',
    ThreadBucket.yesterday => 'Yesterday',
    ThreadBucket.lastWeek => 'Last week',
    ThreadBucket.older => 'Older',
  };
}

String relativeTime(DateTime at, DateTime now) {
  final diff = now.difference(at);
  if (diff.inMinutes < 1) {
    return 'Just now';
  }
  if (diff.inMinutes < 60) {
    return '${diff.inMinutes}m';
  }
  if (diff.inHours < 24 && at.day == now.day) {
    return '${diff.inHours}h';
  }
  if (bucketFor(at, now) == ThreadBucket.yesterday) {
    return 'Yesterday';
  }
  if (diff.inDays < 7) {
    return '${diff.inDays}d';
  }
  return '${at.day}/${at.month}/${at.year}';
}

String initialsFor(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) {
    return 'F';
  }
  if (parts.length == 1) {
    return parts.first.substring(0, 1).toUpperCase();
  }
  return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
      .toUpperCase();
}
