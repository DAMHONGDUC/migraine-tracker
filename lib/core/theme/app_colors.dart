import 'dart:ui';

/// Photophobia-friendly palette. Hard rule: no pure white anywhere; the brightest surface allowed is the #1C1C1E family.
final class AppColors {
  /// Scaffold background — near black.
  static const Color background = Color(0xFF0E0E10);

  /// The one card colour.
  static const Color surface = Color(0xFF1C1C1E);

  /// One step above [surface], for anything that has to stay visible while sitting *on* a card or a sheet.
  static const Color surfaceElevated = Color(0xFF2C2C2E);

  /// The chosen part of a segmented control, on [surfaceElevated].
  static const Color surfaceSelected = Color(0xFF424246);

  /// Muted lavender — calm, low-glare accent.
  static const Color primary = Color(0xFFA594F9);
  static const Color onPrimary = Color(0xFF1C1C1E);

  /// [primary] at a tenth over [surface]: the wash behind an icon or a chosen chip.
  static const Color primarySoft = Color(0xFF2E2B3C);

  /// Soft teal secondary accent.
  static const Color secondary = Color(0xFF7FB8B0);

  /// It worked. The green of the `intensity` scale's "mild" band.
  static const Color success = Color(0xFF6FA890);
  static const Color successSoft = Color(0xFF26302C);

  /// Desaturated red for errors — no harsh alarm tones.
  static const Color error = Color(0xFFE5766E);

  /// One step below [error]: something is wrong but the user is not being
  /// stopped by it. The amber of the `intensity` scale's "moderate" band, so
  /// the app has one idea of "caution" rather than two that nearly match.
  static const Color warning = Color(0xFFD9C24E);

  /// Chart series color — one step darker than [primary] so it sits inside the dark-mode lightness band (validated: contrast ≥3:1 on [surface]).
  static const Color chartSeries = Color(0xFF9182EC);

  /// Off-white text; never pure white.
  static const Color textPrimary = Color(0xFFE4E2E8);
  static const Color textSecondary = Color(0xFF9E9CA6);

  /// One step quieter than [textSecondary], still readable on a card.
  static const Color textFaint = Color(0xFF8A8893);

  /// An empty field's example.
  static const Color textHint = Color(0xFF6F6D78);

  static const Color transparent = Color(0x00000000);

  /// Severity tint for a 1–10 pain intensity, in four bands: the familiar green → yellow → orange → red scale.
  static Color intensity(int value) {
    if (value <= 3) return const Color(0xFF6FA890); // mild — green
    if (value <= 6) return const Color(0xFFD9C24E); // moderate — yellow
    if (value <= 8) return const Color(0xFFE8823A); // severe — orange
    return const Color(0xFFCF3B34); // extreme — red
  }
}
