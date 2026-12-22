import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'app_colors.dart';
import 'app_palette.dart';

/// Every text style in the app: the kit's scale under the names the screens use, so no widget names a size.
final class AppTextStyle {
  // Material spaces its letters out; whatever inherits from it does not.
  static TextStyle _plain(TextStyle style) => style.copyWith(letterSpacing: 0);

  static TextStyle get _strong =>
      _plain(SDTextStyle.bodyStrong(AppPalette.dark));
  static TextStyle get _body => _plain(SDTextStyle.body(AppPalette.dark));
  static TextStyle get _caption =>
      _plain(SDTextStyle.caption(AppPalette.dark))
          .copyWith(color: AppColors.textPrimary);

  /// The one number a card or a screen is about.
  static TextStyle get displaySmall => SDTextStyle.display(AppPalette.dark);

  static TextStyle get titleLarge => _plain(SDTextStyle.title(AppPalette.dark));
  static TextStyle get titleMedium => _strong;
  static TextStyle get titleSmall => _strong;

  static TextStyle get bodyLarge => _body;
  static TextStyle get bodyMedium => _body;
  static TextStyle get bodySmall => _caption;

  static TextStyle get labelLarge => _strong;
  static TextStyle get labelSmall =>
      _caption.copyWith(fontWeight: SDTextStyle.semibold);

  /// Below the scale: the step bar's labels only.
  static TextStyle get labelTiny => _plain(SDTextStyle.note(AppPalette.dark))
      .copyWith(fontWeight: SDTextStyle.semibold, color: AppColors.textPrimary);
}

/// Shorthand for the two adjustments used all over the app.
extension AppTextStyleX on TextStyle {
  /// Muted variant for supporting copy.
  TextStyle get secondary => copyWith(color: AppColors.textSecondary);

  /// Semi-bold emphasis for highlighted values.
  TextStyle get w600 => copyWith(fontWeight: SDTextStyle.semibold);
}
