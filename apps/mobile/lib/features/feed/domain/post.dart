/// A post in the social feed.
class Post {
  const Post({
    required this.id,
    required this.authorName,
    required this.authorUsername,
    required this.body,
    required this.createdAt,
    this.likeCount = 0,
    this.commentCount = 0,
  });

  final String id;
  final String authorName;
  final String authorUsername;
  final String body;
  final DateTime createdAt;
  final int likeCount;
  final int commentCount;
}

abstract interface class FeedRepository {
  bool get isDemo;
  Future<List<Post>> fetchTrending();
}
