part of 'attack_detail_screen.dart';

/// When the attack happened, and how bad it was — the two things the rest of the screen is about.
class _Header extends StatelessWidget {
  const _Header({required this.attack});

  final Attack attack;

  /// How far the list scrolls before the header is gone and the app bar has to take over.
  static double get height => SDSpacingConstant.r64;

  @override
  Widget build(BuildContext context) {
    final when = DateFormat.yMMMMEEEEd(context.l10n.localeName)
        .add_jm()
        .format(attack.startedAt.toLocal());

    return Row(
      children: [
        IntensityDisc(value: attack.intensity, size: height),
        SizedBox(width: SDSpacingConstant.w16),
        Expanded(child: Text(when, style: AppTextStyle.titleMedium)),
      ],
    );
  }
}

/// The same two facts, sized for the app bar.
class _CompactHeader extends StatelessWidget {
  const _CompactHeader({required this.attack, super.key});

  final Attack attack;

  @override
  Widget build(BuildContext context) {
    final String when = DateFormat.yMMMd(context.l10n.localeName)
        .add_jm()
        .format(attack.startedAt.toLocal());

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IntensityDisc(value: attack.intensity, size: SDSpacingConstant.r28),
        SizedBox(width: SDSpacingConstant.w8),
        Flexible(
          child: Text(
            when,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.titleMedium,
          ),
        ),
      ],
    );
  }
}

/// Swaps the app bar's title for [_CompactHeader] once [_Header] has scrolled out from under it.
class _ScrollAwareTitle extends StatelessWidget {
  const _ScrollAwareTitle({
    required this.collapsed,
    required this.attack,
    required this.title,
  });

  final ValueListenable<bool> collapsed;
  final Attack? attack;
  final Widget title;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: collapsed,
      builder: (BuildContext context, bool isCollapsed, Widget? child) {
        final Attack? a = attack;

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          // Fade only, no slide: the bar is 56pt of chrome and a title sliding through it reads as a glitch rather than as a transition.
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: isCollapsed && a != null
              ? _CompactHeader(key: const ValueKey<bool>(true), attack: a)
              : KeyedSubtree(key: const ValueKey<bool>(false), child: title),
        );
      },
    );
  }
}
