part of 'export_screen.dart';

/// Shown when exports exist but none fall inside the picked date window.
class _NoMatchState extends StatelessWidget {
  const _NoMatchState();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppPadding.horizontal,
        vertical: SDSpacingConstant.h32,
      ),
      child: Column(
        children: <Widget>[
          SDIcon(
            AppIconConstant.noMatch,
            size: SDIconSize.hero,
            color: context.palette.muted,
          ),
          SizedBox(height: SDSpacingConstant.h12),
          Text(l10n.exportFilterNoMatchTitle, style: AppTextStyle.titleSmall),
          SizedBox(height: SDSpacingConstant.h8),
          Text(
            l10n.exportFilterNoMatchBody,
            textAlign: TextAlign.center,
            style: AppTextStyle.bodyMedium.secondary,
          ),
        ],
      ),
    );
  }
}
