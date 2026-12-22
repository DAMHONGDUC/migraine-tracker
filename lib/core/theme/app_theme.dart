import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'app_padding.dart';
import 'app_palette.dart';
import 'app_text_style.dart';

/// The app's one `ThemeData`, and the one place [AppPalette] is registered.
///
/// Dark only: the users are photophobic, and nothing flashes. **Registering the extension is not
/// optional**: every kit widget reads its colours from it, so a widget test pumps [dark] too.
final class AppTheme {
  /// Liquid Glass from iOS 26, plain surfaces everywhere else.
  static final SDStyle _style = SDLook.detect(
    isIos: Platform.isIOS,
    osVersion: Platform.operatingSystemVersion,
  );

  static ThemeData get dark {
    const AppPalette palette = AppPalette.dark;

    return ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.primary,
        brightness: Brightness.dark,
        primary: palette.primary,
        onPrimary: palette.onPrimary,
        secondary: palette.secondary,
        surface: palette.surface,
        surfaceContainerHigh: palette.segment,
        surfaceContainerHighest: palette.segment,
        onSurface: palette.ink,
        onSurfaceVariant: palette.muted,
        error: palette.danger,
      ),
      extensions: <ThemeExtension<dynamic>>[palette, SDLook(_style)],
      textTheme: TextTheme(
        displaySmall: AppTextStyle.displaySmall,
        headlineMedium: AppTextStyle.titleLarge,
        headlineSmall: AppTextStyle.titleLarge,
        titleLarge: AppTextStyle.titleLarge,
        titleMedium: AppTextStyle.titleMedium,
        titleSmall: AppTextStyle.titleSmall,
        bodyLarge: AppTextStyle.bodyLarge,
        bodyMedium: AppTextStyle.bodyMedium,
        bodySmall: AppTextStyle.bodySmall,
        labelLarge: AppTextStyle.labelLarge,
        labelMedium: AppTextStyle.labelSmall,
        labelSmall: AppTextStyle.labelSmall,
      ),
      scaffoldBackgroundColor: palette.background,
      appBarTheme: const AppBarTheme(
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      // A calm press: a faint wash, no ripple.
      splashFactory: NoSplash.splashFactory,
      highlightColor: palette.pressed,
      hoverColor: Colors.transparent,
      // Every row is inset the same from both edges. Material's own default is 16 before and 24 after,
      // and set here a new row cannot be the one that forgets.
      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
