import '../domain/conversation_preview.dart';

/// DEMO DATA — UI preview only. Not connected to the SOUL API.
class DemoMessagesRepository implements MessagesRepository {
  DemoMessagesRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  @override
  bool get isDemo => true;

  @override
  Future<List<ConversationPreview>> fetchInbox() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final now = _clock();
    return [
      ConversationPreview(
        id: 'demo-conv-1',
        title: 'نور',
        lastMessage: 'شكراً على الهدية 🌙',
        lastMessageAt: now.subtract(const Duration(minutes: 3)),
        unreadCount: 2,
        isOnline: true,
      ),
      ConversationPreview(
        id: 'demo-conv-2',
        title: 'Omar',
        lastMessage: 'See you in the room tonight!',
        lastMessageAt: now.subtract(const Duration(hours: 1)),
        isOnline: true,
      ),
      ConversationPreview(
        id: 'demo-conv-3',
        title: 'ريم',
        lastMessage: 'أرسلت لك رابط الفعالية',
        lastMessageAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
