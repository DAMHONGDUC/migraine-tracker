import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../extensions/context_extensions.dart';

/// Prompts for a brand-new medication's name.
class MedicationNameDialog extends StatefulWidget {
  const MedicationNameDialog({super.key});

  @override
  State<MedicationNameDialog> createState() => _MedicationNameDialogState();
}

/// Presents the dialog and returns the trimmed name, or null when cancelled (see CLAUDE.md § Code style, "Bottom sheets and dialogs").
extension MedicationNameDialogExt on MedicationNameDialog {
  Future<String?> show(BuildContext context) =>
      showSDDialog<String>(context, dialog: this);
}

class _MedicationNameDialogState extends State<MedicationNameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String value) {
    final trimmed = value.trim();
    Navigator.of(context).pop(trimmed.isEmpty ? null : trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SDDialog(
      title: l10n.logAddMedication,
      content: SDTextField(
        controller: _controller,
        autofocus: true,
        hint: l10n.logMedicationNameHint,
        textInputAction: TextInputAction.done,
        onSubmitted: _submit,
        capitalize: true,
      ),
      actions: [
        SDButton(
          label: l10n.commonCancel,
          variant: SDButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        SDButton(
          label: l10n.commonAdd,
          onPressed: () => _submit(_controller.text),
        ),
      ],
    );
  }
}
