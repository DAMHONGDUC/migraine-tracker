import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:system_design_charts/system_design_charts.dart';

import '../theme/app_padding.dart';

/// A line of text still to come, as a share of the width it will take.
class AppSkeletonLine extends StatelessWidget {
  const AppSkeletonLine({this.fraction = 1, this.height, super.key});

  final double fraction;
  final double? height;

  static double get gap => SDSpacingConstant.h8;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: fraction,
      child: SDSkeleton(height: height ?? SDSpacingConstant.h14),
    );
  }
}

/// A list still to come: rows at the pitch the real ones take, so nothing moves when they land.
class AppListSkeleton extends StatelessWidget {
  const AppListSkeleton({this.rows = 5, super.key});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppPadding.listItemGap,
      children: <Widget>[
        for (int row = 0; row < rows; row++)
          SDSkeleton(height: SDSpacingConstant.h64),
      ],
    );
  }
}

/// A chart still to come: its caption, then the plot.
class AppChartSkeleton extends StatelessWidget {
  const AppChartSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSkeletonLine.gap,
      children: <Widget>[
        const AppSkeletonLine(fraction: 0.45),
        SDSkeleton(height: SDChartStyle.plotHeight),
      ],
    );
  }
}
