import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:system_design_charts/system_design_charts.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/widgets/charts/app_chart.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/enums/health_range.dart';
import '../../domain/services/health_range_buckets.dart';

/// The bar chart under a [HealthRangeSelector], for steps and for sleep alike.
class HealthRangeChart extends StatelessWidget {
  const HealthRangeChart({
    required this.buckets,
    required this.range,
    required this.color,
    required this.tooltip,
    required this.semanticsLabel,
    super.key,
  });

  final List<HealthBucket> buckets;
  final HealthRange range;
  final Color color;

  /// Words a bar's value — "8,234 steps", "7h 20m".
  final String Function(num value) tooltip;

  /// What the chart is, for VoiceOver: bars themselves say nothing.
  final String semanticsLabel;

  /// Above this many bars the labels are dropped rather than overlapped.
  static const int _maxLabelledBars = 14;

  /// How a bucket's start reads under its bar.
  String _label(AppLocalizations l10n, DateTime start) => switch (range) {
    HealthRange.day => DateFormat.j(l10n.localeName).format(start),
    HealthRange.week => DateFormat.E(l10n.localeName).format(start),
    HealthRange.month => DateFormat.d(l10n.localeName).format(start),
    HealthRange.halfYear => DateFormat.MMMd(l10n.localeName).format(start),
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool labelled = buckets.length <= _maxLabelledBars;

    if (buckets.isEmpty) {
      // The plot's own height, so an empty window does not collapse the card and then push it open again when the bars arrive.
      return SizedBox(
        height: SDChartStyle.plotHeight,
        child: SDEmptyState(
          icon: AppIconConstant.barChart,
          title: l10n.healthRangeEmpty,
          kind: SDEmptyKind.section,
        ),
      );
    }

    // Untitled: the card heading and the range selector already say what this is.
    return AppChart(
      summary: semanticsLabel,
      height: SDChartStyle.plotHeight,
      child: SDBarChart(
        bars: <SDBar>[
          for (final HealthBucket bucket in buckets)
            SDBar(
              value: bucket.value,
              label: labelled ? _label(l10n, bucket.start) : '',
            ),
        ],
        color: color,
        tooltip: tooltip,
      ),
    );
  }
}
