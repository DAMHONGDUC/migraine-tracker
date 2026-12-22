import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_icon_constant.dart';
import '../../../../../core/theme/app_text_style.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/widgets/app_action_view.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/settings_tile.dart';
import '../../../../../l10n/gen/app_localizations.dart';
import '../../../../premium/providers.dart';
import '../../../domain/entities/auth_user.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../domain/enums/auth_error.dart';
import '../../../providers.dart';
import '../../widgets/display_name_dialog.dart';

part 'account_screen_delete_tile.dart';
part 'account_screen_header.dart';
part 'account_screen_premium_section.dart';
part 'account_screen_profile_section.dart';

/// The signed-in user's own record: who they are, what the subscription is, and the way out.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  /// Owned here rather than inside the row that starts it, because what it
  /// switches on covers the whole screen — app bar included. A flag living in
  /// the row could only ever dim the list under it.
  bool _deleting = false;

  /// The same, for the sign-out: it pushes what the device still owes before
  /// wiping the device's copy, so it is a network round trip too.
  bool _signingOut = false;

  bool get _busy => _deleting || _signingOut;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AuthUser? user = switch (ref.watch(authUserProvider)) {
      AsyncData(value: final AuthUser? value) => value,
      _ => null,
    };
    final UserProfile? profile = switch (ref.watch(userProfileProvider)) {
      AsyncData(value: final UserProfile? value) => value,
      _ => null,
    };

    // Deletion is a server call that ends with this route popping itself, so
    // leaving early would land the user on Settings with the work still
    // running and no way back to see how it went.
    return PopScope(
      canPop: !_busy,
      child: Stack(
        children: <Widget>[
          SDScaffold(
            header: AppHeader(title: l10n.accountTitle),
            body: AppActionView(
              // Full-bleed: every row here is a ListTile, which insets itself.
              contentPadding: EdgeInsets.zero,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _AccountHeader(user: user, profile: profile),
                  AppSectionHeader(l10n.accountSectionProfile),
                  _ProfileSection(user: user, profile: profile),
                  AppSectionHeader(l10n.accountSectionSubscription),
                  const _PremiumSection(),
                  _DeleteAccountTile(
                    deleting: _deleting,
                    onDeletingChanged: (bool deleting) =>
                        setState(() => _deleting = deleting),
                  ),
                  const _DataNote(),
                ],
              ),
              actions: <Widget>[
                _SignOutButton(
                  signingOut: _signingOut,
                  onSigningOutChanged: (bool signingOut) =>
                      setState(() => _signingOut = signingOut),
                ),
              ],
            ),
          ),
          // Over the scaffold, not inside it: the back arrow and Sign Out are
          // exactly the taps that must not land while the account is going.
          if (_busy)
            // A spinner alone would read as a stall here: signing out saves
            // before it wipes, and the wait is the saving.
            _BusyOverlay(
              message: _signingOut ? l10n.accountSignOutSyncing : null,
            ),
        ],
      ),
    );
  }
}

/// What the account document holds, in the user's words. Sign-in already discloses the sync; this is the same promise where they can re-read it.
class _DataNote extends StatelessWidget {
  const _DataNote();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SDSpacingConstant.w16,
        SDSpacingConstant.h24,
        SDSpacingConstant.w16,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SDIcon(
            AppIconConstant.locked,
            size: SDIconSize.small,
            color: context.palette.muted,
          ),
          SizedBox(width: SDSpacingConstant.w8),
          Expanded(
            child: Text(
              context.l10n.accountDataNote,
              style: AppTextStyle.bodySmall.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignOutButton extends ConsumerWidget {
  const _SignOutButton({
    required this.signingOut,
    required this.onSigningOutChanged,
  });

  /// The screen's flag, not this button's: it also raises [_BusyOverlay].
  final bool signingOut;
  final ValueChanged<bool> onSigningOutChanged;

  /// The confirm warns, because this device's copy goes with the sign-out.
  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = context.l10n;

    if (signingOut) return;
    final bool? confirmed = await showSDDialog<bool>(
      context,
      dialog: Builder(
        builder: (BuildContext dialogContext) {
          return SDDialog(
            title: l10n.settingsSignOutConfirmTitle,
            body: l10n.settingsSignOutConfirmBody,
            actions: <Widget>[
              SDButton(
                label: l10n.commonCancel,
                variant: SDButtonVariant.secondary,
                onPressed: () => Navigator.of(dialogContext).pop(false),
              ),
              SDButton(
                label: l10n.settingsSignOut,
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed != true || !context.mounted) return;

    onSigningOutChanged(true);
    try {
      // False is the device still owing the server, which is the one case where the account keeps this session: wiping now would take records nothing else holds.
      if (!await ref.read(accountControllerProvider).signOut()) {
        if (context.mounted) {
          SDNotice(
            message: l10n.accountSignOutBlocked,
            kind: SDNoticeKind.error,
          ).show(context);
        }

        return;
      }
      // This screen assumes an account — without one it goes back to Settings rather than sitting empty.
      if (context.mounted) context.pop();
    } catch (_) {
      // Logged where it happened; the session survives, so retrying is the advice.
      if (context.mounted) {
        SDNotice(
          message: l10n.accountSignOutBlocked,
          kind: SDNoticeKind.error,
        ).show(context);
      }
    } finally {
      if (context.mounted) onSigningOutChanged(false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SDButton(
      label: signingOut
          ? context.l10n.accountSignOutSyncing
          : context.l10n.settingsSignOut,
      icon: AppIconConstant.signOut,
      onPressed: signingOut ? null : () => _signOut(context, ref),
    );
  }
}
