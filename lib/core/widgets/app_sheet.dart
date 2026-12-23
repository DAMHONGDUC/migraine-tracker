import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_padding.dart';

/// The body of every bottom sheet: the kit's, with the app's words, a scrolling body and its button held under it.
///
/// **A sheet that records something commits from [confirmLabel]** (owner's rule): the last thing over the
/// safe area, never in a corner. Null means a tap on a row is the answer.
class AppSheet extends StatelessWidget {
  const AppSheet({
    required this.title,
    required this.child,
    this.confirmLabel,
    this.onConfirm,
    this.footer,
    this.scrollable = true,
    super.key,
  });

  final String title;
  final Widget child;
  final String? confirmLabel;

  /// Null disables the button; it never disappears, or everything under the thumb would move.
  final VoidCallback? onConfirm;

  /// An answer that neither commits nor leaves, such as "clear". It sits over the button.
  final Widget? footer;

  /// Off for a child that sizes and scrolls itself.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    return SDSheet(
      title: title,
      closeLabel: context.l10n.commonClose,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Flexible(
            child: scrollable ? SingleChildScrollView(child: child) : child,
          ),
          if (footer case final Widget answer) ...<Widget>[
            SizedBox(height: AppPadding.pinnedActionsGap),
            answer,
          ],
          if (confirmLabel case final String label) ...<Widget>[
            SizedBox(
              height: footer == null
                  ? AppPadding.pinnedActionsGap
                  : AppPadding.stackedActionsGap,
            ),
            SDButton(label: label, onPressed: onConfirm),
          ],
        ],
      ),
    );
  }
}
