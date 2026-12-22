import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../extensions/context_extensions.dart';
import 'app_sheet.dart';

/// Every filter axis of a list in one sheet, one `AppFilterSection` each,
/// separated by a divider.
///
/// Look only: the caller holds the draft, rebuilds [sections] as it moves, and
/// commits it from [onApply] — a highlight moved here narrows nothing until
/// then (`AppSheet`'s commit rule). Shared by History and the
/// medications tab so the two sheets cannot drift apart.
class AllFiltersSheet extends StatelessWidget {
  const AllFiltersSheet({
    required this.sections,
    required this.onApply,
    required this.onClear,
    super.key,
  });

  final List<Widget> sections;

  final VoidCallback onApply;

  /// Puts every axis of the draft back to "all", in the sheet. Null while the
  /// draft already is, which disables Reset rather than hiding it.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final double gap = SDSpacingConstant.h16;

    return AppSheet(
      title: context.l10n.filtersSheetTitle,
      // No confirmLabel: Apply shares the pinned footer with Reset, halves of one row — outlined resets, primary commits (owner's rule).
      footer: Row(
        children: <Widget>[
          Expanded(
            child: SDButton(
              label: context.l10n.filtersReset,
              variant: SDButtonVariant.secondary,
              onPressed: onClear,
            ),
          ),
          SizedBox(width: SDSpacingConstant.w12),
          Expanded(
            child: SDButton(
              label: context.l10n.filtersApply,
              onPressed: onApply,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < sections.length; i++) ...<Widget>[
            if (i > 0) ...<Widget>[
              SizedBox(height: gap),
              const SDDivider(),
              SizedBox(height: gap),
            ],
            sections[i],
          ],
        ],
      ),
    );
  }
}
