import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/extensions/attack_filter_labels.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/extensions/symptom_tag_label.dart';
import '../../../../../core/theme/app_icon_constant.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/widgets/active_filter_summary.dart';
import '../../../../../core/widgets/all_filters_pill.dart';
import '../../../../../core/widgets/all_filters_sheet.dart';
import '../../../../../core/widgets/app_filter_chip.dart';
import '../../../../../core/widgets/app_filter_section.dart';
import '../../../../../core/widgets/app_filter_strip.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_refresh.dart';
import '../../../../../core/widgets/app_scroll_fill.dart';
import '../../../../../core/widgets/app_skeleton.dart';
import '../../../../../core/widgets/charts/severity_breakdown_chart.dart';
import '../../../../../l10n/gen/app_localizations.dart';
import '../../../../attacks/domain/entities/attack.dart';
import '../../../../attacks/providers.dart';
import '../../../../sync/providers.dart';
import '../../../domain/entities/attack_filter_options.dart';
import '../../../domain/enums/attack_filters.dart';
import '../../../domain/enums/history_period.dart';
import '../../../domain/enums/history_view_mode.dart';
import '../../../domain/services/chart_analytics.dart';
import '../../../domain/services/weekly_buckets.dart';
import '../../../providers.dart';
import '../../controllers/attack_filters_controller.dart';
import '../../widgets/attack_tile.dart';
import '../../widgets/history_calendar_view.dart';
import '../../widgets/history_view_toggle.dart';
import '../../widgets/intensity_trend_chart.dart';
import '../../widgets/location_breakdown_chart.dart';
import '../../widgets/time_of_day_chart.dart';
import '../../widgets/weekly_frequency_chart.dart';

part 'history_screen_filter_row.dart';
part 'history_screen_filter_sheet.dart';
part 'history_screen_chart_view.dart';
part 'history_screen_charts.dart';
part 'history_screen_attack_list.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    // The whole record decides the empty states; the filtered one is what the list and the charts draw. The calendar ignores the filters.
    final AsyncValue<List<Attack>> allAttacks = ref.watch(
      attacksStreamProvider,
    );
    final AsyncValue<List<Attack>> filtered = ref.watch(
      filteredAttacksProvider,
    );
    final HistoryViewMode mode = ref.watch(historyViewModeProvider);
    final syncStatus = ref.watch(syncControllerProvider);
    final bool isFirstSync = syncStatus.isSyncing && syncStatus.isFirstPull;
    // Nothing recorded yet is nothing to filter: no strip at all, and the content keeps the screen's own top gap instead of clearing one.
    final bool hasAttacks = (allAttacks.value ?? const <Attack>[]).isNotEmpty;
    // The calendar ignores the filters, so it does not carry them either: a strip that changes nothing on the screen it sits over is worse than none.
    final bool showFilter = hasAttacks && mode != HistoryViewMode.calendar;

    return SDScaffold(
      // - The all-filters pill, then one chip per axis, like the medications tab (owner's call). - Pinned under the app bar and never lifted into it (owner's call): the strip is where the filters are, and a bar that takes them over moves them mid-scroll.
      header: AppHeader(
        title: l10n.historyTitle,
        actions: <Widget>[
          HistoryViewToggle(
            mode: mode,
            onChanged: ref.read(historyViewModeProvider.notifier).select,
          ),
        ],
        bottom: showFilter ? const AppFilterStrip(child: _FilterRow()) : null,
      ),
      body: SDRefreshIndicator(
        onRefresh: () =>
            AppRefresh.run(() => ref.invalidate(attacksStreamProvider)),
        child: switch (allAttacks) {
          // Signed in on a new device: the list is empty because the history is still arriving, not because there is none.
          AsyncData(value: final List<Attack> all)
              when all.isEmpty && isFirstSync =>
            AppScrollFill(
              child: SDEmptyState(
                icon: AppIconConstant.cloudDownload,
                title: l10n.historyFirstSyncLoading,
                kind: SDEmptyKind.page,
              ),
            ),
          AsyncData(value: final List<Attack> all) when all.isEmpty =>
            AppScrollFill(
              child: SDEmptyState(
                icon: AppIconConstant.attackList,
                title: l10n.historyEmpty,
                kind: SDEmptyKind.page,
              ),
            ),
          AsyncData(value: final List<Attack> all) => Builder(
            builder: (BuildContext context) {
              final List<Attack> list = switch (filtered) {
                AsyncData(value: final List<Attack> value) => value,
                _ => const <Attack>[],
              };
              // One shared inset keeps all history views above the floating navigation.
              final double bottomInset = AppPadding.bottom(
                context,
                floatingNav: true,
              );

              // IndexedStack keeps ALL views alive so switching modes preserves state (scroll position, selected day, layout).
              return IndexedStack(
                index: HistoryViewMode.values.indexOf(mode),
                children: <Widget>[
                  _AttackList(attacks: list, bottomInset: bottomInset),
                  // Calendar ignores the filters by design.
                  HistoryCalendarView(attacks: all, bottomInset: bottomInset),
                  _ChartView(attacks: list, bottomInset: bottomInset),
                ],
              );
            },
          ),
          AsyncError() => AppScrollFill(
            child: SDEmptyState(
              icon: AppIconConstant.attackList,
              title: l10n.historyEmpty,
              kind: SDEmptyKind.page,
            ),
          ),
          // The list's own shape.
          _ => Padding(
            padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
            child: const AppListSkeleton(),
          ),
        },
      ),
    );
  }
}
