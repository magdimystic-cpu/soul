/// One row of the inbox. Message bodies are private: only participants see them.
class ConversationPreview {
  const ConversationPreview({
    required this.id,
    required this.title,
    required this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
    this.isOnline = false,
  });

  final String id;
  final String title;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;
  final bool isOnline;
}

abstract interface class MessagesRepository {
  bool get isDemo;
  Future<List<ConversationPreview>> fetchInbox();
}
