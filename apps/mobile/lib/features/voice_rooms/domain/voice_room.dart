import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/constants/app_constants.dart';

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

    /// VIP level (0 = none). Shown as a badge next to the name.
    @Default(0) int vipLevel,

    /// Equipped avatar frame id from the store (null = no frame).
    String? frameId,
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

    /// Mic seats on stage: 16 by default, up to 20 (mirrors `ROOM_MIC_SEATS`).
    @Default(AppConstants.roomMicSeatsDefault) int micSeats,

    /// People currently holding a mic seat, in seat order.
    @Default(<RoomSpeaker>[]) List<RoomSpeaker> speakers,
    @Default(true) bool isLive,

    /// Public numeric room id shown to users (e.g. "ID: 100245").
    @Default('') String displayId,
    DateTime? startedAt,
  }) = _VoiceRoom;

  const VoiceRoom._();

  factory VoiceRoom.fromJson(Map<String, dynamic> json) => _$VoiceRoomFromJson(json);

  /// Seat count clamped to the supported 16–20 range.
  int get seatCount =>
      micSeats.clamp(AppConstants.roomMicSeatsMin, AppConstants.roomMicSeatsMax);

  int get freeSeats => (seatCount - speakers.length).clamp(0, seatCount);

  RoomSpeaker? get host {
    for (final speaker in speakers) {
      if (speaker.isHost) return speaker;
    }
    return speakers.isEmpty ? null : speakers.first;
  }
}
