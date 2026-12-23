import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_padding.dart';
import '../theme/app_text_style.dart';
import '../theme/app_theme_context.dart';

/// A whole screen that stands in for the app: startup failed.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    required this.icon,
    required this.title,
    required this.message,
    this.detail,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;

  /// A second, quieter paragraph.
  final String? detail;

  static const int detailMaxLines = 6;

  @override
  Widget build(BuildContext context) {
    return SDScaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SDIcon(
                  icon,
                  size: SDIconSize.hero,
                  color: context.palette.danger,
                ),
                SizedBox(height: SDSpacingConstant.h16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.titleLarge,
                ),
                SizedBox(height: SDSpacingConstant.h8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.bodyMedium.secondary,
                ),
                if (detail case final String text) ...<Widget>[
                  SizedBox(height: SDSpacingConstant.h24),
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    maxLines: detailMaxLines,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.bodySmall.secondary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
