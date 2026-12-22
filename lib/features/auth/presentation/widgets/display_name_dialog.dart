import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../l10n/gen/app_localizations.dart';

/// Asks for the account's display name, prefilled with [initial].
class DisplayNameDialog extends StatefulWidget {
  const DisplayNameDialog({this.initial, super.key});

  final String? initial;

  @override
  State<DisplayNameDialog> createState() => _DisplayNameDialogState();
}

extension DisplayNameDialogExt on DisplayNameDialog {
  Future<String?> show(BuildContext context) =>
      showSDDialog<String>(context, dialog: this);
}

class _DisplayNameDialogState extends State<DisplayNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String value) {
    final String trimmed = value.trim();

    Navigator.of(context).pop(trimmed.isEmpty ? null : trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return SDDialog(
      title: l10n.accountEditName,
      content: SDTextField(
        controller: _controller,
        autofocus: true,
        hint: l10n.accountNameHint,
        textInputAction: TextInputAction.done,
        onSubmitted: _submit,
        capitalize: true,
      ),
      actions: <Widget>[
        SDButton(
          label: l10n.commonCancel,
          variant: SDButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        SDButton(
          label: l10n.commonSave,
          onPressed: () => _submit(_controller.text),
        ),
      ],
    );
  }
}
