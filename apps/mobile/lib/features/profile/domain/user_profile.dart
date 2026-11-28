import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

/// Public profile. Never contains email, phone or birth date (see docs/database privacy).
@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String id,
    required String username,
    required String displayName,
    String? bio,
    String? avatarUrl,
    String? countryCode,
    @Default(<String>[]) List<String> languages,
    @Default(0) int followerCount,
    @Default(0) int friendCount,
    @Default(0) int roomsHosted,
    @Default(0) int giftsReceived,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);
}

abstract interface class ProfileRepository {
  bool get isDemo;
  Future<UserProfile> fetchMyProfile();
}
