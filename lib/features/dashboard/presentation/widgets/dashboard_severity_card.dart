import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:system_design_charts/system_design_charts.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../../../core/widgets/charts/severity_breakdown_chart.dart';
import '../../../../core/widgets/dashboard_chevron.dart';
import '../../../attacks/providers.dart';
import '../../../history/domain/enums/history_view_mode.dart';
import '../../../history/domain/services/chart_analytics.dart';
import '../../../history/providers.dart';

/// Dashboard preview of the severity mix.
class DashboardSeverityCard extends ConsumerWidget {
  const DashboardSeverityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final attacks = ref.watch(attacksStreamProvider).value ?? const [];
    final List<SeverityCount> counts = const SeverityBreakdownCalculator()
        .compute(attacks);
    final bool hasAttacks = attacks.isNotEmpty;
    // The real mix, or the scale it will be drawn on.
    final List<SDDonutSlice> slices = hasAttacks
        ? SeverityBreakdownSlices.of(counts, l10n)
        : SeverityBreakdownSlices.placeholder(l10n);

    void openChart() {
      ref.read(historyViewModeProvider.notifier).select(HistoryViewMode.chart);
      context.goNamed(AppRoutes.history.name);
    }

    return SDCard(
      // Nothing to open while there is nothing to chart: the History chart is as empty as this card, so tapping through would be a dead end.
      onTap: hasAttacks ? openChart : null,
      color: context.palette.segment,
      padding: EdgeInsets.all(SDSpacingConstant.w16),
      child: Row(
        children: [
          // The ring is hidden from VoiceOver: the legend beside it already names every band and its count.
          ExcludeSemantics(
            child: SizedBox(
              width: SDSpacingConstant.r88,
              height: SDSpacingConstant.r88,
              child: FittedBox(
                child: SizedBox.square(
                  dimension: SDChartStyle.plotHeight,
                  child: SDDonutChart(slices: slices),
                ),
              ),
            ),
          ),
          SizedBox(width: SDSpacingConstant.w16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.historyChartSeverityTitle,
                        style: AppTextStyle.titleSmall,
                      ),
                    ),
                    // Absent while empty, where the card opens nothing — the mark promises a screen, so it may not appear above a tap that goes nowhere.
                    if (hasAttacks) const DashboardChevron(),
                  ],
                ),
                SizedBox(height: SDSpacingConstant.h8),
                // The legend carries the band names either way.
                SDDonutLegend(slices: slices),
                if (!hasAttacks) ...<Widget>[
                  SizedBox(height: SDSpacingConstant.h8),
                  SDEmptyState(
                    icon: AppIconConstant.analysis,
                    title: l10n.dashboardSeverityEmpty,
                    kind: SDEmptyKind.section,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
