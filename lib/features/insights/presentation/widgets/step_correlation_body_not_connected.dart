part of 'step_correlation_body.dart';

/// No Apple Health, no analysis.
class _StepNotConnected extends StatelessWidget {
  const _StepNotConnected();

  @override
  Widget build(BuildContext context) {
    return SDEmptyState(
      icon: AppIconConstant.steps,
      title: context.l10n.insightsStepsNotConnected,
      kind: SDEmptyKind.section,
    );
  }
}
