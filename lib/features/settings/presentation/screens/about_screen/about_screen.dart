import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_text_style.dart';
import '../../../../../core/widgets/app_feature_list.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../l10n/gen/app_localizations.dart';
import '../../../../app_config/domain/entities/installed_app_version.dart';
import '../../../../app_config/providers.dart';
import '../../../domain/services/app_version_label.dart';

part 'about_screen_header.dart';

/// What the app is and everything it does, in one screen.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;

    return SDScaffold(
      header: AppHeader(title: l10n.aboutTitle),
      body: ListView(
        padding: AppPadding.screen(context),
        children: <Widget>[
          const _AboutHeader(),
          SizedBox(height: AppPadding.sectionGap),
          const AppFeatureList(),
          SizedBox(height: SDSpacingConstant.h8),
          // Hard rule 11: the app never promises diagnosis or treatment, and the screen that lists what it does is where that has to be said.
          Text(
            l10n.onboardingDisclaimer,
            style: AppTextStyle.bodySmall.secondary,
          ),
          SizedBox(height: AppPadding.sectionGap),
          Text(
            l10n.aboutHeadModelCredit,
            style: AppTextStyle.bodySmall.secondary,
          ),
        ],
      ),
    );
  }
}
