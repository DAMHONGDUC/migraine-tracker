import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/log_flow_constant.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_text_style.dart';
import '../../../../../core/widgets/app_fitted_text.dart';
import '../../../../../core/widgets/app_slot_header.dart';
import '../../../domain/enums/exertion_level.dart';
import '../../../domain/enums/head_region.dart';
import '../../../providers.dart';
import '../../controllers/log_controller.dart' show LogStep;
import '../../widgets/attack_start_sheet.dart';
import '../../widgets/exertion_step.dart';
import '../../widgets/intensity_step.dart';
import '../../widgets/location_clear_button.dart';
import '../../widgets/location_step.dart';
import '../../widgets/log_step_bar.dart';
import '../../widgets/medication_step.dart';
import '../../widgets/saved_step.dart';

/// The sacred flow: intensity → head location → medication → saved, with a skippable exertion step before the save.
class LogScreen extends ConsumerWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(logControllerProvider);
    final controller = ref.read(logControllerProvider.notifier);
    final showNext =
        state.step == LogStep.location ||
        state.step == LogStep.medication ||
        state.step == LogStep.exertion;
    // Medication and exertion arrive pre-selected, so Next is armed on arrival; location is the only step that waits for a pick.
    final canAdvance = state.hasDraft;

    final question = switch (state.step) {
      LogStep.intensity => l10n.logIntensityTitle,
      LogStep.location => l10n.logLocationTitle,
      LogStep.medication => l10n.logMedicationTitle,
      LogStep.exertion => l10n.logExertionTitle,
      LogStep.saved => null,
    };

    void closeFlow() {
      controller.reset();
      context.pop();
    }

    // - Body clears the floating step bar while it shows. - Else just the home indicator + a gap, once saved.
    final bottomInset = question != null
        ? AppPadding.stepBar(context)
        : AppPadding.bottom(context);
    // Medication step scrolls its grid behind the step bar (like the tab flows); the grid applies [bottomInset] as its own scroll padding.
    final isMedication = state.step == LogStep.medication;
    final regions = state.step == LogStep.location
        ? (state.draft as List<HeadRegion>?) ?? const <HeadRegion>[]
        : const <HeadRegion>[];

    return SDScaffold(
      // The question IS the title: a headline in the body under a bar saying "Log" spent the top of every step twice.
      header: AppSlotHeader(
        // The first step's button cancels the whole flow; once saved, Done is the way out.
        leading: state.step == LogStep.saved
            ? null
            : SDRoundButton(
                icon: SDGlyph.back,
                label: MaterialLocalizations.of(context).backButtonTooltip,
                onTap: state.step == LogStep.intensity
                    ? closeFlow
                    : controller.back,
              ),
        // Sized against every step's question, so the title does not change size from step to step.
        title: AppFittedText(
          question ?? l10n.logTitle,
          style: AppTextStyle.titleMedium,
          peers: <String>[
            l10n.logTitle,
            l10n.logIntensityTitle,
            l10n.logLocationTitle,
            l10n.logMedicationTitle,
            l10n.logExertionTitle,
          ],
        ),
        // Next holds its slot on every step, shown or not: a wider title box would size the question larger there.
        trailing: Visibility(
          visible: showNext,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: SDButton(
            label: l10n.logNext,
            size: SDButtonSize.small,
            onPressed: canAdvance ? () => controller.confirmStep() : null,
          ),
        ),
      ),
      bottom: question != null ? LogStepBar(step: state.step) : null,
      extendBody: true,
      body: Padding(
        padding: EdgeInsets.only(bottom: isMedication ? 0 : bottomInset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: LogFlowConstant.stepTransition,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final offset = Tween<Offset>(
                    begin: const Offset(0.06, 0),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: offset, child: child),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey(state.step),
                  child: switch (state.step) {
                    LogStep.intensity => IntensityStep(
                      onSelected: controller.selectIntensity,
                    ),
                    LogStep.location => LocationStep(
                      selected: regions,
                      onChanged: controller.updateDraft,
                      // The head loads once the slide in has finished.
                      headLoadAfter: LogFlowConstant.stepTransition,
                    ),
                    LogStep.medication => MedicationStep(
                      hasSelection: state.hasDraft,
                      selectedName: state.draft as String?,
                      onSelected: controller.updateDraft,
                      scrollBottomInset: bottomInset,
                    ),
                    LogStep.exertion => ExertionStep(
                      selected: state.draft as ExertionLevel?,
                      onSelected: controller.updateDraft,
                    ),
                    LogStep.saved => SavedStep(
                      attackId: state.savedId!,
                      startedAt: state.startedAt ?? DateTime.now().toUtc(),
                      onDone: closeFlow,
                    ),
                  },
                ),
              ),
            ),
            // One slot under the content, one button per step — the first step asks WHEN, every step after it offers the way out.
            if (state.step == LogStep.intensity)
              Padding(
                padding: EdgeInsets.only(top: SDSpacingConstant.h8),
                child: SDButton(
                  label: state.startedAt == null
                      ? l10n.logStartEarlier
                      : l10n.logStartedAt(
                          DateFormat.MMMd(l10n.localeName)
                              .add_jm()
                              .format(state.startedAt!.toLocal()),
                        ),
                  variant: SDButtonVariant.secondary,
                  onPressed: () async {
                    final ({DateTime startedAt})? picked =
                        await AttackStartSheet(
                          startedAt: state.startedAt ?? DateTime.now().toUtc(),
                        ).show(context);

                    if (picked != null) {
                      controller.setStartedAt(picked.startedAt);
                    }
                  },
                ),
              )
            // The way out for the attack that is too bad to finish answering. Under the content rather than in the app bar: the bar already carries Next, and this one belongs where the thumb is.
            // The location step pairs it with Deselect all: two text actions
            // on one line, each centred in its half, so neither outranks Next.
            else if (state.step == LogStep.location)
              Padding(
                padding: EdgeInsets.only(top: SDSpacingConstant.h8),
                child: Row(
                  children: [
                    Expanded(
                      child: LocationClearButton(
                        selected: regions,
                        onChanged: controller.updateDraft,
                      ),
                    ),
                    Expanded(
                      child: SDButton(
                        label: l10n.logSaveNow,
                        variant: SDButtonVariant.secondary,
                        onPressed: () => controller.saveNow(),
                      ),
                    ),
                  ],
                ),
              )
            else if (question != null)
              Padding(
                padding: EdgeInsets.only(top: SDSpacingConstant.h8),
                child: SDButton(
                  label: l10n.logSaveNow,
                  variant: SDButtonVariant.secondary,
                  onPressed: () => controller.saveNow(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
