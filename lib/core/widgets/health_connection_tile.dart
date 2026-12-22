import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../features/health/domain/enums/health_data_kind.dart';
import '../../features/health/providers.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_text_style.dart';
import '../theme/app_theme_context.dart';

/// One Apple Health source's connect switch, at the top of the card that draws
/// what it reads — sleep on the sleep tab, steps on the activity one, the cycle
/// on the daily check-in.
///
/// It lives in `core/widgets/` because three features draw it now and none of
/// them may import another's `presentation/`.
///
/// **It used to be a Settings row** (owner's call to move it). A switch two
/// screens away from the empty chart it fills is a switch nobody connects: the
/// user is looking at the reading, so the control that turns it on belongs
/// where they are looking. Settings keeps only the row that leads here.
class HealthConnectionTile extends ConsumerWidget {
  const HealthConnectionTile({
    required this.kind,
    required this.icon,
    required this.title,
    super.key,
  });

  final HealthDataKind kind;
  final IconData icon;
  final String title;

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool value) async {
    try {
      final bool connected = await ref
          .read(healthControllerProvider.notifier)
          .setConnected(kind, value);

      if (!context.mounted || connected) return;

      SDNotice(
        message: context.l10n.healthConnectFailed,
        kind: SDNoticeKind.error,
      ).show(context);
    } catch (_) {
      // The controller already logged it; the user needs the outcome.
      if (context.mounted) {
        SDNotice(
          message: context.l10n.healthConnectFailed,
          kind: SDNoticeKind.error,
        ).show(context);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(healthAvailableProvider)) return const SizedBox.shrink();

    final bool connected = ref.watch(healthControllerProvider).of(kind);

    // Outlined, so the one control on a card of readings reads as a control.
    // Everything else here is something the app is telling the user; this is
    // the row they can act on, and a box is what separates the two without a
    // second colour or a second weight of type.
    return SDCard(
      outline: context.palette.outline,
      radius: SDSpacingConstant.r12,
      child: SwitchListTile(
        // Its own inset now: the card's gutter stops at the border, and content flush against a line reads as overflowing it.
        contentPadding: EdgeInsets.symmetric(horizontal: SDSpacingConstant.w12),
        secondary: SDIcon(icon, size: SDIconSize.large),
        title: Text(title, style: AppTextStyle.bodyLarge),
        value: connected,
        onChanged: (bool value) => _toggle(context, ref, value),
      ),
    );
  }
}
