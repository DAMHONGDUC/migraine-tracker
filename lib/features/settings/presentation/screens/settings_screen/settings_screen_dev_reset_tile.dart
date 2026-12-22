part of 'settings_screen.dart';

/// Dev-only: throw every trace of use away and land back on onboarding, the way a first install does.
class _DevResetTile extends ConsumerStatefulWidget {
  const _DevResetTile();

  @override
  ConsumerState<_DevResetTile> createState() => _DevResetTileState();
}

class _DevResetTileState extends ConsumerState<_DevResetTile> {
  bool _running = false;

  Future<void> _reset() async {
    final AppLocalizations l10n = context.l10n;

    if (_running) return;

    final bool confirmed = await SDConfirmDialog(
      title: l10n.settingsDevResetConfirmTitle,
      body: l10n.settingsDevResetConfirmBody,
      confirmLabel: l10n.settingsDevResetConfirmAction,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (!confirmed || !mounted) return;

    setState(() => _running = true);
    try {
      await ref.read(settingsControllerProvider).resetToOnboarding();

      // The router only redirects to onboarding on a route change — send the user there directly.
      if (mounted) context.goNamed(AppRoutes.onboarding.name);
    } catch (_) {
      if (mounted) {
        SDNotice(
          message: l10n.settingsDevResetFailed,
          kind: SDNoticeKind.error,
        ).show(context);
      }
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return SettingsTile(
      icon: AppIconConstant.reset,
      titleColor: context.palette.danger,
      title: l10n.settingsDevReset,
      trailing: _running
          ? SizedBox(
              width: SDSpacingConstant.r20,
              height: SDSpacingConstant.r20,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
      onTap: _reset,
    );
  }
}
