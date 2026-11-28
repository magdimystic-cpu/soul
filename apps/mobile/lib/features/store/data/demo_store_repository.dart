import 'package:material_ui/material_ui.dart';

import '../domain/avatar_frame.dart';

/// DEMO DATA — UI preview only. Frames are visual placeholders; nothing can be bought yet.
class DemoStoreRepository implements StoreRepository {
  const DemoStoreRepository();

  /// Frame catalog, also used to resolve equipped frames by id in rooms.
  static const List<AvatarFrame> frames = [
    AvatarFrame(
      id: 'frame_lion',
      nameAr: 'الأسد',
      nameEn: 'Lion',
      emblem: '🦁',
      colors: [Color(0xFFF3DDA2), Color(0xFFB8934A), Color(0xFF7A5A1A)],
      priceCoins: 3000,
      rarity: FrameRarity.legendary,
    ),
    AvatarFrame(
      id: 'frame_legend',
      nameAr: 'الأسطوري',
      nameEn: 'Legend',
      emblem: '👑',
      colors: [Color(0xFFE6C77A), Color(0xFF6B4FA8), Color(0xFFE6C77A)],
      priceCoins: 5000,
      rarity: FrameRarity.legendary,
    ),
    AvatarFrame(
      id: 'frame_dragon',
      nameAr: 'التنين',
      nameEn: 'Dragon',
      emblem: '🐉',
      colors: [Color(0xFFEF6B78), Color(0xFFB8934A), Color(0xFFEF6B78)],
      priceCoins: 4000,
      rarity: FrameRarity.legendary,
    ),
    AvatarFrame(
      id: 'frame_falcon',
      nameAr: 'الصقر',
      nameEn: 'Falcon',
      emblem: '🦅',
      colors: [Color(0xFFAFA5C5), Color(0xFF45365D), Color(0xFFAFA5C5)],
      priceCoins: 1500,
      rarity: FrameRarity.epic,
    ),
    AvatarFrame(
      id: 'frame_galaxy',
      nameAr: 'المجرّة',
      nameEn: 'Galaxy',
      emblem: '🌌',
      colors: [Color(0xFF6B4FA8), Color(0xFF302052), Color(0xFF55C99A)],
      priceCoins: 1200,
      rarity: FrameRarity.epic,
    ),
    AvatarFrame(
      id: 'frame_rose',
      nameAr: 'الورد',
      nameEn: 'Roses',
      emblem: '🌹',
      colors: [Color(0xFFEF6B78), Color(0xFFF4F0FA), Color(0xFFEF6B78)],
      priceCoins: 600,
      rarity: FrameRarity.rare,
    ),
    AvatarFrame(
      id: 'frame_moon',
      nameAr: 'الهلال',
      nameEn: 'Crescent',
      emblem: '🌙',
      colors: [Color(0xFFE6C77A), Color(0xFF171326), Color(0xFFE6C77A)],
      priceCoins: 500,
      rarity: FrameRarity.rare,
    ),
    AvatarFrame(
      id: 'frame_star',
      nameAr: 'النجمة',
      nameEn: 'Star',
      emblem: '⭐',
      colors: [Color(0xFFF4F0FA), Color(0xFFE6C77A), Color(0xFFF4F0FA)],
      priceCoins: 300,
      rarity: FrameRarity.rare,
    ),
  ];

  static AvatarFrame? byId(String? id) {
    if (id == null) return null;
    for (final frame in frames) {
      if (frame.id == id) return frame;
    }
    return null;
  }

  @override
  bool get isDemo => true;

  @override
  Future<List<AvatarFrame>> fetchFrames() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return frames;
  }
}
