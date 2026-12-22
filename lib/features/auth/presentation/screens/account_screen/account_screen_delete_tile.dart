part of 'account_screen.dart';

/// Deletes the account and everything in it (App Store 5.1.1(v)).
///
/// A row among the other rows, not a button in the action bar: the way out of
/// an account is taken once and hunted for deliberately, so it earns a line of
/// the list rather than permanent residence under the thumb, where it sat next
/// to Sign Out and the two read as a pair of equals.
class _DeleteAccountTile extends ConsumerWidget {
  const _DeleteAccountTile({
    required this.deleting,
    required this.onDeletingChanged,
  });

  /// The screen's flag, not this row's: it also raises [_BusyOverlay].
  final bool deleting;
  final ValueChanged<bool> onDeletingChanged;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = context.l10n;

    if (deleting) return;

    final bool confirmed = await SDConfirmDialog(
      title: l10n.accountDeleteConfirmTitle,
      body: l10n.accountDeleteConfirmBody,
      confirmLabel: l10n.accountDeleteConfirmAction,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (!confirmed || !context.mounted) return;

    onDeletingChanged(true);
    try {
      await ref.read(accountControllerProvider).deleteAccount();

      // This screen assumes an account; without one it would sit empty.
      if (context.mounted) {
        context.pop();
        SDNotice(message: l10n.accountDeleteDone).show(context);
      }
    } on AuthException catch (e) {
      // Backing out of the Apple re-authorisation sheet is a change of mind, not a failure.
      if (e.error != AuthError.cancelled && context.mounted) {
        SDNotice(
          message: l10n.accountDeleteFailed,
          kind: SDNoticeKind.error,
        ).show(context);
      }
    } catch (_) {
      // The account survives a failure, so retrying is the right advice.
      if (context.mounted) {
        SDNotice(
          message: l10n.accountDeleteFailed,
          kind: SDNoticeKind.error,
        ).show(context);
      }
    } finally {
      // The screen outlives this row's rebuild either way: on success it has
      // popped and the flag goes with it, on failure the overlay has to lift.
      if (context.mounted) onDeletingChanged(false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;

    // Red on the whole row, like Settings' destructive rows: the tint is the
    // warning, and the dialog behind the tap is what actually confirms it.
    return SettingsTile(
      icon: AppIconConstant.deleteForever,
      titleColor: context.palette.danger,
      title: deleting ? l10n.commonDeleting : l10n.accountDelete,
      trailing: deleting
          ? SizedBox.square(
              dimension: SDSpacingConstant.r20,
              child: CircularProgressIndicator(
                strokeWidth: SDSpacingConstant.w2,
                color: context.palette.danger,
              ),
            )
          : null,
      onTap: deleting ? null : () => _delete(context, ref),
    );
  }
}

/// The screen, out of reach, while the server works.
///
/// A scrim with a spinner card over it, like a dialog, rather than a disabled row: deleting an account is a
/// Cloud Function round trip, and signing out pushes what the device still
/// owes before it wipes the device's copy. Every control still live during
/// either — Sign Out, edit name, the back arrow — acts on an account that may
/// be gone, or on data that is about to be.
class _BusyOverlay extends StatelessWidget {
  const _BusyOverlay({this.message});

  /// Shown under the spinner when the wait needs a name. Null for the delete, where the row that started it already says "Deleting…".
  final String? message;

  /// Big enough to read as the screen's own wait, not a row's.
  static double get spinnerSize => SDSpacingConstant.r28;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: <Widget>[
          // The same barrier a dialog puts up, and for the same reason: it swallows the taps.
          const ModalBarrier(color: Colors.black54, dismissible: false),
          // A card of its own, like a dialog: it sits outside the scaffold, so this Material is also what gives the text its theme — without it Flutter draws the yellow "no Material" underline.
          Center(
            child: Material(
              color: context.palette.surface,
              borderRadius: BorderRadius.circular(SDSpacingConstant.r24),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: SDSpacingConstant.w24,
                  vertical: SDSpacingConstant.h20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox.square(
                      dimension: spinnerSize,
                      child: CircularProgressIndicator(
                        strokeWidth: SDSpacingConstant.w2,
                        color: context.palette.primary,
                      ),
                    ),
                    if (message != null) ...<Widget>[
                      SizedBox(height: SDSpacingConstant.h16),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: SDSpacingConstant.w240,
                        ),
                        child: Text(
                          message!,
                          textAlign: TextAlign.center,
                          style: AppTextStyle.bodyMedium,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
