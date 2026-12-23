import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_padding.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../domain/enums/exertion_level.dart';
import 'exertion_level_picker.dart';

/// Fourth step: how hard the user was moving around the attack.
class ExertionStep extends StatelessWidget {
  const ExertionStep({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final ExertionLevel? selected;
  final ValueChanged<ExertionLevel> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ExertionLevelPicker(selected: selected, onSelected: onSelected),
          SizedBox(height: SDSpacingConstant.h16),
          Text(
            context.l10n.logExertionOptional,
            textAlign: TextAlign.center,
            style: AppTextStyle.bodySmall.secondary,
          ),
        ],
      ),
    );
  }
}
