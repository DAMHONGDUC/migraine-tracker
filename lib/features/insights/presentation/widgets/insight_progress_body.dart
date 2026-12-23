import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_theme_context.dart';

/// An insight that cannot be computed yet, shown as the road to it rather than a locked door.
class InsightProgressBody extends StatelessWidget {
  const InsightProgressBody({
    required this.icon,
    required this.message,
    required this.progress,
    required this.caption,
    super.key,
  });

  final IconData icon;

  /// What is still missing, already localized.
  final String message;

  /// How far along, clamped here so a caller that over-counts can't overflow the bar.
  final double progress;

  /// The counts behind the bar ("12 of 15"), already localized.
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            SDIcon(icon, size: SDIconSize.large, color: context.palette.muted),
            SizedBox(width: SDSpacingConstant.w8),
            Expanded(child: Text(message, style: AppTextStyle.bodyMedium)),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h12),
        LinearProgressIndicator(
          value: progress.clamp(0, 1),
          minHeight: SDSpacingConstant.h6,
          borderRadius: BorderRadius.circular(SDSpacingConstant.r3),
        ),
        SizedBox(height: SDSpacingConstant.h8),
        Text(caption, style: AppTextStyle.bodySmall.secondary),
      ],
    );
  }
}
