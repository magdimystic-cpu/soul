import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_room.freezed.dart';
part 'voice_room.g.dart';

enum RoomCategory { chat, music, learning, gaming }

@freezed
abstract class RoomSpeaker with _$RoomSpeaker {
  const factory RoomSpeaker({
    required String id,
    required String displayName,
    String? avatarUrl,
    @Default(false) bool isHost,
    @Default(false) bool isSpeaking,
  }) = _RoomSpeaker;

  factory RoomSpeaker.fromJson(Map<String, dynamic> json) => _$RoomSpeakerFromJson(json);
}

/// A live or scheduled voice room as shown in discovery and preview.
/// Mirrors `RoomSummary` in packages/shared-types.
@freezed
abstract class VoiceRoom with _$VoiceRoom {
  const factory VoiceRoom({
    required String id,
    required String title,
    String? topic,
    required RoomCategory category,
    @Default('ar') String language,
    required int listenerCount,
    @Default(<RoomSpeaker>[]) List<RoomSpeaker> speakers,
    @Default(true) bool isLive,
    DateTime? startedAt,
  }) = _VoiceRoom;

  const VoiceRoom._();

  factory VoiceRoom.fromJson(Map<String, dynamic> json) => _$VoiceRoomFromJson(json);

  RoomSpeaker? get host {
    for (final speaker in speakers) {
      if (speaker.isHost) return speaker;
    }
    return speakers.isEmpty ? null : speakers.first;
  }
}
