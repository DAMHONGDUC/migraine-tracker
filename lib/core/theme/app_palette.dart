import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'app_colors.dart';

/// The kit's colour slots filled with [AppColors], plus the one colour only this app has.
///
/// Read it as `context.palette`; a kit widget reads the same instance through `context.sdTheme`.
/// There is one instance: the app is dark only, for users who cannot bear light.
final class AppPalette extends SDTheme {
  const AppPalette._()
    : secondary = AppColors.secondary,
      super(
        background: AppColors.background,
        surface: AppColors.surface,
        ink: AppColors.textPrimary,
        muted: AppColors.textSecondary,
        faint: AppColors.textFaint,
        hint: AppColors.textHint,
        line: AppColors.surfaceElevated,
        track: AppColors.surfaceElevated,
        segment: AppColors.surfaceElevated,
        segmentOn: AppColors.surfaceSelected,
        chip: AppColors.surfaceElevated,
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        accentSoft: AppColors.primarySoft,
        success: AppColors.success,
        successSoft: AppColors.successSoft,
        warning: AppColors.warning,
        danger: AppColors.error,
        glassLight: AppColors.textPrimary,
      );

  static const AppPalette dark = AppPalette._();

  /// Teal, the second accent: actions beside the main one.
  final Color secondary;

  /// The hairline round a control that stands alone on a card of readings.
  Color get outline => muted.withValues(alpha: 0.28);

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(covariant SDTheme? other, double t) => this;
}
