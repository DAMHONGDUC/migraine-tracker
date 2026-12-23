import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_style.dart';
import '../extensions/context_extensions.dart';
import '../permissions/app_permission_types.dart';
import '../theme/app_icon_constant.dart';
import '../theme/app_padding.dart';

/// Shown when a permission is permanently denied — explains why the feature needs it and offers a jump to the OS Settings (the only way to re-enable it).
class PermissionSettingsSheet extends StatelessWidget {
  const PermissionSettingsSheet({
    required this.type,
    required this.onOpenSettings,
    super.key,
  });

  final AppPermissionType type;
  final Future<void> Function() onOpenSettings;

  ({IconData icon, String title, String body}) _content(BuildContext context) {
    final l10n = context.l10n;
    return switch (type) {
      AppPermissionType.notification => (
        icon: AppIconConstant.notificationsOff,
        title: l10n.permissionNotificationTitle,
        body: l10n.permissionNotificationBody,
      ),
      AppPermissionType.location => (
        icon: AppIconConstant.locationOff,
        title: l10n.permissionLocationTitle,
        body: l10n.permissionLocationBody,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = _content(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppPadding.horizontal,
          SDSpacingConstant.h8,
          AppPadding.horizontal,
          SDSpacingConstant.h16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SDIcon(
              content.icon,
              size: SDIconSize.hero,
              color: AppColors.primary,
            ),
            SizedBox(height: SDSpacingConstant.h16),
            Text(
              content.title,
              textAlign: TextAlign.center,
              style: AppTextStyle.titleMedium,
            ),
            SizedBox(height: SDSpacingConstant.h8),
            Text(
              content.body,
              textAlign: TextAlign.center,
              style: AppTextStyle.bodyMedium.secondary,
            ),
            SizedBox(height: SDSpacingConstant.h24),
            SDButton(
              label: l10n.permissionOpenSettings,
              onPressed: () async {
                Navigator.of(context).pop();
                await onOpenSettings();
              },
            ),
            SizedBox(height: SDSpacingConstant.h8),
            SDButton(
              label: l10n.permissionNotNow,
              variant: SDButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Presents [PermissionSettingsSheet] as a bottom sheet.
extension PermissionSettingsSheetExt on PermissionSettingsSheet {
  Future<void> show(BuildContext context) =>
      showSDSheet<void>(context, sheet: this);
}
