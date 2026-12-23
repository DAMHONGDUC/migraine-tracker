part of 'settings_screen.dart';

/// Dev-only: fires the in-app alert, so its look and its swipe can be checked
/// without provoking the thing that would normally raise one.
///
/// Every tap fires the next kind.
class _DevAlertTile extends StatefulWidget {
  const _DevAlertTile();

  /// In the order the row walks them.
  static const List<SDNoticeKind> kinds = <SDNoticeKind>[
    SDNoticeKind.success,
    SDNoticeKind.error,
    SDNoticeKind.info,
  ];

  @override
  State<_DevAlertTile> createState() => _DevAlertTileState();
}

class _DevAlertTileState extends State<_DevAlertTile> {
  /// Taps so far.
  int _fired = 0;

  void _fire() {
    final SDNoticeKind kind =
        _DevAlertTile.kinds[_fired % _DevAlertTile.kinds.length];

    SDLogger.action(
      LogTagConstant.devAlert,
      'Fire test alert',
      <String, Object>{'kind': kind.name, 'fired': _fired},
    );

    final String message = context.l10n.settingsDevAlertMessage;

    SDNotice(message: message, kind: kind).show(context);

    setState(() => _fired++);
  }

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      icon: AppIconConstant.info,
      iconColor: context.palette.primary,
      title: context.l10n.settingsDevAlert,
      onTap: _fire,
    );
  }
}
