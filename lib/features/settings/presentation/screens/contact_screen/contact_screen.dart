import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/env/app_env.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_icon_constant.dart';
import '../../../../../core/theme/app_text_style.dart';
import '../../../../../core/widgets/app_action_view.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../l10n/gen/app_localizations.dart';
import '../../../../app_config/domain/entities/installed_app_version.dart';
import '../../../../app_config/providers.dart';
import '../../../domain/services/app_version_label.dart';
import '../../../providers.dart';

/// Where a user reaches a human: the support inbox, shown, and a one-tap way to open it. Pushed from Settings' About section.
class ContactScreen extends ConsumerWidget {
  const ContactScreen({super.key});

  Future<void> _emailSupport(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = context.l10n;
    final InstalledAppVersion? version = ref
        .read(installedAppVersionProvider)
        .value;

    try {
      final bool opened = await ref
          .read(contactControllerProvider)
          .emailSupport(
            subject: l10n.contactSupportEmailSubject,
            body: 'App version: ${AppVersionLabel.build(version)}',
          );

      if (!context.mounted || opened) return;
      SDNotice(
        message: l10n.contactSupportEmailFailed,
        kind: SDNoticeKind.error,
      ).show(context);
    } catch (_) {
      // The controller already logged it; the user needs the outcome.
      if (context.mounted) {
        SDNotice(
          message: l10n.contactSupportEmailFailed,
          kind: SDNoticeKind.error,
        ).show(context);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;

    return SDScaffold(
      header: AppHeader(title: l10n.contactScreenTitle),
      body: AppActionView(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.contactSupportIntro,
              style: AppTextStyle.bodyMedium.secondary,
            ),
            SizedBox(height: SDSpacingConstant.h16),
            SDCard(
              padding: EdgeInsets.all(SDSpacingConstant.w16),
              child: Row(
                children: <Widget>[
                  const SDIcon(AppIconConstant.email, size: SDIconSize.large),
                  SizedBox(width: SDSpacingConstant.w12),
                  Expanded(
                    child: Text(
                      AppEnv.supportEmail,
                      style: AppTextStyle.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          SDButton(
            label: l10n.contactSupportEmailButton,
            icon: AppIconConstant.email,
            onPressed: () => _emailSupport(context, ref),
          ),
        ],
      ),
    );
  }
}
