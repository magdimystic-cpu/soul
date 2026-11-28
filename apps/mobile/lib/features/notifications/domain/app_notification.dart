/// Mirrors `NotificationType` in the database schema.
enum AppNotificationType { friendRequest, roomStarted, giftReceived, eventReminder, system }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
  });

  final String id;
  final AppNotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;
}

abstract interface class NotificationsRepository {
  bool get isDemo;
  Future<List<AppNotification>> fetchNotifications();
}
