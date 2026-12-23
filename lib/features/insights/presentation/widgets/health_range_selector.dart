import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/enums/health_range.dart';

/// The D / W / M / 6M selector over a health chart.
class HealthRangeSelector extends StatelessWidget {
  const HealthRangeSelector({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final HealthRange selected;
  final ValueChanged<HealthRange> onSelected;

  static String label(AppLocalizations l10n, HealthRange range) =>
      switch (range) {
        HealthRange.day => l10n.healthRangeDay,
        HealthRange.week => l10n.healthRangeWeek,
        HealthRange.month => l10n.healthRangeMonth,
        HealthRange.halfYear => l10n.healthRangeHalfYear,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return SDSegmented<HealthRange>(
      segments: <SDSegment<HealthRange>>[
        for (final HealthRange range in HealthRange.values)
          SDSegment<HealthRange>(range, label(l10n, range)),
      ],
      selected: selected,
      onChanged: onSelected,
    );
  }
}
