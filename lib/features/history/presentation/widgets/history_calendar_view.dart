import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/constants/calendar_constant.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_padding.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/widgets/app_colour_dot.dart';
import '../../../../core/widgets/app_legacy_material.dart';
import '../../../attacks/domain/entities/attack.dart';
import '../../domain/services/attacks_by_day.dart';
import 'attack_tile.dart';

/// Month calendar: each day with attacks is dotted in its worst intensity's severity colour; tapping a day lists that day's attacks below.
class HistoryCalendarView extends HookWidget {
  const HistoryCalendarView({
    required this.attacks,
    required this.bottomInset,
    super.key,
  });

  final List<Attack> attacks;

  final double bottomInset;

  static const _grouper = AttacksByDayGrouper();

  @override
  Widget build(BuildContext context) {
    final byDay = _grouper.groupByDay(attacks);
    final today = _grouper.dayKey(DateTime.now());
    final selected = useState(today);
    final focused = useState(today);
    final collapsed = useState(false);
    final scrollController = useScrollController();

    // - collapses once the list is meaningfully scrolled.
    useEffect(() {
      void onScroll() {
        if (!collapsed.value &&
            scrollController.offset > SDSpacingConstant.h32) {
          collapsed.value = true;
        }
      }

      scrollController.addListener(onScroll);
      return () => scrollController.removeListener(onScroll);
    }, [scrollController]);

    // - a drag past the top edge re-expands the calendar - dragDetails filters out ballistic bounces, so only an actual pull counts
    bool onScrollNotification(ScrollNotification notification) {
      if (!collapsed.value) return false;
      final pulling = switch (notification) {
        OverscrollNotification(:final dragDetails, :final overscroll) =>
          dragDetails != null && overscroll < 0,
        ScrollUpdateNotification(:final dragDetails, :final metrics) =>
          dragDetails != null && metrics.pixels < -SDSpacingConstant.h8,
        _ => false,
      };
      if (pulling) collapsed.value = false;
      return false;
    }

    final selectedAttacks = byDay[selected.value] ?? const <Attack>[];

    final daysOfWeekH = SDSpacingConstant.h20;
    final rowH = SDSpacingConstant.h44;

    return Padding(
      padding: EdgeInsets.only(
        left: AppPadding.horizontal,
        right: AppPadding.horizontal,
      ),
      child: Column(
        children: [
          // - calm height animation between month grid and week strip (hard rule 3: nothing flashy) - ClipRect keeps the mid-animation overflow invisible
          ClipRect(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: AppLegacyMaterial(
                child: TableCalendar<Attack>(
                  firstDay: CalendarConstant.historyFirstDay,
                  lastDay: DateTimeUtils.lastSelectableDay(today),
                  focusedDay: focused.value,
                  currentDay: today,
                  startingDayOfWeek: StartingDayOfWeek.monday,
                  locale: context.l10n.localeName,
                  calendarFormat: collapsed.value
                      ? CalendarFormat.week
                      : CalendarFormat.month,
                  // The collapsed strip drops the month-title header too: just the weekday labels and the selected week.
                  headerVisible: !collapsed.value,
                  rowHeight: rowH,
                  daysOfWeekHeight: daysOfWeekH,
                  selectedDayPredicate: (day) => isSameDay(day, selected.value),
                  eventLoader: (day) => byDay[_grouper.dayKey(day)] ?? const [],
                  onDaySelected: (selectedDay, focusedDay) {
                    selected.value = _grouper.dayKey(selectedDay);
                    focused.value = focusedDay;
                  },
                  onPageChanged: (focusedDay) => focused.value = focusedDay,
                  // Vertical swipe on the calendar itself: down expands to the month grid, up collapses to the week strip.
                  onFormatChanged: (format) =>
                      collapsed.value = format == CalendarFormat.week,
                  availableCalendarFormats: const {
                    CalendarFormat.month: '',
                    CalendarFormat.week: '',
                  },
                  headerStyle: HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: AppTextStyle.titleMedium,
                    leftChevronIcon: const SDIcon(
                      AppIconConstant.previous,
                      size: SDIconSize.large,
                    ),
                    rightChevronIcon: const SDIcon(
                      AppIconConstant.disclosure,
                      size: SDIconSize.large,
                    ),
                  ),
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: AppTextStyle.bodySmall.copyWith(
                      color: context.palette.muted,
                    ),
                    weekendStyle: AppTextStyle.bodySmall.copyWith(
                      color: context.palette.muted,
                    ),
                  ),
                  calendarStyle: CalendarStyle(
                    outsideDaysVisible: false,
                    defaultTextStyle: AppTextStyle.bodyMedium,
                    weekendTextStyle: AppTextStyle.bodyMedium,
                    todayDecoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.palette.primary.withValues(alpha: 0.6),
                      ),
                    ),
                    todayTextStyle: AppTextStyle.bodyMedium,
                    selectedDecoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.palette.primary.withValues(alpha: 0.28),
                    ),
                    selectedTextStyle: AppTextStyle.bodyMedium,
                  ),
                  calendarBuilders: CalendarBuilders<Attack>(
                    markerBuilder: (context, day, events) {
                      final peak = _grouper.peakIntensity(events);
                      if (peak == null) return null;
                      // The dot is colour-only — give VoiceOver count + peak.
                      return Semantics(
                        label: context.l10n.a11yCalendarMarker(
                          events.length,
                          peak,
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: SDSpacingConstant.h4,
                          ),
                          child: AppColourDot(color: AppColors.intensity(peak)),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: onScrollNotification,
              child: ListView(
                controller: scrollController,
                padding: EdgeInsets.zero,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: SDSpacingConstant.h8),
                    child: Text(
                      context.l10n.historyCalendarLegend,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.bodySmall.secondary,
                    ),
                  ),
                  SizedBox(height: SDSpacingConstant.h8),
                  if (selectedAttacks.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: SDSpacingConstant.h16,
                      ),
                      child: Text(
                        context.l10n.historyCalendarNoAttacks,
                        textAlign: TextAlign.center,
                        style: AppTextStyle.bodyMedium.secondary,
                      ),
                    )
                  else
                    for (final (i, attack) in selectedAttacks.indexed) ...[
                      if (i > 0) SizedBox(height: AppPadding.listItemGap),
                      AttackTile(attack: attack),
                    ],
                  // Clearance so the last tile scrolls past the floating glass nav.
                  SizedBox(height: bottomInset + SDSpacingConstant.h16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
