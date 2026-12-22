part of 'settings_screen.dart';

/// Dev-only: asks the Firebase backend to push a notification to this device — FCM to APNs to here, the whole path a real alert takes.
class _DevPushTile extends ConsumerStatefulWidget {
  const _DevPushTile();

  @override
  ConsumerState<_DevPushTile> createState() => _DevPushTileState();
}

class _DevPushTileState extends ConsumerState<_DevPushTile> {
  bool _sending = false;

  Future<void> _send() async {
    final AppLocalizations l10n = context.l10n;

    if (_sending) return;
    setState(() => _sending = true);
    try {
      await ref.read(alertRegistrationRepositoryProvider).sendTestPush();

      if (mounted) SDNotice(message: l10n.settingsDevPushSent).show(context);
    } catch (error, stackTrace) {
      // The reason is the whole point of the row — the console keeps the stack trace the snackbar has no room for.
      SDLogger.error(
        LogTagConstant.devPush,
        'Test push failed',
        error: error,
        stackTrace: stackTrace,
      );

      if (mounted) {
        SDNotice(
          message: l10n.settingsDevPushFailed('$error'),
          kind: SDNoticeKind.error,
        ).show(context);
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      icon: AppIconConstant.reminderActive,
      iconColor: context.palette.primary,
      title: context.l10n.settingsDevPush,
      trailing: _sending
          ? SizedBox(
              width: SDSpacingConstant.r20,
              height: SDSpacingConstant.r20,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
      onTap: _send,
    );
  }
}
