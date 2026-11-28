import '../domain/user_profile.dart';

/// DEMO DATA — the preview-mode profile. Not a real account.
class DemoProfileRepository implements ProfileRepository {
  const DemoProfileRepository();

  @override
  bool get isDemo => true;

  @override
  Future<UserProfile> fetchMyProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return const UserProfile(
      id: 'demo-me',
      username: 'preview_user',
      displayName: 'ضيف SOUL',
      bio: 'أستكشف SOUL بوضع المعاينة ✨',
      languages: ['ar', 'en'],
      followerCount: 1280,
      friendCount: 86,
      roomsHosted: 12,
      giftsReceived: 340,
    );
  }
}
