import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/extensions/medication_effectiveness_label.dart';
import '../../../../../core/permissions/app_permission.dart';
import '../../../../../core/theme/app_icon_constant.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_text_style.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../../core/widgets/app_action_view.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_time_picker_sheet.dart';
import '../../../../../l10n/gen/app_localizations.dart';
import '../../../../insights/domain/entities/medication_effectiveness_result.dart';
import '../../../../insights/providers.dart';
import '../../../domain/entities/medication.dart';
import '../../../domain/entities/medication_reminder.dart';
import '../../../domain/repositories/medication_reminder_repository.dart';
import '../../../providers.dart';

part 'medication_detail_screen_header.dart';
part 'medication_detail_screen_reminder_row.dart';
part 'medication_detail_screen_effectiveness.dart';
part 'medication_detail_screen_reminder_snack.dart';

/// One medication: when it was added, and every reminder set for it.
class MedicationDetailScreen extends ConsumerWidget {
  const MedicationDetailScreen({required this.medicationId, super.key});

  final String medicationId;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Medication medication,
  ) async {
    final AppLocalizations l10n = context.l10n;
    final bool confirmed = await SDConfirmDialog(
      title: l10n.medicationsDeleteTitle,
      body: l10n.medicationsDeleteBody,
      confirmLabel: l10n.settingsDeleteConfirmAction,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (!confirmed) return;

    await ref.read(medicationsControllerProvider).delete(medication.id);
    // Nothing left to look at — go back to the list rather than showing "deleted".
    if (context.mounted && context.canPop()) context.pop();
  }

  Future<void> _addReminder(
    BuildContext context,
    WidgetRef ref,
    Medication medication,
  ) async {
    final AppLocalizations l10n = context.l10n;

    // Ask up front; if permanently off, AppPermission shows the Settings sheet.
    final bool granted = await ref
        .read(appPermissionProvider)
        .ensure(context, AppPermissionType.notification);

    if (!granted || !context.mounted) return;

    // Default a few minutes ahead — "now" would land in the past and roll to tomorrow.
    final DateTime base = DateTime.now().add(const Duration(minutes: 5));
    final TimeOfDay? time = await AppTimePickerSheet(
      title: l10n.remindersAdd,
      initialTime: TimeOfDay(hour: base.hour, minute: base.minute),
    ).show(context);

    if (time == null || !context.mounted) return;

    final int minuteOfDay = time.hour * 60 + time.minute;

    await ref
        .read(remindersControllerProvider)
        .add(
          medicationId: medication.id,
          medicationName: medication.name,
          minuteOfDay: minuteOfDay,
          notificationTitle: l10n.reminderNotificationTitle,
          notificationBody: l10n.reminderNotificationBody('{name}'),
        );
    if (!context.mounted) return;
    _ReminderSnack.show(context, minuteOfDay);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final Medication? medication = ref.watch(
      medicationByIdProvider(medicationId),
    );

    // Deleted from under us (or a stale deep link): nothing to show.
    if (medication == null) {
      return SDScaffold(
        header: AppHeader(title: l10n.medicationsTitle),
        body: SDEmptyState(
          icon: AppIconConstant.medication,
          title: l10n.medicationDetailMissing,
          kind: SDEmptyKind.page,
        ),
      );
    }

    final List<MedicationReminderView> reminders = ref.watch(
      remindersForMedicationProvider(medication.id),
    );
    // Null while premium — there is no limit to draw.

    return SDScaffold(
      header: AppHeader(
        title: medication.name,
        actions: <Widget>[
          SDRoundButton(
            icon: AppIconConstant.delete,
            label: l10n.settingsDeleteConfirmAction,
            onTap: () => _delete(context, ref, medication),
            iconColor: context.palette.danger,
          ),
        ],
      ),
      body: AppActionView(
        pinned: true,
        // - Full-bleed: header/"no reminders" text and `AppSectionHeader` pad themselves.
        contentPadding: EdgeInsets.zero,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _Header(medication: medication),
            SizedBox(height: SDSpacingConstant.h24),
            AppSectionHeader(l10n.medicationDetailEffectiveness, first: true),
            _Effectiveness(medicationName: medication.name),
            SizedBox(height: SDSpacingConstant.h24),
            AppSectionHeader(l10n.medicationDetailReminders),
            if (reminders.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppPadding.horizontal,
                ),
                child: Text(
                  l10n.medicationDetailNoReminders,
                  style: AppTextStyle.bodyMedium.secondary,
                ),
              )
            else
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppPadding.horizontal,
                ),
                child: SDCard(
                  child: Column(
                    children: <Widget>[
                      // Between rows only — a rule above the first or below the last would draw a line on the card's own edge.
                      for (final (int index, MedicationReminderView view)
                          in reminders.indexed) ...<Widget>[
                        if (index > 0) const SDDivider(),
                        _ReminderRow(view: view),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
        actions: <Widget>[
          SDButton(
            label: l10n.remindersAdd,
            icon: AppIconConstant.reminderAdd,
            onPressed: () => _addReminder(context, ref, medication),
          ),
        ],
      ),
    );
  }
}
