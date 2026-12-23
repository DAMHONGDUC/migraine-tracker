import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/theme/app_text_style.dart';
import 'app_sheet.dart';

/// What one analysis card actually means, in the reader's own words.
///
/// **Every analysis card opens one** (owner's rule). A correlation states a
/// relationship in a sentence, and the sentence alone never says what was
/// compared against what, how the number was arrived at, or why the card is
/// still empty — so the card that cannot say it in place hands it to a sheet.
///
/// It carries no commit: there is nothing here to save, so the header's X is
/// the only way out and `AppSheet` draws no button.
class AnalysisInfoSheet extends StatelessWidget {
  const AnalysisInfoSheet({
    required this.title,
    required this.paragraphs,
    super.key,
  });

  /// Already localized: the card's own title, or the name of the analysis it
  /// explains where the card holds more than one — the pressure card's header
  /// says "Analysis" and its sheet says "Pressure correlation", because that
  /// is what the three paragraphs are about.
  final String title;

  /// Already localized, in reading order: what the card says, how it is worked
  /// out, and what it cannot claim.
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final String paragraph in paragraphs) ...<Widget>[
            Text(paragraph, style: AppTextStyle.bodyMedium),
            if (paragraph != paragraphs.last)
              SizedBox(height: SDSpacingConstant.h16),
          ],
        ],
      ),
    );
  }
}

/// Sheets expose their opener as `.show(context)`, never a top-level `showX` (CLAUDE.md § Code style).
extension AnalysisInfoSheetExt on AnalysisInfoSheet {
  Future<void> show(BuildContext context) =>
      showSDSheet<void>(context, sheet: this);
}
