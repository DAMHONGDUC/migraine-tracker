import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'app_palette.dart';

/// The app's short name for its colours.
extension AppThemeContext on BuildContext {
  AppPalette get palette => sdTheme as AppPalette;
}
