part of 'onboarding_screen.dart';

class _ThresholdPage extends StatelessWidget {
  const _ThresholdPage({required this.l10n, required this.threshold});

  final AppLocalizations l10n;
  final ValueNotifier<double> threshold;

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      icon: AppIconConstant.pressure,
      title: l10n.onboardingThresholdTitle,
      body: l10n.onboardingThresholdBody,
      // - Same control as the attack detail's intensity dialog, same severity ramp. - A bigger drop is worth warning more, so it reads redder as it climbs.
      footer: ValueListenableBuilder<double>(
        valueListenable: threshold,
        builder: (BuildContext context, double value, _) {
          return SDSlider(
            label: l10n.alertsThresholdTitle,
            readout: l10n.onboardingThresholdValue(value.round()),
            value: value,
            min: AlertThresholdRange.min,
            max: AlertThresholdRange.max,
            divisions: AlertThresholdRange.divisions,
            tone: AppColors.intensity(value.round()),
            onChanged: (double v) => threshold.value = v,
          );
        },
      ),
    );
  }
}
