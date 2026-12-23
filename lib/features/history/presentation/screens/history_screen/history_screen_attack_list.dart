part of 'history_screen.dart';

class _AttackList extends ConsumerWidget {
  const _AttackList({required this.attacks, required this.bottomInset});

  final List<Attack> attacks;

  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int active = ref.watch(attackFiltersProvider).activeCount;
    final bool hasSummary = active > 0;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        if (hasSummary)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppPadding.horizontal,
              0,
              AppPadding.horizontal,
              AppPadding.listItemGap,
            ),
            sliver: SliverToBoxAdapter(
              child: ActiveFilterSummary(
                count: active,
                onClear: ref.read(attackFiltersProvider.notifier).reset,
              ),
            ),
          ),
        if (attacks.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: SDEmptyState(
              icon: AppIconConstant.filter,
              title: context.l10n.historyEmptyFiltered,
              kind: SDEmptyKind.page,
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppPadding.horizontal,
              0,
              AppPadding.horizontal,
              bottomInset,
            ),
            sliver: SliverList.separated(
              itemCount: attacks.length,
              separatorBuilder: (_, _) {
                return SizedBox(height: AppPadding.listItemGap);
              },
              itemBuilder: (BuildContext context, int index) {
                return AttackTile(attack: attacks[index]);
              },
            ),
          ),
      ],
    );
  }
}
