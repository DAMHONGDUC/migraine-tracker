import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_feature_list.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../l10n/gen/app_localizations.dart';

/// What the app actually does, split into what stays free and what Premium adds.
class OnboardingFeaturesSheet extends StatelessWidget {
  const OnboardingFeaturesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return AppSheet(
      title: l10n.appFeaturesTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.appFeaturesBody, style: AppTextStyle.bodyLarge.secondary),
          SizedBox(height: SDSpacingConstant.h24),
          const AppFeatureList(),
        ],
      ),
    );
  }
}

/// Sheets expose their opener as `.show(context)`, never a top-level `showX` (CLAUDE.md § Code style).
extension OnboardingFeaturesSheetExt on OnboardingFeaturesSheet {
  Future<void> show(BuildContext context) =>
      showSDSheet<void>(context, sheet: this);
}
