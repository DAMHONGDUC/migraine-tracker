import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_text_style.dart';
import '../theme/app_theme_context.dart';

/// One thing the app gives: a glyph, its name and, where there is room, a line about it.
class AppBenefitRow extends StatelessWidget {
  const AppBenefitRow({
    required this.icon,
    required this.title,
    this.body,
    this.trailing,
    this.compact = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget? trailing;

  /// Tighter, for a list that shares its screen with a price.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: compact ? SDSpacingConstant.h8 : SDSpacingConstant.h16,
      ),
      child: Row(
        // Two lines hang from the top, so the glyph stands beside the title, not the block.
        crossAxisAlignment: body == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: <Widget>[
          SDIcon(
            icon,
            size: compact ? SDIconSize.medium : SDIconSize.large,
            color: context.palette.primary,
          ),
          SizedBox(
            width: compact ? SDSpacingConstant.w12 : SDSpacingConstant.w16,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(title, style: AppTextStyle.titleMedium),
                    ),
                    if (trailing case final Widget end) ...<Widget>[
                      SizedBox(width: SDSpacingConstant.w8),
                      end,
                    ],
                  ],
                ),
                if (body case final String text) ...<Widget>[
                  SizedBox(height: SDSpacingConstant.h4),
                  Text(text, style: AppTextStyle.bodyMedium.secondary),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
