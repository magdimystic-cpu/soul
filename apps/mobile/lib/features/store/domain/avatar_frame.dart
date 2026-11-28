import 'package:material_ui/material_ui.dart';

enum FrameRarity { rare, epic, legendary }

/// A purchasable avatar frame ("إطار") shown around the user's photo everywhere.
class AvatarFrame {
  const AvatarFrame({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.emblem,
    required this.colors,
    required this.priceCoins,
    required this.rarity,
    this.durationDays = 30,
  });

  final String id;
  final String nameAr;
  final String nameEn;

  /// Badge on top of the frame (placeholder until illustrated/animated frames exist).
  final String emblem;

  /// Ring gradient colors.
  final List<Color> colors;
  final int priceCoins;
  final FrameRarity rarity;
  final int durationDays;

  String localizedName(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;
}

abstract interface class StoreRepository {
  bool get isDemo;
  Future<List<AvatarFrame>> fetchFrames();
}
