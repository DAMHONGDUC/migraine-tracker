import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../extensions/context_extensions.dart';

/// One filter axis as a chip: its name while it rests, the picked value once there is one, and a sheet to pick from.
class AppFilterChip<T> extends StatelessWidget {
  const AppFilterChip({
    required this.label,
    required this.selected,
    required this.options,
    required this.optionLabelBuilder,
    required this.onSelected,
    required this.sheetTitle,
    this.active = false,
    super.key,
  });

  final String label;
  final T selected;
  final List<T> options;
  final String Function(T value) optionLabelBuilder;
  final ValueChanged<T> onSelected;
  final String sheetTitle;

  /// Marked while it narrows the list.
  final bool active;

  Future<void> _open(BuildContext context) async {
    final T? picked = await SDOptionSheet<T>(
      title: sheetTitle,
      selected: selected,
      options: <SDOption<T>>[
        for (final T option in options)
          SDOption<T>(option, optionLabelBuilder(option)),
      ],
    ).show(context, closeLabel: context.l10n.commonClose);

    if (picked != null) onSelected(picked);
  }

  @override
  Widget build(BuildContext context) {
    return SDChoiceChip(
      label: label,
      selected: active,
      opensSheet: true,
      onTap: () => _open(context),
    );
  }
}
