part of 'export_screen.dart';

/// Shown until the first export exists. Says what the list will hold rather than just "nothing here".
class _EmptyState extends StatelessWidget {
  const _EmptyState();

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
            AppIconConstant.inbox,
            size: SDIconSize.hero,
            color: context.palette.muted,
          ),
          SizedBox(height: SDSpacingConstant.h12),
          Text(l10n.exportEmptyTitle, style: AppTextStyle.titleSmall),
          SizedBox(height: SDSpacingConstant.h8),
          Text(
            l10n.exportEmptyBody,
            textAlign: TextAlign.center,
            style: AppTextStyle.bodyMedium.secondary,
          ),
        ],
      ),
    );
  }
}
