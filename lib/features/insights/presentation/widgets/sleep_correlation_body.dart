import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/duration_label.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/sleep_correlation_result.dart';
import '../../providers.dart';
import 'insight_body_skeleton.dart';
import 'insight_progress_body.dart';
import 'insight_settling_note.dart';

part 'sleep_correlation_body_insight.dart';
part 'sleep_correlation_body_no_variation.dart';
part 'sleep_correlation_body_not_connected.dart';

/// What the sleep analysis found: did attacks follow the short nights?
class SleepCorrelationBody extends ConsumerWidget {
  const SleepCorrelationBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<SleepCorrelationResult> value = ref.watch(
      sleepCorrelationProvider,
    );

    return switch (value) {
      AsyncData(value: final SleepCorrelationResult value) => switch (value) {
        SleepNotConnected() => const _NotConnected(),
        final SleepInsufficientData r => InsightProgressBody(
          icon: AppIconConstant.duration,
          message: context.l10n.insightsSleepInsufficientData(
            r.requiredNights,
            r.requiredPerGroup,
          ),
          progress: r.nightsWithSleep / r.requiredNights,
          caption: context.l10n.insightsSleepProgressCaption(
            r.nightsWithSleep,
            r.requiredNights,
          ),
        ),
        SleepNoVariation() => const _SleepNoVariationBody(),
        final SleepInsight r => _SleepInsightBody(result: r),
      },
      // The read is HealthKit's, which takes as long as it takes — drawn in the shape it will resolve into rather than left blank.
      AsyncLoading<dynamic>() => const InsightBodySkeleton(),
      // A HealthKit failure is not worth an error state on a secondary card.
      _ => const SizedBox.shrink(),
    };
  }
}
