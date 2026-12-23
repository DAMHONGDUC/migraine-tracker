import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_padding.dart';

/// The row of filter chips under a screen's title: it scrolls sideways and never moves with the list (owner's call).
class AppFilterStrip extends StatelessWidget implements PreferredSizeWidget {
  const AppFilterStrip({required this.child, super.key});

  final Widget child;

  @override
  Size get preferredSize => Size.fromHeight(SDSpacingConstant.h56);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
        child: child,
      ),
    );
  }
}
