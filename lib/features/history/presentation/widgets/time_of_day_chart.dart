import 'package:material_ui/material_ui.dart';
import 'package:system_design_charts/system_design_charts.dart';

import '../../../../core/extensions/chart_labels.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/charts/app_chart.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/services/chart_analytics.dart';

/// Bar chart of attacks by quarter of the day (night / morning / afternoon / evening). Teal series to set it apart from the lavender frequency bars.
class TimeOfDayChart extends StatelessWidget {
  const TimeOfDayChart({required this.counts, super.key});

  final List<DayPartCount> counts;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return AppChart(
      title: l10n.historyChartTimeTitle,
      summary: l10n.a11yChart(l10n.historyChartTimeTitle),
      height: SDChartStyle.plotHeight,
      child: SDBarChart(
        bars: <SDBar>[
          for (final DayPartCount entry in counts)
            SDBar(value: entry.count.toDouble(), label: entry.part.label(l10n)),
        ],
        color: AppColors.secondary,
        tooltip: (double value) => l10n.historyChartTooltip(value.toInt()),
      ),
    );
  }
}
