import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_refresh.dart';
import '../../../../../l10n/gen/app_localizations.dart';
import '../../../../attacks/providers.dart';
import '../../../../health/providers.dart';
import '../../../../weather/providers.dart';
import '../../../domain/entities/correlation_result.dart';
import '../../../domain/entities/exertion_correlation_result.dart';
import '../../../domain/enums/insights_tab.dart';
import '../../../providers.dart';
import '../../widgets/activity_card.dart';
import '../../widgets/factors_card.dart';
import '../../widgets/pressure_card.dart';
import '../../widgets/sleep_card.dart';

part 'insights_screen_body.dart';

/// One card at a time, behind a segmented switch under the app bar.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final List<InsightsTab> tabs = <InsightsTab>[
      InsightsTab.pressure,
      InsightsTab.activity,
      // iOS only: off HealthKit there is no sleep source at all.
      if (ref.watch(healthAvailableProvider)) InsightsTab.sleep,
      // Last: it reads the daily check-in rather than a sensor, so it is the one tab that says nothing on a fresh install.
      InsightsTab.factors,
    ];
    // Fall back rather than trust the stored tab: Sleep leaves the list off iOS, and indexing a shorter strip with it would throw.
    final InsightsTab watched = ref.watch(insightsTabProvider);
    final InsightsTab selected = tabs.contains(watched) ? watched : tabs.first;

    return SDScaffold(
      header: AppHeader(title: l10n.insightsTitle),
      body: Column(
        children: <Widget>[
          Padding(
            // Clears the app bar; the card below still scrolls under it.
            padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
            child: SDSegmented<InsightsTab>(
              selected: selected,
              onChanged: ref.read(insightsTabProvider.notifier).set,
              segments: <SDSegment<InsightsTab>>[
                for (final InsightsTab tab in tabs)
                  SDSegment<InsightsTab>(tab, _label(l10n, tab)),
              ],
            ),
          ),
          SizedBox(height: AppPadding.listItemGap),
          Expanded(
            child: _TabBody(tabs: tabs, selected: selected),
          ),
        ],
      ),
    );
  }

  /// A tab's name is its card's name — one string for both, so the segment and the heading under it can never come to disagree.
  String _label(AppLocalizations l10n, InsightsTab tab) => switch (tab) {
    InsightsTab.pressure => l10n.insightsPressureTitle,
    InsightsTab.activity => l10n.activityCardTitle,
    InsightsTab.sleep => l10n.sleepCardTitle,
    InsightsTab.factors => l10n.factorsCardTitle,
  };
}
