import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/head_region_label.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/charts/app_chart.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/services/chart_analytics.dart';

/// Horizontal bar chart of attacks per head area, most-frequent first.
class LocationBreakdownChart extends StatelessWidget {
  const LocationBreakdownChart({required this.counts, super.key});

  final List<LocationCount> counts;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final int maxCount = counts.fold(
      0,
      (int m, LocationCount c) => max(m, c.count),
    );

    return AppChart(
      title: l10n.historyChartLocationTitle,
      summary: l10n.a11yChart(l10n.historyChartLocationTitle),
      child: Column(
        children: <Widget>[
          for (final LocationCount entry in counts)
            Padding(
              padding: EdgeInsets.only(bottom: SDSpacingConstant.h8),
              child: SDProgressRow(
                label: entry.region.label(l10n),
                value: '${entry.count}',
                fraction: maxCount == 0 ? 0 : entry.count / maxCount,
                tone: AppColors.chartSeries,
              ),
            ),
        ],
      ),
    );
  }
}
