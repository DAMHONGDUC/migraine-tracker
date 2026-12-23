import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/theme/app_icon_constant.dart';
import '../theme/app_theme_context.dart';

/// The "there is more inside" mark every dashboard card that opens something wears at its trailing edge.
class DashboardChevron extends StatelessWidget {
  const DashboardChevron({super.key});

  @override
  Widget build(BuildContext context) {
    return SDIcon(
      AppIconConstant.disclosure,
      size: SDIconSize.medium,
      color: context.palette.muted,
    );
  }
}
