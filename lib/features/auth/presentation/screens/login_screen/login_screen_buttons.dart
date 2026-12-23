part of 'login_screen.dart';

/// Apple first and filled: Apple's guidelines want it no less prominent than the alternatives.
class _ProviderButtons extends ConsumerWidget {
  const _ProviderButtons({required this.state, required this.onSignIn});

  final LoginState state;
  final void Function(AuthProviderKind provider) onSignIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final bool appleAvailable =
        ref.watch(isAppleSignInAvailableProvider).value ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (appleAvailable) ...<Widget>[
          SDButton(
            label: l10n.loginApple,
            icon: SimpleIcons.apple,
            onPressed: state.isBusy
                ? null
                : () => onSignIn(AuthProviderKind.apple),
          ),
          SizedBox(height: SDSpacingConstant.h12),
        ],
        SDButton(
          label: l10n.loginGoogle,
          variant: SDButtonVariant.secondary,
          icon: SimpleIcons.google,
          onPressed: state.isBusy
              ? null
              : () => onSignIn(AuthProviderKind.google),
        ),
        SizedBox(
          height: SDSpacingConstant.h16,
          child: state.isBusy
              ? const Align(
                  alignment: Alignment.bottomCenter,
                  child: LinearProgressIndicator(),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
