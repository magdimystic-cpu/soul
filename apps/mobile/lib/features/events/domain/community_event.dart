/// Scheduled community event (optionally hosted in a voice room).
class CommunityEvent {
  const CommunityEvent({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.organizerName,
    this.attendeeCount = 0,
  });

  final String id;
  final String title;
  final DateTime startsAt;
  final String organizerName;
  final int attendeeCount;
}

abstract interface class EventsRepository {
  bool get isDemo;
  Future<List<CommunityEvent>> fetchUpcoming();
}
