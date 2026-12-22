import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/router/navigation_utils.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_text_style.dart';

/// The dashboard's hero call-to-action, opening the sacred 3-tap log flow (a pushed route).
///
/// **A row, not a centred label**: glyph, the action over the promise that
/// makes it cheap to tap ("3 taps · works offline"), then a chevron. The promise
/// is the one thing a first-time user does not know about this button, and a
/// centred single line had no room for it.
class DashboardLogButton extends ConsumerWidget {
  const DashboardLogButton({super.key});

  /// How strongly the glyph's disc darkens the lavender — enough to read as a
  /// well, not so much that it becomes a second button.
  static const double _discAlpha = 0.12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Semantics(
      container: true,
      child: SDPressableScale(
        label: l10n.dashboardLogButton,
        onTap: () => unawaited(NavigationUtils.toLog(context, ref)),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: SDSpacingConstant.w20,
            vertical: SDSpacingConstant.h16,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(SDSpacingConstant.r24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.28),
                blurRadius: SDSpacingConstant.r24,
                offset: Offset(0, SDSpacingConstant.h8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: SDSpacingConstant.r48,
                height: SDSpacingConstant.r48,
                decoration: BoxDecoration(
                  color: AppColors.onPrimary.withValues(alpha: _discAlpha),
                  shape: BoxShape.circle,
                ),
                child: const SDIcon(
                  AppIconConstant.add,
                  size: SDIconSize.large,
                  color: AppColors.onPrimary,
                ),
              ),
              SizedBox(width: SDSpacingConstant.w16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.dashboardLogButton,
                      style: AppTextStyle.titleLarge.w600.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                    SizedBox(height: SDSpacingConstant.h2),
                    Text(
                      l10n.dashboardLogButtonHint,
                      style: AppTextStyle.bodySmall.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: SDSpacingConstant.w8),
              const SDIcon(
                AppIconConstant.disclosure,
                color: AppColors.onPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
