part of 'subscription_screen.dart';

/// The answer to "am I premium?", stated once, at the top.
class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.premium});

  final bool premium;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return SDCard(
      padding: EdgeInsets.all(SDSpacingConstant.w20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SDIcon(
                premium ? AppIconConstant.premium : AppIconConstant.locked,
                size: SDIconSize.large,
                color: premium ? context.palette.primary : null,
              ),
              SizedBox(width: SDSpacingConstant.w8),
              Expanded(
                child: Text(
                  premium ? l10n.accountPremiumActive : l10n.accountPremiumFree,
                  style: AppTextStyle.titleMedium.w600,
                ),
              ),
              if (premium) const PremiumBadge(),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h8),
          Text(
            premium
                ? l10n.accountPremiumActiveBody
                : l10n.accountPremiumFreeBody,
            style: AppTextStyle.bodyMedium.secondary,
          ),
        ],
      ),
    );
  }
}
