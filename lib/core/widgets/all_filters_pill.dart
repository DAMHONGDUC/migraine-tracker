import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_icon_constant.dart';
import '../theme/app_theme_context.dart';

/// The first pill of a filter strip: opens `AllFiltersSheet`, and says how
/// many axes are on — "Filters (2)" — highlighted while any is.
///
/// Its own glyph, so it is not read as one more axis among the chips after it.
class AllFiltersPill extends StatelessWidget {
  const AllFiltersPill({required this.count, required this.onTap, super.key});

  /// How many axes are narrowing the list.
  final int count;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String title = context.l10n.filtersSheetTitle;

    return SDChoiceChip(
      label: count == 0
          ? title
          : context.l10n.historyFilterWithCount(title, count),
      selected: count > 0,
      leading: SDIcon(
        AppIconConstant.filtersAll,
        size: SDIconSize.small,
        color: count > 0 ? context.palette.primary : context.palette.muted,
      ),
      onTap: onTap,
    );
  }
}
