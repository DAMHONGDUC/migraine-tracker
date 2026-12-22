import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../../insights/domain/entities/migraine_days_summary.dart';
import '../../../insights/providers.dart';

/// Migraine days this month — the figure a headache clinic opens with, and the one every preventive is judged on.
class MonthDaysCard extends ConsumerWidget {
  const MonthDaysCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MigraineDaysSummary summary = ref.watch(migraineDaysProvider);
    final MonthlyMigraineDays? current = summary.currentMonth;

    if (current == null) return const SizedBox.shrink();

    final int? change = summary.changeFromPreviousMonth;

    return SDCard(
      color: context.palette.segment,
      padding: EdgeInsets.all(SDSpacingConstant.w16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // The week card's caption shares its row with a chevron taller than the text. A zero-width strut of the chevron's height keeps both captions, and the counts under them, on one line — height only, so the caption keeps the full width and never wraps.
          Row(
            children: <Widget>[
              Expanded(
                // One line, or the counts of the two cards stop lining up.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    context.l10n.dashboardThisMonth,
                    style: AppTextStyle.labelSmall.secondary,
                  ),
                ),
              ),
              SizedBox(height: SDIconSize.medium.dimension),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h8),
          _DaysRow(days: current.days),
          // Nothing to compare against on a first month, and a trend line that has to invent a baseline is worse than no line.
          if (change != null) ...<Widget>[
            SizedBox(height: SDSpacingConstant.h8),
            _MonthTrendRow(change: change),
          ],
        ],
      ),
    );
  }
}

/// The number at display size with its unit under it — the same shape [WeekSummaryCard] uses, so the pair reads as one family.
class _DaysRow extends StatelessWidget {
  const _DaysRow({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$days', style: AppTextStyle.displaySmall.w600),
        // Under the number rather than beside it: the card is half the screen wide, and a unit beside the number would wrap in most locales.
        Text(
          context.l10n.dashboardMigraineDaysLabel(days),
          style: AppTextStyle.bodyMedium.secondary,
        ),
      ],
    );
  }
}

/// The month-on-month change, with the caveat that makes it honest.
class _MonthTrendRow extends StatelessWidget {
  const _MonthTrendRow({required this.change});

  final int change;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // - Teal marks the good direction; up and flat stay muted.
    final Color color = change < 0
        ? AppColors.secondary
        : AppColors.textSecondary;
    final IconData icon = switch (change) {
      < 0 => AppIconConstant.trendDown,
      > 0 => AppIconConstant.trendUp,
      _ => AppIconConstant.trendFlat,
    };
    final String label = switch (change) {
      < 0 => l10n.dashboardMonthTrendDown(-change),
      > 0 => l10n.dashboardMonthTrendUp(change),
      _ => l10n.dashboardMonthTrendSame,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            SDIcon(icon, size: SDIconSize.small, color: color),
            SizedBox(width: SDSpacingConstant.w6),
            Flexible(
              child: Text(
                label,
                style: AppTextStyle.bodySmall.copyWith(color: color),
              ),
            ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h4),
        Text(
          l10n.dashboardMonthPartial,
          style: AppTextStyle.labelSmall.secondary,
        ),
      ],
    );
  }
}
