part of 'settings_screen.dart';

/// Dev-only: throw every record away and stay where you are, so the app redraws with the empty states a first launch shows.
///
/// [_DevResetTile] next to it does this *and* replays onboarding; this one is how an empty screen gets looked at without a fresh install.
class _DevDeleteDataTile extends ConsumerStatefulWidget {
  const _DevDeleteDataTile();

  @override
  ConsumerState<_DevDeleteDataTile> createState() => _DevDeleteDataTileState();
}

class _DevDeleteDataTileState extends ConsumerState<_DevDeleteDataTile> {
  bool _running = false;

  Future<void> _deleteAll() async {
    final AppLocalizations l10n = context.l10n;

    if (_running) return;

    final bool confirmed = await SDConfirmDialog(
      title: l10n.settingsDevDeleteDataConfirmTitle,
      body: l10n.settingsDevDeleteDataConfirmBody,
      confirmLabel: l10n.settingsDevDeleteDataConfirmAction,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (!confirmed || !mounted) return;

    setState(() => _running = true);
    try {
      await ref.read(settingsControllerProvider).deleteAllData();
      if (mounted) {
        SDNotice(message: l10n.settingsDevDeleteDataDone).show(context);
      }
    } catch (_) {
      if (mounted) {
        SDNotice(
          message: l10n.settingsDevDeleteDataFailed,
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
      icon: AppIconConstant.deleteForever,
      titleColor: context.palette.danger,
      title: l10n.settingsDevDeleteData,
      trailing: _running
          ? SizedBox(
              width: SDSpacingConstant.r20,
              height: SDSpacingConstant.r20,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
      onTap: _deleteAll,
    );
  }
}
