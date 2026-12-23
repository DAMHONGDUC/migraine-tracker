part of 'about_screen.dart';

/// Name, one line on what the app is for, and the build it is.
class _AboutHeader extends ConsumerWidget {
  const _AboutHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final InstalledAppVersion? version = ref
        .watch(installedAppVersionProvider)
        .value;

    return SDCard(
      padding: EdgeInsets.all(SDSpacingConstant.w16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.appTitle, style: AppTextStyle.titleLarge),
          SizedBox(height: SDSpacingConstant.h4),
          Text(l10n.aboutTagline, style: AppTextStyle.bodyMedium.secondary),
          SizedBox(height: SDSpacingConstant.h16),
          const SDDivider(),
          SizedBox(height: SDSpacingConstant.h16),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.aboutVersionLabel,
                  style: AppTextStyle.bodyMedium,
                ),
              ),
              Text(
                AppVersionLabel.build(version),
                style: AppTextStyle.bodyMedium.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
