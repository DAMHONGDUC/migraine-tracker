import 'package:material_ui/material_ui.dart';

import '../theme/app_padding.dart';

/// Content over the buttons a screen is for.
///
/// Off [pinned], both scroll together and the buttons still rest at the bottom of a short screen.
/// Pinned, only the content scrolls: for content that grows without end.
class AppActionView extends StatelessWidget {
  const AppActionView({
    required this.content,
    required this.actions,
    this.pinned = false,
    this.contentPadding,
    super.key,
  });

  final Widget content;
  final List<Widget> actions;
  final bool pinned;

  /// The gutter unless given: rows that pad themselves pass zero.
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets gutter = EdgeInsets.symmetric(
      horizontal: AppPadding.horizontal,
    );
    final Widget body = Padding(
      padding: contentPadding ?? gutter,
      child: content,
    );
    final Widget buttons = Padding(
      padding: gutter.copyWith(
        top: AppPadding.pinnedActionsGap,
        bottom: AppPadding.bottom(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppPadding.stackedActionsGap,
        children: actions,
      ),
    );

    if (pinned) {
      return Column(
        children: <Widget>[
          Expanded(child: SingleChildScrollView(child: body)),
          buttons,
        ],
      );
    }

    return LayoutBuilder(
      builder: (BuildContext _, BoxConstraints constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[body, buttons],
            ),
          ),
        );
      },
    );
  }
}
