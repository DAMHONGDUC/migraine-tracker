import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// The app bar for the few screens whose title is not a line of text: a search field, a title that changes under it.
///
/// Same height and edges as [SDHeaderBar], so moving between the two moves nothing.
class AppSlotHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppSlotHeader({
    required this.title,
    this.leading,
    this.trailing,
    this.bottom,
    super.key,
  });

  final Widget title;
  final Widget? leading;
  final Widget? trailing;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      SDHeaderBar(title: '', bottom: bottom).preferredSize;

  @override
  Widget build(BuildContext context) {
    final PreferredSizeWidget? under = bottom;

    return SafeArea(
      bottom: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(
              SDSpacingConstant.w16,
              SDSpacingConstant.h12,
              SDSpacingConstant.w16,
              0,
            ),
            child: SizedBox(
              height: SDSpacingConstant.h56,
              child: Row(
                spacing: SDSpacingConstant.w8,
                children: <Widget>[
                  ?leading,
                  Expanded(child: title),
                  ?trailing,
                ],
              ),
            ),
          ),
          if (under != null)
            SizedBox(height: under.preferredSize.height, child: under),
        ],
      ),
    );
  }
}
