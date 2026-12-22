import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/constants/log_flow_constant.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/medication_effect_label.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../domain/enums/medication_effect.dart';

/// Records whether the medication taken for an attack helped.
class MedicationEffectSheet extends StatelessWidget {
  const MedicationEffectSheet({required this.selected, super.key});

  final MedicationEffect? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppSheet(
      title: l10n.medicationEffectSheetTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            // The sheet owns the scrolling.
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: LogFlowConstant.optionsPerRow,
              mainAxisSpacing: SDSpacingConstant.h8,
              crossAxisSpacing: SDSpacingConstant.w8,
              mainAxisExtent: SDSpacingConstant.h64,
            ),
            itemCount: MedicationEffect.values.length,
            itemBuilder: (BuildContext context, int index) {
              final MedicationEffect effect = MedicationEffect.values[index];

              return _EffectTile(
                effect: effect,
                selected: selected == effect,
                onTap: () => Navigator.of(context).pop((effect: effect)),
              );
            },
          ),
          SizedBox(height: SDSpacingConstant.h8),
          // Only once there is something to take back — a "clear" on a field that was never set says nothing.
          if (selected != null)
            SDButton(
              label: l10n.medicationEffectNotRecorded,
              variant: SDButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop((effect: null)),
            ),
        ],
      ),
    );
  }
}

class _EffectTile extends StatelessWidget {
  const _EffectTile({
    required this.effect,
    required this.selected,
    required this.onTap,
  });

  final MedicationEffect effect;
  final bool selected;
  final VoidCallback onTap;

  /// Uses distinct glyphs so color is never the only status signal.
  static const Map<MedicationEffect, IconData> _icons =
      <MedicationEffect, IconData>{
        MedicationEffect.helped: AppIconConstant.effectHelped,
        MedicationEffect.partly: AppIconConstant.effectPartly,
        MedicationEffect.didNotHelp: AppIconConstant.effectNone,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Color color = selected ? AppColors.primary : AppColors.textSecondary;

    return Semantics(
      container: true,
      selected: selected,
      child: SDPressableScale(
        label: effect.label(l10n),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(horizontal: SDSpacingConstant.w16),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.14)
                // A step above the sheet, or the tile disappears into it.
                : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(SDSpacingConstant.r16),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : AppColors.textSecondary.withValues(alpha: 0.2),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              SDIcon(_icons[effect]!, size: SDIconSize.large, color: color),
              SizedBox(width: SDSpacingConstant.w12),
              Expanded(
                child: Text(
                  effect.label(l10n),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.titleSmall.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sheets expose their opener as `.show(context)`, never a top-level `showX` (CLAUDE.md § Code style).
extension MedicationEffectSheetExt on MedicationEffectSheet {
  Future<({MedicationEffect? effect})?> show(BuildContext context) =>
      showSDSheet<({MedicationEffect? effect})>(context, sheet: this);
}
