part of 'onboarding_screen.dart';

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      icon: AppIconConstant.storm,
      title: l10n.onboardingWelcomeTitle,
      body: l10n.onboardingWelcomeBody,
      footer: Container(
        padding: EdgeInsets.all(SDSpacingConstant.w16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(SDSpacingConstant.r12),
          border: Border.all(
            color: context.palette.line.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SDIcon(
              AppIconConstant.info,
              size: SDIconSize.large,
              color: context.palette.muted,
            ),
            SizedBox(width: SDSpacingConstant.w12),
            Expanded(
              child: Text(
                l10n.onboardingDisclaimer,
                style: AppTextStyle.bodySmall.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
