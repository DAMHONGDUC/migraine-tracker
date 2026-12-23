import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../theme/app_text_style.dart';

/// A chart inside a card: its name, then the plot. A screen reader hears [summary] and none of the axis numbers.
class AppChart extends StatelessWidget {
  const AppChart({
    required this.summary,
    required this.child,
    this.title,
    this.height,
    super.key,
  });

  /// Null where the card's own heading already names it.
  final String? title;
  final String summary;

  /// The plot's height; null for one made of rows, which size themselves.
  final double? height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: summary,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (title case final String name) ...<Widget>[
              Text(name, style: AppTextStyle.titleSmall),
              SizedBox(height: SDSpacingConstant.h12),
            ],
            SizedBox(height: height, child: child),
          ],
        ),
      ),
    );
  }
}
