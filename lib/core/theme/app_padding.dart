import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// Where content sits on a screen. The kit owns the raw measures; this names how the app uses them.
final class AppPadding {
  /// Screen gutter: the one horizontal padding every scroll view applies.
  static double get horizontal => SDDimension.gutter;

  /// Air between the last row and whatever is pinned under it.
  static double get bottomGap => SDSpacingConstant.h16;

  static double get listItemGap => SDSpacingConstant.h12;
  static double get sectionGap => SDSpacingConstant.h20;

  /// Above a button pinned to the bottom, and between two stacked ones.
  static double get pinnedActionsGap => SDSpacingConstant.h16;
  static double get stackedActionsGap => SDSpacingConstant.h12;

  static EdgeInsets get card => EdgeInsets.all(SDSpacingConstant.w16);

  static EdgeInsets sectionHeader({bool first = false}) => EdgeInsets.fromLTRB(
    horizontal,
    first ? 0 : SDSpacingConstant.h24,
    horizontal,
    SDSpacingConstant.h8,
  );

  /// What a floating bar covers, home indicator included. Beside a tablet's panel there is no tab bar.
  static double floatingBarInset(BuildContext context) =>
      _viewBottom(context) +
      (SDNavPanelScope.of(context) == null ? SDDimension.navHeight : 0);

  /// Under a body that scrolls behind the log flow's step bar.
  static double stepBar(BuildContext context) =>
      _viewBottom(context) + SDDimension.navHeight + bottomGap;

  /// [floatingNav] is true on a tab screen, whose list scrolls under the bar.
  static double bottom(BuildContext context, {bool floatingNav = false}) =>
      floatingNav && SDNavPanelScope.of(context) == null
      ? floatingBarInset(context) + bottomGap
      : detailBottom(context);

  /// The home indicator, or a fixed gap on a device without one.
  static double detailBottom(BuildContext context) =>
      math.max(_viewBottom(context), SDSpacingConstant.h24);

  static EdgeInsets screen(BuildContext context, {bool floatingNav = false}) =>
      EdgeInsets.fromLTRB(
        horizontal,
        SDSpacingConstant.h8,
        horizontal,
        bottom(context, floatingNav: floatingNav),
      );

  /// For a list whose rows run to the screen's edges.
  static EdgeInsets fullBleed(
    BuildContext context, {
    bool floatingNav = false,
  }) => EdgeInsets.only(bottom: bottom(context, floatingNav: floatingNav));

  /// Read from the view: a shell's `Scaffold` zeroes the inset for its body.
  static double _viewBottom(BuildContext context) =>
      MediaQueryData.fromView(View.of(context)).viewPadding.bottom;
}
