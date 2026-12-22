part of 'login_screen.dart';

/// Hard rule 1: state this where the user decides, and keep it true.
class _PrivacyDisclosure extends StatelessWidget {
  const _PrivacyDisclosure();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(SDSpacingConstant.w16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(SDSpacingConstant.r12),
        border: Border.all(color: context.palette.line.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SDIcon(
            AppIconConstant.locked,
            size: SDIconSize.small,
            color: context.palette.muted,
          ),
          SizedBox(width: SDSpacingConstant.w12),
          Expanded(
            child: Text(
              context.l10n.loginPrivacyNote,
              style: AppTextStyle.bodySmall.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
