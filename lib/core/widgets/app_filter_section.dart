import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_text_style.dart';

/// One filter axis inside a sheet: its name over chips that wrap, one of them on.
class AppFilterSection<T> extends StatelessWidget {
  const AppFilterSection({
    required this.title,
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
    super.key,
  });

  final String title;
  final List<T> options;
  final T selected;
  final String Function(T value) labelBuilder;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: AppTextStyle.titleSmall),
        SizedBox(height: SDSpacingConstant.h12),
        Wrap(
          spacing: SDSpacingConstant.w8,
          runSpacing: SDSpacingConstant.h8,
          children: <Widget>[
            for (final T option in options)
              SDChoiceChip(
                label: labelBuilder(option),
                selected: option == selected,
                onTap: () => onSelected(option),
              ),
          ],
        ),
      ],
    );
  }
}
