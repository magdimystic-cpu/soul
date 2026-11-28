import '../domain/community_event.dart';

/// DEMO DATA — UI preview only. Dates are generated relative to "now".
class DemoEventsRepository implements EventsRepository {
  DemoEventsRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  @override
  bool get isDemo => true;

  @override
  Future<List<CommunityEvent>> fetchUpcoming() async {
    final now = _clock();
    return [
      CommunityEvent(
        id: 'demo-event-1',
        title: 'أمسية شعرية مفتوحة',
        startsAt: now.add(const Duration(days: 1, hours: 2)),
        organizerName: 'نور',
        attendeeCount: 128,
      ),
      CommunityEvent(
        id: 'demo-event-2',
        title: 'Startup Stories AMA',
        startsAt: now.add(const Duration(days: 3)),
        organizerName: 'Omar',
        attendeeCount: 64,
      ),
    ];
  }
}
