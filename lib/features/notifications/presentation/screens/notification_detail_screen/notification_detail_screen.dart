import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/router/navigation_utils.dart';
import '../../../../../core/theme/app_icon_constant.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_text_style.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/widgets/app_action_view.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../l10n/gen/app_localizations.dart';
import '../../../../medications/domain/entities/medication.dart';
import '../../../../medications/providers.dart';
import '../../../domain/entities/app_notification.dart';
import '../../../domain/enums/notification_type.dart';
import '../../../providers.dart';

part 'notification_detail_screen_body.dart';

/// One notification, in full: what it said, when, and the one place it leads.
class NotificationDetailScreen extends HookConsumerWidget {
  const NotificationDetailScreen({required this.notificationId, super.key});

  final String notificationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AppNotification? notification = ref.watch(
      notificationByIdProvider(notificationId),
    );

    // Once per mount: the row rebuilds the moment it is marked, and a second call would be a no-op anyway.
    useEffect(() {
      ref.read(notificationsControllerProvider).markRead(notificationId);
      return null;
    }, const <Object?>[]);

    // Wiped from under us, or a stale link: nothing to show.
    if (notification == null) {
      return SDScaffold(
        header: AppHeader(title: l10n.notificationsTitle),
        body: SDEmptyState(
          icon: AppIconConstant.notifications,
          title: l10n.notificationDetailMissing,
          kind: SDEmptyKind.page,
        ),
      );
    }

    return SDScaffold(
      header: AppHeader(title: l10n.notificationsTitle),
      body: _Body(notification: notification),
    );
  }
}
