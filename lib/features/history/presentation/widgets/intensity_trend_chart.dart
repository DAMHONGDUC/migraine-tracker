import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:system_design_charts/system_design_charts.dart';

import '../../../../core/constants/log_flow_constant.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../../../core/widgets/charts/app_chart.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/services/chart_analytics.dart';

/// Line chart of average pain intensity per week (0–10).
class IntensityTrendChart extends StatelessWidget {
  const IntensityTrendChart({required this.points, super.key});

  /// The 0–10 pain scale is fixed, so the axis is too — a trend that rescales itself week to week would read as movement that isn't there.

  final List<IntensityTrendPoint> points;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final DateFormat weekLabel = DateFormat.Md(l10n.localeName);
    final List<FlSpot> spots = <FlSpot>[
      for (final (int index, IntensityTrendPoint point) in points.indexed)
        if (point.average != null) FlSpot(index.toDouble(), point.average!),
    ];

    return AppChart(
      title: l10n.historyChartIntensityTitle,
      summary: l10n.a11yChart(l10n.historyChartIntensityTitle),
      height: SDChartStyle.plotHeight,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: LogFlowConstant.intensityMax,
          minX: 0,
          maxX: (points.length - 1).toDouble(),
          gridData: SDChartStyle.grid(
            context.palette,
            interval: LogFlowConstant.intensityGridInterval,
          ),
          borderData: FlBorderData(show: false),
          titlesData: SDChartStyle.titles(
            context.palette,
            interval: LogFlowConstant.intensityGridInterval,
            value: (double value) => '${value.toInt()}',
            // Label every other week to avoid collisions.
            label: (int index) => index.isOdd || index >= points.length
                ? null
                : weekLabel.format(points[index].weekStart),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (LineBarSpot _) => context.palette.chip,
              getTooltipItems: (List<LineBarSpot> touched) => <LineTooltipItem>[
                for (final LineBarSpot spot in touched)
                  LineTooltipItem(
                    l10n.historyChartIntensityTooltip(
                      spot.y.toStringAsFixed(1),
                    ),
                    SDChartStyle.tooltipLabel(context.palette),
                  ),
              ],
            ),
          ),
          lineBarsData: <LineChartBarData>[
            LineChartBarData(
              spots: spots,
              isCurved: true,
              preventCurveOverShooting: true,
              color: AppColors.primary,
              barWidth: SDSpacingConstant.w2,
              dotData: FlDotData(
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: SDSpacingConstant.r4,
                  color: AppColors.primary,
                  strokeWidth: 0,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
