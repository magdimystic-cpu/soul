import '../domain/post.dart';

/// DEMO DATA — UI preview only. Not connected to the SOUL API.
class DemoFeedRepository implements FeedRepository {
  DemoFeedRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  @override
  bool get isDemo => true;

  @override
  Future<List<Post>> fetchTrending() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final now = _clock();
    return [
      Post(
        id: 'demo-post-1',
        authorName: 'نور',
        authorUsername: 'demo_noor',
        body: 'غرفة الليلة كانت مختلفة… شكراً لكل من شارك بصوته ✨',
        createdAt: now.subtract(const Duration(minutes: 18)),
        likeCount: 342,
        commentCount: 41,
      ),
      Post(
        id: 'demo-post-2',
        authorName: 'Omar',
        authorUsername: 'demo_omar',
        body: 'Next Tech Talk: building realtime audio apps. Who is joining?',
        createdAt: now.subtract(const Duration(hours: 2)),
        likeCount: 128,
        commentCount: 23,
      ),
      Post(
        id: 'demo-post-3',
        authorName: 'ياسر',
        authorUsername: 'demo_yaser',
        body: 'جلسة عود جديدة الخميس القادم 🎶',
        createdAt: now.subtract(const Duration(hours: 5)),
        likeCount: 96,
        commentCount: 12,
      ),
    ];
  }
}
