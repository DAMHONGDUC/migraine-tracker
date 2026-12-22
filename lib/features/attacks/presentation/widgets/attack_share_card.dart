import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/duration_label.dart';
import '../../../../core/extensions/head_region_label.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../../../core/widgets/app_colour_dot.dart';
import '../../domain/entities/attack.dart';

/// The picture that leaves the phone: what this attack was, in the fewest facts somebody who is not the patient can act on.
class AttackShareCard extends StatelessWidget {
  const AttackShareCard({required this.attack, super.key});

  final Attack attack;

  /// The card renders at a fixed logical width so the image is the same shape from a small phone and a tablet alike.
  static const double width = 340;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final DateTime startedAt = attack.startedAt.toLocal();
    final Duration? duration = attack.duration;

    return Container(
      width: width,
      padding: EdgeInsets.all(SDSpacingConstant.w20),
      color: context.palette.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            l10n.attackShareHeadline,
            style: AppTextStyle.labelSmall.secondary,
          ),
          SizedBox(height: SDSpacingConstant.h8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              AppColourDot(color: AppColors.intensity(attack.intensity)),
              SizedBox(width: SDSpacingConstant.w8),
              Text(
                '${attack.intensity}/10',
                style: AppTextStyle.displaySmall.w600,
              ),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h12),
          _CardRow(
            label: l10n.attackShareStarted,
            value: DateFormat.yMMMd(l10n.localeName).add_Hm().format(startedAt),
          ),
          if (duration != null)
            _CardRow(
              label: l10n.attackDetailDuration,
              value: duration.label(l10n),
            ),
          if (attack.regions.isNotEmpty)
            _CardRow(
              label: l10n.attackDetailLocation,
              value: attack.regions.label(l10n),
            ),
        ],
      ),
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: SDSpacingConstant.h4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Flex prevents long localized values from crushing their labels.
          Expanded(child: Text(label, style: AppTextStyle.bodySmall.secondary)),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTextStyle.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
