import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/router/navigation_utils.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_padding.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/dashboard_chevron.dart';

/// One short row near the end of the dashboard, above Explore, offering premium to free users only.
class PremiumBanner extends ConsumerWidget {
  const PremiumBanner({super.key});

  /// Smaller than a banner's `SDRoundIcon` default (44), which is what buys most of the height back.
  static double get badgeSize => SDSpacingConstant.r36;

  /// Eight above and below the badge — the row is already 36 tall, so the card clears the 44 touch minimum without a banner's 16.
  static double get _verticalPadding => SDSpacingConstant.h8;

  /// The tint and the outline, at the strengths `PremiumCountdownBanner` wore before it was removed (owner's call: highlight it the way that one did).
  static const double _fillAlpha = 0.12;
  static const double _borderAlpha = 0.35;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SDCard(
      onTap: () => NavigationUtils.toPaywall(context, ref),
      color: AppColors.primary.withValues(alpha: _fillAlpha),
      outline: AppColors.primary.withValues(alpha: _borderAlpha),
      padding: EdgeInsets.symmetric(
        horizontal: AppPadding.horizontal,
        vertical: _verticalPadding,
      ),
      child: Row(
        children: <Widget>[
          const SDRoundIcon(
            AppIconConstant.premium,
            color: AppColors.primary,
            size: SDIconSize.medium,
          ),
          SizedBox(width: SDSpacingConstant.w12),
          Expanded(
            child: Text(
              context.l10n.dashboardPremiumBannerTitle,
              style: AppTextStyle.bodyLarge.w600,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: SDSpacingConstant.w8),
          const DashboardChevron(),
        ],
      ),
    );
  }
}
