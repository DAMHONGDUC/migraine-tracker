import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/constants/log_flow_constant.dart';
import '../../../../core/extensions/aura_label.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../domain/enums/aura_type.dart';

/// Records which auras an attack came with.
class AuraPickerSheet extends StatefulWidget {
  const AuraPickerSheet({required this.selected, super.key});

  final List<AuraType>? selected;

  @override
  State<AuraPickerSheet> createState() => _AuraPickerSheetState();
}

class _AuraPickerSheetState extends State<AuraPickerSheet> {
  late final Set<AuraType> _picked = <AuraType>{...?widget.selected};

  void _toggle(AuraType type) => setState(() {
    if (!_picked.remove(type)) _picked.add(type);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppSheet(
      title: l10n.auraSheetTitle,
      // Committing with nothing picked IS the "no aura" answer, so the button says so rather than being disabled.
      confirmLabel: _picked.isEmpty ? l10n.auraNone : l10n.commonUpdate,
      onConfirm: () =>
          Navigator.of(context).pop((aura: <AuraType>[..._picked])),
      // Only once there is something to take back — a "clear" on a field that was never set says nothing.
      footer: widget.selected == null
          ? null
          : SDButton(
              label: l10n.auraNotRecorded,
              variant: SDButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop((aura: null)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // The word means nothing to a good half of the people who get one.
          Text(l10n.auraSheetHint, style: AppTextStyle.bodySmall.secondary),
          SizedBox(height: SDSpacingConstant.h12),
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
            itemCount: AuraType.values.length,
            itemBuilder: (BuildContext context, int index) {
              final AuraType type = AuraType.values[index];

              return _AuraTile(
                type: type,
                selected: _picked.contains(type),
                onTap: () => _toggle(type),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AuraTile extends StatelessWidget {
  const _AuraTile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final AuraType type;
  final bool selected;
  final VoidCallback onTap;

  /// A glyph per kind, because colour is never the only signal and because "sensory" is a word people recognise faster as a picture.
  static const Map<AuraType, IconData> _icons = <AuraType, IconData>{
    AuraType.visual: AppIconConstant.auraVisual,
    AuraType.sensory: AppIconConstant.auraSensory,
    AuraType.speech: AppIconConstant.auraSpeech,
    AuraType.motor: AppIconConstant.auraMotor,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Color color = selected ? AppColors.primary : AppColors.textSecondary;

    return Semantics(
      container: true,
      selected: selected,
      child: SDPressableScale(
        label: type.label(l10n),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(horizontal: SDSpacingConstant.w12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(SDSpacingConstant.r12),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : AppColors.textSecondary.withValues(alpha: 0.2),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              SDIcon(_icons[type]!, size: SDIconSize.large, color: color),
              SizedBox(width: SDSpacingConstant.w8),
              Expanded(
                child: Text(
                  type.label(l10n),
                  style: AppTextStyle.bodySmall.copyWith(color: color),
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
extension AuraPickerSheetExt on AuraPickerSheet {
  Future<({List<AuraType>? aura})?> show(BuildContext context) =>
      showSDSheet<({List<AuraType>? aura})>(context, sheet: this);
}
