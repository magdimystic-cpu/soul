/// Small display helpers shared across features (pure Dart, unit-tested).
abstract final class DisplayFormat {
  /// Country flag emoji from an ISO 3166-1 alpha-2 code: `YE` → 🇾🇪.
  /// Returns an empty string for anything that is not two ASCII letters.
  static String flag(String? isoCode) {
    final code = isoCode?.toUpperCase() ?? '';
    if (!RegExp(r'^[A-Z]{2}$').hasMatch(code)) return '';
    return String.fromCharCodes(code.codeUnits.map((c) => 0x1F1E6 + c - 0x41));
  }

  /// Compact counts: 950 → 950, 1234 → 1.2K, 56000 → 56K, 1250000 → 1.3M.
  static String compact(int value) {
    if (value < 1000) return '$value';
    final (divisor, suffix) = value >= 1000000 ? (1000000, 'M') : (1000, 'K');
    final scaled = value / divisor;
    final text = scaled >= 10 ? scaled.round().toString() : scaled.toStringAsFixed(1);
    return '${text.endsWith('.0') ? text.substring(0, text.length - 2) : text}$suffix';
  }
}
