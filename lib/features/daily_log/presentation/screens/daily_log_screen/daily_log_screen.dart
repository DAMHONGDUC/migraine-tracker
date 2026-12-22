import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/daily_log_backfill_constant.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_text_style.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/daily_factor_picker.dart';
import '../../../../../l10n/gen/app_localizations.dart';
import '../../../domain/entities/daily_log.dart';
import '../../../providers.dart';
import '../../controllers/daily_log_controller.dart';
import '../../widgets/daily_cycle_section.dart';
import '../../widgets/daily_rating_row.dart';

/// The 30-second check-in: how the night was, how the day was, and what else the day carried.
///
/// **Today, or a day the user missed inside
/// [DailyLogBackfillConstant.days].** There is still no date picker: a screen
/// offering any date invites filling a week in from memory, which would make
/// the control group worse than none. What it answers instead is the ordinary
/// failure — an attack bad enough to cost a day is exactly the day worth
/// having, and it used to be a permanent hole.
class DailyLogScreen extends HookConsumerWidget {
  const DailyLogScreen({this.dayKey, this.initialSleep, super.key});

  /// `yyyy-MM-dd` of the day being answered; null is today.
  final String? dayKey;

  /// A 1–5 sleep answer already tapped on the dashboard card, applied over the day's row once it has loaded; null leaves the row's own answer.
  final int? initialSleep;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    // Out of the window is not an error: it is today's check-in, which is what the button that got here was for.
    final DateTime day = DailyLogBackfillConstant.resolve(dayKey);
    final AsyncValue<DailyLog?> existing = ref.watch(
      dailyLogForDayProvider(day),
    );
    final DailyCheckInState state = ref.watch(dailyLogControllerProvider);
    final ObjectRef<bool> filled = useRef(false);

    // Once per mount, and not before the day's row has arrived: the stream
    // answers a frame after the screen opens, and filling from that empty first
    // frame would show an already-answered day as blank. After the fill the
    // screen owns the answers, so a later emission must not undo a tap.
    //
    // The fill itself is deferred, because a provider may not be written to
    // while the tree is building — and `useEffect` runs inside the build.
    useEffect(() {
      if (filled.value || existing.isLoading) return null;

      filled.value = true;
      final DailyLog? row = existing.value;

      Future<void>.microtask(() {
        if (!context.mounted) return;

        final DailyLogController controller = ref.read(
          dailyLogControllerProvider.notifier,
        )..load(row);
        if (initialSleep case final int sleep) {
          controller.presetSleepQuality(sleep);
        }
      });

      return null;
    }, <Object?>[existing]);

    Future<void> save() async {
      try {
        await ref.read(dailyLogControllerProvider.notifier).save(day);
        if (!context.mounted) return;

        SDNotice(message: l10n.dailyLogSaved).show(context);
        context.pop();
      } catch (_) {
        // Already logged by the controller; the screen's job is to say so.
        if (!context.mounted) return;
        SDNotice(
          message: l10n.dailyLogSaveFailed,
          kind: SDNoticeKind.error,
        ).show(context);
      }
    }

    return SDScaffold(
      header: AppHeader(title: l10n.dailyLogTitle),
      body: ListView(
        padding: AppPadding.screen(context),
        children: <Widget>[
          // Named only when it is not today: the ordinary check-in gains no chrome, and a backfilled one must not be mistaken for it.
          if (!DateTimeUtils.isSameDay(day, DateTime.now())) ...<Widget>[
            Text(
              DateFormat.yMMMMEEEEd(l10n.localeName).format(day),
              style: AppTextStyle.titleSmall,
            ),
            SizedBox(height: SDSpacingConstant.h8),
          ],
          Text(
            l10n.dailyLogWhy,
            style: AppTextStyle.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: AppPadding.sectionGap),
          DailyRatingRow(
            question: l10n.dailyLogSleepQuestion,
            labels: <String>[
              l10n.dailyLogSleep1,
              l10n.dailyLogSleep2,
              l10n.dailyLogSleep3,
              l10n.dailyLogSleep4,
              l10n.dailyLogSleep5,
            ],
            selected: state.sleepQuality,
            onSelected: ref
                .read(dailyLogControllerProvider.notifier)
                .pickSleepQuality,
          ),
          SizedBox(height: AppPadding.sectionGap),
          DailyRatingRow(
            question: l10n.dailyLogStressQuestion,
            labels: <String>[
              l10n.dailyLogStress1,
              l10n.dailyLogStress2,
              l10n.dailyLogStress3,
              l10n.dailyLogStress4,
              l10n.dailyLogStress5,
            ],
            selected: state.stressLevel,
            onSelected: ref
                .read(dailyLogControllerProvider.notifier)
                .pickStressLevel,
          ),
          SizedBox(height: AppPadding.sectionGap),
          Text(l10n.dailyLogFactorsQuestion, style: AppTextStyle.titleSmall),
          SizedBox(height: SDSpacingConstant.h12),
          DailyFactorPicker(
            selected: state.factors,
            onToggled: ref
                .read(dailyLogControllerProvider.notifier)
                .toggleFactor,
          ),
          SizedBox(height: AppPadding.sectionGap),
          // Last, and below the Save button's business: it asks nothing, so it must not stand between the questions and the answer button.
          const DailyCycleSection(),
          SizedBox(height: AppPadding.sectionGap),
          SDButton(
            // Nothing answered is nothing to write, and an empty save would blank a day the user filled in earlier.
            label: l10n.dailyLogSave,
            busy: state.isSaving,
            onPressed: state.hasAnswer ? save : null,
          ),
        ],
      ),
    );
  }
}
