import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/constants/home_widget_constant.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/head_region_label.dart';
import '../../../../core/extensions/intensity_severity_label.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_padding.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../domain/entities/attack.dart';
import '../../domain/services/falling_pressure_month_counter.dart';
import '../../providers.dart';
import 'attack_details_sheet.dart';

/// Confirmation after the attack is saved. Calm, static — no flashing.
///
/// **It reads back what was just written** (2026-09-30 redesign): intensity,
/// where, when, and the pressure when a reading is already attached. "Logged."
/// on its own asked the user to trust a save they could not see, at the one
/// moment in the flow they are most likely to have mistapped. The weather row
/// is left out rather than shown pending: attack logging is offline-first and
/// the reading is backfilled later (hard rule 4).
class SavedStep extends ConsumerWidget {
  const SavedStep({
    required this.attackId,
    required this.startedAt,
    required this.onDone,
    super.key,
  });

  final String attackId;

  /// The instant just saved, so the details sheet knows which day a trigger belongs to.
  final DateTime startedAt;
  final VoidCallback onDone;

  /// The tint in the tick's disc and the glow around it — a halo, not a light.
  static const double _discAlpha = 0.14;

  static const FallingPressureMonthCounter _counter =
      FallingPressureMonthCounter();
  static const double _glowAlpha = 0.22;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final Attack? attack = ref.watch(attackByIdProvider(attackId)).value;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppPadding.horizontal,
        vertical: SDSpacingConstant.h24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.6, end: 1),
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutBack,
                        builder: (context, scale, child) {
                          return Transform.scale(scale: scale, child: child);
                        },
                        child: Container(
                          width: SDSpacingConstant.r88,
                          height: SDSpacingConstant.r88,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withValues(
                              alpha: _discAlpha,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(
                                  alpha: _glowAlpha,
                                ),
                                blurRadius: SDSpacingConstant.r64,
                              ),
                            ],
                          ),
                          child: const SDIcon(
                            AppIconConstant.saved,
                            size: SDIconSize.hero,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: SDSpacingConstant.h20),
                    Text(
                      l10n.logSavedTitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.titleLarge,
                    ),
                    SizedBox(height: SDSpacingConstant.h4),
                    Text(
                      l10n.logSavedSubtitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.bodyLarge.secondary,
                    ),
                    if (attack != null) ...[
                      SizedBox(height: SDSpacingConstant.h32),
                      _SavedSummary(attack: attack),
                      if (_counter.count(
                            attack,
                            ref.watch(attacksStreamProvider).value ??
                                const <Attack>[],
                          )
                          case final int count) ...[
                        SizedBox(height: SDSpacingConstant.h12),
                        _PressurePatternNote(count: count),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: SDSpacingConstant.h16),
          SDButton(
            label: l10n.logAddDetails,
            variant: SDButtonVariant.secondary,
            onPressed: () => AttackDetailsSheet(
              attackId: attackId,
              startedAt: startedAt,
            ).show(context),
          ),
          SizedBox(height: SDSpacingConstant.h12),
          SDButton(label: l10n.logDone, onPressed: onDone),
        ],
      ),
    );
  }
}

/// The saved attack, one labelled row per answer, dividers between.
class _SavedSummary extends StatelessWidget {
  const _SavedSummary({required this.attack});

  final Attack attack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final double? pressure = attack.weather?.pressureHpa;
    final double? delta = attack.weather?.pressureDelta24hHpa;

    final List<Widget> rows = [
      _SummaryRow(
        label: l10n.attackDetailIntensity,
        value: SDTagPill(
          label:
              '${attack.intensity} · ${attack.intensity.severityTitle(l10n)}',
          color: AppColors.intensity(attack.intensity),
        ),
      ),
      _SummaryRow(
        label: l10n.attackDetailLocation,
        value: _value(attack.regions.label(l10n)),
      ),
      _SummaryRow(
        label: l10n.attackDetailStartedAt,
        value: _value(
          DateFormat.MMMd(l10n.localeName)
              .add_jm()
              .format(attack.startedAt.toLocal()),
        ),
      ),
      if (pressure != null && delta != null)
        _SummaryRow(
          label: l10n.weatherDetailPressure,
          value: _value(
            '${l10n.weatherPressureValue(pressure.toStringAsFixed(1))} '
            '${_arrow(delta)} ${delta.abs().toStringAsFixed(1)}',
          ),
        ),
    ];

    return SDCard(
      child: Column(
        children: [
          for (final (int index, Widget row) in rows.indexed) ...[
            if (index > 0) const SDDivider(),
            row,
          ],
        ],
      ),
    );
  }

  /// The same steady band History's row tag draws, so one attack never reads "↑ 0.3" here and "→ 0.3" there.
  static String _arrow(double delta) {
    if (delta <= -HomeWidgetConstant.trendThresholdHpa) return '↓';
    if (delta >= HomeWidgetConstant.trendThresholdHpa) return '↑';
    return '→';
  }

  Widget _value(String text) {
    return Text(
      text,
      textAlign: TextAlign.end,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyle.bodyMedium,
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppPadding.horizontal,
        vertical: SDSpacingConstant.h12,
      ),
      child: Row(
        children: [
          Text(label, style: AppTextStyle.bodyMedium.secondary),
          SizedBox(width: SDSpacingConstant.w16),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: value),
          ),
        ],
      ),
    );
  }
}

/// The one personal line after a log: how many of this month's attacks came on a falling-pressure day.
///
/// The peak of the flow is the save, and the app's whole promise is the
/// pressure link — so when this attack is part of that pattern, the end of the
/// flow says so once, in the accent's tint, with nothing to tap.
class _PressurePatternNote extends StatelessWidget {
  const _PressurePatternNote({required this.count});

  final int count;

  static const double _fillAlpha = 0.08;
  static const double _borderAlpha = 0.16;

  @override
  Widget build(BuildContext context) {
    return SDCard(
      color: AppColors.primary.withValues(alpha: _fillAlpha),
      outline: AppColors.primary.withValues(alpha: _borderAlpha),
      padding: EdgeInsets.symmetric(
        horizontal: AppPadding.horizontal,
        vertical: SDSpacingConstant.h12,
      ),
      child: Row(
        children: [
          const SDIcon(
            AppIconConstant.pressure,
            size: SDIconSize.large,
            color: AppColors.primary,
          ),
          SizedBox(width: SDSpacingConstant.w12),
          Expanded(
            child: Text(
              context.l10n.logSavedPressurePattern(count),
              style: AppTextStyle.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
