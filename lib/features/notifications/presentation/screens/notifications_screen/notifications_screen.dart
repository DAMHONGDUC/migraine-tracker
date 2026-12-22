import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/router/navigation_utils.dart';
import '../../../../../core/theme/app_icon_constant.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_text_style.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/widgets/app_colour_dot.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../l10n/gen/app_localizations.dart';
import '../../../../medications/providers.dart';
import '../../../domain/entities/app_notification.dart';
import '../../../domain/enums/notification_type.dart';
import '../../../providers.dart';

part 'notifications_screen_tile.dart';

/// Everything the app has told the user, split by what told it: medication reminders on one tab, pressure alerts on the other.
class NotificationsScreen extends HookConsumerWidget {
  const NotificationsScreen({super.key});

  /// An empty tab states no zero.
  static String _counted(String label, int count) =>
      count == 0 ? label : '$label $count';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ValueNotifier<NotificationType> selected = useState<NotificationType>(
      NotificationType.medicationReminder,
    );
    final List<AppNotification> reminders = ref.watch(
      notificationsOfTypeProvider(NotificationType.medicationReminder),
    );
    final List<AppNotification> alerts = ref.watch(
      notificationsOfTypeProvider(NotificationType.pressureAlert),
    );
    final List<AppNotification> shown =
        selected.value == NotificationType.medicationReminder
        ? reminders
        : alerts;
    final int unread = ref.watch(unreadNotificationCountProvider).value ?? 0;

    return SDScaffold(
      header: AppHeader(
        title: l10n.notificationsTitle,
        actions: <Widget>[if (unread > 0) _UnreadCount(unread: unread)],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
            child: SDSegmented<NotificationType>(
              selected: selected.value,
              onChanged: (NotificationType type) => selected.value = type,
              segments: <SDSegment<NotificationType>>[
                SDSegment<NotificationType>(
                  NotificationType.medicationReminder,
                  _counted(l10n.notificationsTabReminders, reminders.length),
                ),
                SDSegment<NotificationType>(
                  NotificationType.pressureAlert,
                  _counted(l10n.notificationsTabAlerts, alerts.length),
                ),
              ],
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? SDEmptyState(
                    icon: AppIconConstant.notifications,
                    title: selected.value == NotificationType.medicationReminder
                        ? l10n.notificationsEmptyReminders
                        : l10n.notificationsEmptyAlerts,
                    kind: SDEmptyKind.page,
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      AppPadding.horizontal,
                      AppPadding.listItemGap,
                      AppPadding.horizontal,
                      AppPadding.bottom(context),
                    ),
                    itemCount: shown.length,
                    separatorBuilder: (BuildContext context, int index) {
                      return SizedBox(height: AppPadding.listItemGap);
                    },
                    itemBuilder: (BuildContext context, int index) {
                      return _NotificationTile(notification: shown[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// How many are unread, at the end of the app bar.
class _UnreadCount extends StatelessWidget {
  const _UnreadCount({required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.notificationsA11yUnread(unread),
      child: ExcludeSemantics(
        child: Text(
          '$unread',
          style: AppTextStyle.titleMedium.copyWith(
            color: context.palette.danger,
          ),
        ),
      ),
    );
  }
}
