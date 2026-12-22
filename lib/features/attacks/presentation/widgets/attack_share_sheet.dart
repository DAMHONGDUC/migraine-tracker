import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_icon_constant.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../domain/entities/attack.dart';
import '../../providers.dart';
import 'attack_share_card.dart';

/// Previews the card, then hands it to the system share sheet.
class AttackShareSheet extends ConsumerStatefulWidget {
  const AttackShareSheet({required this.attack, super.key});

  final Attack attack;

  static Future<void> show(BuildContext context, Attack attack) =>
      showSDSheet<void>(context, sheet: AttackShareSheet(attack: attack));

  @override
  ConsumerState<AttackShareSheet> createState() => _AttackShareSheetState();
}

class _AttackShareSheetState extends ConsumerState<AttackShareSheet> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    setState(() => _sharing = true);

    final bool shared = await ref
        .read(attackShareControllerProvider)
        .share(boundaryKey: _boundaryKey, attackId: widget.attack.id);

    if (!mounted) return;

    setState(() => _sharing = false);
    if (shared) {
      Navigator.of(context).pop();
    } else {
      SDNotice(
        message: context.l10n.attackShareFailed,
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppSheet(
      title: l10n.attackShareTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          RepaintBoundary(
            key: _boundaryKey,
            child: AttackShareCard(attack: widget.attack),
          ),
          SizedBox(height: SDSpacingConstant.h12),
          Text(
            l10n.attackSharePrivacy,
            textAlign: TextAlign.center,
            style: AppTextStyle.labelSmall.secondary,
          ),
          SizedBox(height: SDSpacingConstant.h16),
          SDButton(
            // Disabled rather than spinning: the capture is a frame or two, and a spinner that flashes for 30ms reads as a glitch.
            label: l10n.attackShareAction,
            icon: AppIconConstant.share,
            onPressed: _sharing ? null : _share,
          ),
        ],
      ),
    );
  }
}
