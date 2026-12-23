import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/file_size_utils.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/extensions/doctor_report_strings_l10n.dart';
import '../../../../../core/extensions/export_kind_label.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_icon_constant.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_text_style.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/widgets/app_filter_strip.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_skeleton.dart';
import '../../../../../l10n/gen/app_localizations.dart';
import '../../../../insights/presentation/widgets/midas_row.dart';
import '../../../domain/entities/export_date_filter.dart';
import '../../../domain/entities/export_record.dart';
import '../../../domain/enums/export_action.dart';
import '../../../domain/enums/export_kind.dart';
import '../../../providers.dart';
import '../../controllers/export_controller.dart';
import '../../widgets/export_actions_sheet.dart';
import '../../widgets/export_date_filter_sheet.dart';
import '../../widgets/export_kind_sheet.dart';

part 'export_screen_date_filter_pill.dart';
part 'export_screen_empty_state.dart';
part 'export_screen_history.dart';
part 'export_screen_no_match_state.dart';
part 'export_screen_record_tile.dart';

/// Export data, and everything already exported.
class ExportScreen extends ConsumerWidget {
  const ExportScreen({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ExportKind? kind = await const ExportKindSheet().show(context);

    if (kind == null) return;

    // The doctor report is localized and l10n lives here, not in the controller.
    await ref
        .read(exportControllerProvider)
        .create(
          kind,
          reportStrings: kind == ExportKind.pdf
              ? l10n.doctorReportStrings(DateTime.now())
              : null,
        );
    if (context.mounted) SDNotice(message: l10n.exportCreated).show(context);
  }

  Future<void> _openActions(
    BuildContext context,
    WidgetRef ref,
    ExportRecord record,
  ) async {
    final l10n = context.l10n;
    final ExportController controller = ref.read(exportControllerProvider);
    final ExportAction? action = await ExportActionsSheet(record: record)
        .show(context);

    if (action == null || !context.mounted) return;

    // Delete is the one action that works on a missing file — clears a row whose file is gone.
    if (action != ExportAction.delete && !await controller.fileExists(record)) {
      if (context.mounted) {
        SDNotice(
          message: l10n.exportFileMissing,
          kind: SDNoticeKind.error,
        ).show(context);
      }
      return;
    }
    if (!context.mounted) return;

    switch (action) {
      case ExportAction.preview:
        await context.pushNamed<void>(
          AppRoutes.exportPreview.name,
          pathParameters: <String, String>{AppRoutes.exportIdParam: record.id},
        );
      case ExportAction.share:
        await controller.share(record);
      case ExportAction.saveToDevice:
        final bool saved = await controller.saveToDevice(record);
        // False means the user dismissed the picker — say nothing.
        if (saved && context.mounted) {
          SDNotice(message: l10n.exportSaved).show(context);
        }
      case ExportAction.delete:
        await _confirmDelete(context, controller, record);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ExportController controller,
    ExportRecord record,
  ) async {
    final l10n = context.l10n;
    final bool confirmed = await SDConfirmDialog(
      title: l10n.exportDeleteTitle,
      body: l10n.exportDeleteBody,
      confirmLabel: l10n.exportDeleteAction,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (!confirmed) return;

    await controller.delete(record);
    if (context.mounted) SDNotice(message: l10n.exportDeleted).show(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Nothing to filter until something has been exported.
    final bool hasAny =
        ref.watch(exportHistoryProvider).value?.isNotEmpty ?? false;

    return SDScaffold(
      header: AppHeader(
        title: l10n.exportTitle,
        actions: <Widget>[
          SDButton(
            label: l10n.exportNewAction,
            icon: AppIconConstant.share,
            onPressed: () => _create(context, ref),
          ),
        ],
        bottom: hasAny ? const AppFilterStrip(child: _DateFilterPill()) : null,
      ),
      // - pads itself to scroll behind the frosted bar and strip.
      body: ListView(
        padding: EdgeInsets.only(
          top: hasAny ? 0 : 0,
          bottom: AppPadding.bottom(context),
        ),
        children: <Widget>[
          // Above the history: the score is an input to the next report, not one of the files already made.
          const MidasRow(),
          SizedBox(height: AppPadding.sectionGap),
          _History(
            onRecordTap: (ExportRecord record) =>
                _openActions(context, ref, record),
          ),
        ],
      ),
    );
  }
}
