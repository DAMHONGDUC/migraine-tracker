import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../domain/enums/history_view_mode.dart';

/// Segmented toggle for the History representations: a pill track with an animated thumb that slides under the selected segment.
///
/// Its own control because the kit's segments are words, and three words do not fit beside the title.
class HistoryViewToggle extends StatelessWidget {
  const HistoryViewToggle({
    required this.mode,
    required this.onChanged,
    super.key,
  });

  final HistoryViewMode mode;
  final ValueChanged<HistoryViewMode> onChanged;

  static const Map<HistoryViewMode, IconData> _icons =
      <HistoryViewMode, IconData>{
        HistoryViewMode.list: AppIconConstant.listView,
        // Not calendar_month — that's the History tab's own icon in the bottom nav, and one icon must not mean two things.
        HistoryViewMode.calendar: AppIconConstant.calendarView,
        HistoryViewMode.chart: AppIconConstant.barChart,
      };

  @override
  Widget build(BuildContext context) {
    const List<HistoryViewMode> modes = HistoryViewMode.values;
    final double height = SDDimension.touchTarget;
    final BorderRadius radius = BorderRadius.circular(height / 2);

    final Widget track = SizedBox(
      width: SDSpacingConstant.w54 * modes.length,
      height: height,
      child: Stack(
        children: <Widget>[
          AnimatedAlign(
            duration: SDMotion.of(context, SDMotion.fast),
            curve: Curves.easeOutCubic,
            // Alignment.x spans -1 (start) … 1 (end).
            alignment: AlignmentDirectional(
              -1 + 2 * modes.indexOf(mode) / (modes.length - 1),
              0,
            ),
            child: FractionallySizedBox(
              widthFactor: 1 / modes.length,
              heightFactor: 1,
              child: Padding(
                padding: EdgeInsets.all(SDDimension.segmentTrack),
                // Solid, not a wash: the thumb is the one thing saying which view is on.
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.palette.primary,
                    borderRadius: radius,
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              for (final HistoryViewMode option in modes)
                Expanded(
                  child: _Segment(
                    icon: _icons[option]!,
                    label: switch (option) {
                      HistoryViewMode.list => context.l10n.a11yViewList,
                      HistoryViewMode.calendar => context.l10n.a11yViewCalendar,
                      HistoryViewMode.chart => context.l10n.a11yViewChart,
                    },
                    selected: option == mode,
                    onTap: () => onChanged(option),
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    if (context.sdLook.glass) {
      return SDGlass(
        borderRadius: radius,
        tint: context.palette.glassTrack,
        child: track,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.segment,
        borderRadius: radius,
      ),
      child: track,
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Icon-only segment — VoiceOver needs the name + selected state.
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: SDIcon(
            icon,
            // Dark on the filled thumb, light off it — the pair inverts, so the selected one is legible rather than merely tinted.
            color: selected ? context.palette.onPrimary : context.palette.muted,
          ),
        ),
      ),
    );
  }
}
