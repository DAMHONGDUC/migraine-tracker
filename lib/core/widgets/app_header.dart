import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// Top of every screen: the kit's bar, with a back button wherever there is something to go back to.
///
/// A tab screen starts its title at the edge; a pushed one centres it beside the button. The kit
/// adds the button that opens a closed tablet panel, so no screen asks for it.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    required this.title,
    this.subtitle,
    this.actions = const <Widget>[],
    this.bottom,
    super.key,
  });

  final String title;

  /// One quiet line under the title.
  final String? subtitle;
  final List<Widget> actions;

  /// What stays under the title while the body scrolls, such as an [AppFilterStrip].
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      SDHeaderBar(title: '', bottom: bottom).preferredSize;

  @override
  Widget build(BuildContext context) {
    final bool isPushed =
        ModalRoute.of(context)?.impliesAppBarDismissal ?? false;

    return SDHeaderBar(
      title: title,
      subtitle: subtitle,
      large: !isPushed,
      leadingLabel: MaterialLocalizations.of(context).backButtonTooltip,
      onLeading: isPushed ? () => Navigator.of(context).maybePop() : null,
      actions: actions,
      bottom: bottom,
    );
  }
}
