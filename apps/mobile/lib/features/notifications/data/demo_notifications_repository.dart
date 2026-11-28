import '../domain/app_notification.dart';

/// DEMO DATA — UI preview only. Not connected to the SOUL API or push services.
class DemoNotificationsRepository implements NotificationsRepository {
  DemoNotificationsRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  @override
  bool get isDemo => true;

  @override
  Future<List<AppNotification>> fetchNotifications() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final now = _clock();
    return [
      AppNotification(
        id: 'demo-n1',
        type: AppNotificationType.roomStarted,
        title: 'نور بدأت غرفة',
        body: 'سهرة شعر وقصص — انضم الآن',
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
      AppNotification(
        id: 'demo-n2',
        type: AppNotificationType.giftReceived,
        title: 'Omar sent you a gift',
        body: '🌙 Moon',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      AppNotification(
        id: 'demo-n3',
        type: AppNotificationType.friendRequest,
        title: 'طلب صداقة جديد',
        body: 'ريم تريد إضافتك',
        createdAt: now.subtract(const Duration(hours: 6)),
        read: true,
      ),
      AppNotification(
        id: 'demo-n4',
        type: AppNotificationType.eventReminder,
        title: 'Event tomorrow',
        body: 'Startup Stories AMA',
        createdAt: now.subtract(const Duration(days: 1)),
        read: true,
      ),
    ];
  }
}
