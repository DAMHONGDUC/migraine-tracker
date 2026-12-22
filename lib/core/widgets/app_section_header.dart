import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_padding.dart';

/// The title over a group of full-width rows, held off the group above it.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader(this.title, {this.first = false, super.key});

  final String title;

  /// The first section of a screen keeps no gap above it.
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppPadding.sectionHeader(first: first),
      child: SDSectionHeader(title),
    );
  }
}
