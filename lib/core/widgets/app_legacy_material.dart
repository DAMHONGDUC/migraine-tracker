// ignore: deprecated_member_use, the packages this wraps still draw with it.
import 'package:flutter/material.dart' as legacy;
import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// Stands around a package that still draws with Flutter's own Material, which cannot see the app's `material_ui`
/// theme: without it such a widget turns up light, or throws for want of a Material above it.
class AppLegacyMaterial extends StatelessWidget {
  const AppLegacyMaterial({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return legacy.Theme(
      data: legacy.ThemeData(
        brightness: Brightness.dark,
        colorScheme: const legacy.ColorScheme.dark(
          primary: AppColors.primary,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
        ),
        scaffoldBackgroundColor: AppColors.background,
      ),
      child: legacy.Material(
        type: legacy.MaterialType.transparency,
        child: child,
      ),
    );
  }
}
