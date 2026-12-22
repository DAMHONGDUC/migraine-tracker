part of 'sleep_correlation_body.dart';

/// No Apple Health, no analysis.
class _NotConnected extends StatelessWidget {
  const _NotConnected();

  @override
  Widget build(BuildContext context) {
    return SDEmptyState(
      icon: AppIconConstant.sleep,
      title: context.l10n.insightsSleepNotConnected,
      kind: SDEmptyKind.section,
    );
  }
}
