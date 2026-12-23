part of 'settings_screen.dart';

/// Dev-only: proves a build reports to Crashlytics — a non-fatal sent now, or a native crash sent on the next launch.
///
/// Exists because a prod crash was seen on a device with nothing in the
/// console, and "does this build report at all" was a question with no tool.
class _DevCrashlyticsTile extends StatefulWidget {
  const _DevCrashlyticsTile();

  @override
  State<_DevCrashlyticsTile> createState() => _DevCrashlyticsTileState();
}

/// The two tests the dialog offers; Cancel is null.
enum _CrashlyticsTest { nonFatal, crash }

class _DevCrashlyticsTileState extends State<_DevCrashlyticsTile> {
  bool _running = false;

  Future<void> _open() async {
    final AppLocalizations l10n = context.l10n;

    if (_running) return;

    SDLogger.info(LogTagConstant.settings, 'Crashlytics test opened', {
      'ready': CrashReporter.isReady,
      'collectionEnabled': CrashReporter.isCollectionEnabled,
    });

    final _CrashlyticsTest? picked = await showSDDialog<_CrashlyticsTest>(
      context,
      dialog: Builder(
        builder: (BuildContext dialogContext) {
          return SDDialog(
            title: l10n.settingsDevCrashlytics,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  // The state first: a debug build starts with collection off, which is the first thing a "nothing arrived" asks.
                  '${CrashReporter.isCollectionEnabled ? l10n.settingsDevCrashlyticsCollectionOn : l10n.settingsDevCrashlyticsCollectionOff}\n\n'
                  '${l10n.settingsDevCrashlyticsBody}',
                  style: AppTextStyle.bodyMedium,
                ),
                SizedBox(height: SDSpacingConstant.h20),
                SDButton(
                  label: l10n.settingsDevCrashlyticsNonFatal,
                  variant: SDButtonVariant.secondary,
                  onPressed: () =>
                      Navigator.of(dialogContext)
                          .pop(_CrashlyticsTest.nonFatal),
                ),
                SizedBox(height: SDSpacingConstant.h8),
                SDButton(
                  label: l10n.settingsDevCrashlyticsCrash,
                  variant: SDButtonVariant.danger,
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(_CrashlyticsTest.crash),
                ),
                SizedBox(height: SDSpacingConstant.h8),
                SDButton(
                  label: l10n.commonCancel,
                  variant: SDButtonVariant.secondary,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ],
            ),
          );
        },
      ),
    );

    if (picked == null || !mounted) return;

    setState(() => _running = true);
    try {
      switch (picked) {
        case _CrashlyticsTest.nonFatal:
          SDLogger.info(LogTagConstant.settings, 'Crashlytics test non-fatal');
          await CrashReporter.sendTestError();
          SDLogger.info(LogTagConstant.settings, 'Crashlytics test sent');
          if (mounted) {
            SDNotice(
              message: l10n.settingsDevCrashlyticsSent,
              kind: SDNoticeKind.info,
            ).show(context);
          }
        case _CrashlyticsTest.crash:
          // Logged before, because nothing runs after.
          SDLogger.info(LogTagConstant.settings, 'Crashlytics test crash');
          await CrashReporter.crashForTest();
      }
    } catch (error, stackTrace) {
      SDLogger.error(
        LogTagConstant.settings,
        'Crashlytics test failed',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        SDNotice(
          message: l10n.settingsDevCrashlyticsFailed('$error'),
          kind: SDNoticeKind.error,
        ).show(context);
      }
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      icon: AppIconConstant.warning,
      iconColor: context.palette.primary,
      title: context.l10n.settingsDevCrashlytics,
      trailing: _running
          ? SizedBox(
              width: SDSpacingConstant.r20,
              height: SDSpacingConstant.r20,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
      onTap: _open,
    );
  }
}
