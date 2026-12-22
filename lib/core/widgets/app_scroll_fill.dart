import 'package:material_ui/material_ui.dart';

/// One child filling the screen inside a scroll view, so an empty screen can still be pulled to refresh.
class AppScrollFill extends StatelessWidget {
  const AppScrollFill({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        SliverFillRemaining(hasScrollBody: false, child: child),
      ],
    );
  }
}
