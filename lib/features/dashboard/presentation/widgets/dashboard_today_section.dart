import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/duration_label.dart';
import '../../../../core/extensions/step_count_label.dart';
import '../../../../core/router/navigation_utils.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../health/domain/entities/sleep_summary.dart';
import '../../../health/domain/entities/step_summary.dart';
import '../../../health/providers.dart';
import '../../../insights/domain/enums/insights_tab.dart';
import '../../../weather/domain/entities/weather_report.dart';
import '../../../weather/providers.dart';

/// What today's readings say, in one line each, straight to the card that explains them.
class DashboardTodaySection extends ConsumerWidget {
  const DashboardTodaySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final List<_Reading> readings = _readings(l10n, ref);

    if (readings.isEmpty) return const SizedBox.shrink();

    return SDCard(
      padding: EdgeInsets.all(SDSpacingConstant.w16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.dashboardTodayTitle, style: AppTextStyle.titleMedium),
          SizedBox(height: SDSpacingConstant.h8),
          // Between rows only — a rule above the first would sit on the card's own edge.
          for (final (int index, _Reading reading) in readings.indexed) ...[
            if (index > 0) const SDDivider(),
            _ReadingRow(reading: reading),
          ],
        ],
      ),
    );
  }

  /// The three, in the order Insights lists them, skipping any with no value.
  List<_Reading> _readings(AppLocalizations l10n, WidgetRef ref) {
    final WeatherReport? weather = ref.watch(weatherReportProvider).value;
    final StepSummary? steps = ref.watch(stepSummaryProvider).value;
    final SleepSummary? sleep = ref.watch(sleepSummaryProvider).value;
    final WeatherConditions? now = weather?.current;

    return <_Reading>[
      if (now?.pressureHpa case final double value)
        _Reading(
          icon: AppIconConstant.pressure,
          label: l10n.insightsPressureTitle,
          value: l10n.insightsPressureValue('${value.round()}'),
          tab: InsightsTab.pressure,
        ),
      if (steps?.latest?.count case final int value)
        _Reading(
          icon: AppIconConstant.steps,
          label: l10n.activityCardTitle,
          value: value.label(l10n),
          tab: InsightsTab.activity,
        ),
      if (sleep?.latest?.duration case final Duration value)
        _Reading(
          icon: AppIconConstant.sleep,
          label: l10n.sleepCardTitle,
          value: value.label(l10n),
          tab: InsightsTab.sleep,
        ),
    ];
  }
}

/// One line of the section, ready to draw.
class _Reading {
  const _Reading({
    required this.icon,
    required this.label,
    required this.value,
    required this.tab,
  });

  final IconData icon;

  /// Both already localized. [label] is the Insights tab's own name, from the same ARB key, so the row and the card it opens cannot disagree.
  final String label;
  final String value;

  final InsightsTab tab;
}

class _ReadingRow extends ConsumerWidget {
  const _ReadingRow({required this.reading});

  final _Reading reading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () => NavigationUtils.toInsights(context, ref, reading.tab),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h12),
        child: Row(
          children: <Widget>[
            SDIcon(
              reading.icon,
              size: SDIconSize.large,
              color: AppColors.textSecondary,
            ),
            SizedBox(width: SDSpacingConstant.w12),
            Expanded(
              child: Text(
                reading.label,
                style: AppTextStyle.bodyMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: SDSpacingConstant.w8),
            Text(reading.value, style: AppTextStyle.bodyMedium.w600),
            SizedBox(width: SDSpacingConstant.w4),
            SDIcon(AppIconConstant.disclosure, color: context.palette.muted),
          ],
        ),
      ),
    );
  }
}
