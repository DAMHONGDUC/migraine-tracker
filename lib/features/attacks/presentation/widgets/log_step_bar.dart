import 'package:material_ui/material_ui.dart';
import 'package:step_progress/step_progress.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../controllers/log_controller.dart' show LogStep;

/// The flow's progress as a floating bottom bar.
class LogStepBar extends StatelessWidget {
  const LogStepBar({required this.step, super.key});

  final LogStep step;

  @override
  Widget build(BuildContext context) {
    final currentStep = switch (step) {
      LogStep.location => 1,
      LogStep.medication => 2,
      LogStep.exertion => 3,
      _ => 0,
    };
    final content = SizedBox(
      // Same height as the shell's nav pill, so the two bars line up.
      height: SDDimension.navHeight,
      child: _StepProgress(currentStep: currentStep),
    );

    if (!context.sdLook.glass) {
      return Material(
        color: AppColors.surface,
        child: SafeArea(top: false, child: content),
      );
    }

    // A floating pill where the tab bar floats; the inset under it is taken once, here.
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: SDSpacingConstant.w16),
        child: SDGlass(
          borderRadius: BorderRadius.circular(SDDimension.navHeight / 2),
          child: content,
        ),
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final scheme = context.palette;
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: SDSpacingConstant.w16)
          .copyWith(top: SDSpacingConstant.h2),
      child: Center(
        child: StepProgress(
          totalSteps: 4,
          currentStep: currentStep,
          stepNodeSize: SDSpacingConstant.r20,
          nodeTitles: [
            l10n.stepIntensity,
            l10n.stepLocation,
            l10n.stepMedication,
            l10n.stepExertion,
          ],
          visibilityOptions: StepProgressVisibilityOptions.nodeThenLine,
          theme: StepProgressThemeData(
            activeForegroundColor: scheme.primary,
            defaultForegroundColor: context.palette.segment,
            stepAnimationDuration: const Duration(milliseconds: 200),
            nodeLabelAlignment: StepLabelAlignment.bottom,
            nodeLabelStyle: StepLabelStyle(
              maxWidth: 64,
              activeColor: scheme.primary,
              defualtColor: AppColors.textSecondary,
              titleStyle: AppTextStyle.labelTiny,
              titleMaxLines: 1,
            ),
            stepLineStyle: StepLineStyle(
              lineThickness: 3,
              activeColor: scheme.primary,
              foregroundColor: context.palette.segment,
              borderRadius: const Radius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}
