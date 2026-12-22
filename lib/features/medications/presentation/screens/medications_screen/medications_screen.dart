import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/extensions/medication_effectiveness_label.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_icon_constant.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_text_style.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/widgets/active_filter_summary.dart';
import '../../../../../core/widgets/all_filters_pill.dart';
import '../../../../../core/widgets/all_filters_sheet.dart';
import '../../../../../core/widgets/app_filter_chip.dart';
import '../../../../../core/widgets/app_filter_section.dart';
import '../../../../../core/widgets/app_filter_strip.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_refresh.dart';
import '../../../../../core/widgets/app_slot_header.dart';
import '../../../../../core/widgets/medication_name_dialog.dart';
import '../../../../../l10n/gen/app_localizations.dart';
import '../../../../insights/domain/entities/medication_effectiveness_result.dart';
import '../../../../insights/domain/entities/medication_overuse_result.dart';
import '../../../../insights/providers.dart';
import '../../../domain/entities/medication.dart';
import '../../../domain/enums/medication_filters.dart';
import '../../../providers.dart';
import '../../controllers/medication_filters_controller.dart';
import '../../widgets/medication_overuse_banner.dart';

part 'medications_screen_filter_sheet.dart';
part 'medications_screen_medication_card.dart';

/// Localized labels for the medications tab's three filter axes.
final class _FilterLabels {
  static String date(BuildContext context, MedicationDateFilter filter) =>
      switch (filter) {
        MedicationDateFilter.today => context.l10n.historyFilterToday,
        MedicationDateFilter.week => context.l10n.historyFilterWeek,
        MedicationDateFilter.month => context.l10n.historyFilterMonth,
        MedicationDateFilter.year => context.l10n.historyFilterYear,
        MedicationDateFilter.all => context.l10n.historyFilterAll,
      };

  static String reminder(
    BuildContext context,
    MedicationReminderFilter filter,
  ) => switch (filter) {
    MedicationReminderFilter.all => context.l10n.historyFilterAll,
    MedicationReminderFilter.withReminder =>
      context.l10n.medicationsFilterReminderWith,
    MedicationReminderFilter.withoutReminder =>
      context.l10n.medicationsFilterReminderWithout,
  };

  static String usage(BuildContext context, MedicationUsageFilter filter) =>
      switch (filter) {
        MedicationUsageFilter.all => context.l10n.historyFilterAll,
        MedicationUsageFilter.everUsed =>
          context.l10n.medicationsFilterUsageEverUsed,
        MedicationUsageFilter.neverUsed =>
          context.l10n.medicationsFilterUsageNeverUsed,
      };
}

/// Manages saved medications: add, filter by when they were added / whether they have a reminder / whether they've ever been used, and open one.
class MedicationsScreen extends ConsumerStatefulWidget {
  const MedicationsScreen({super.key});

  @override
  ConsumerState<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends ConsumerState<MedicationsScreen> {
  bool _handlingAdd = false;

  /// Whether the app bar is showing the name-search field in place of the title.
  bool _searching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Dashboard's add shortcut may have set a request before this tab was built — pick it up on first mount.
    if (ref.read(medicationAddRequestProvider)) _handleAddRequest();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// Reveals the search field and focuses it.
  void _startSearch() {
    setState(() => _searching = true);
    _searchFocus.requestFocus();
  }

  /// Hides the search field and clears the query so the full list returns.
  void _stopSearch() {
    _searchController.clear();
    ref.read(medicationSearchProvider.notifier).clear();
    _searchFocus.unfocus();
    setState(() => _searching = false);
  }

  /// Consumes a pending "add medication" request and opens the dialog, once, after the current frame (so it runs post-navigation, never during build).
  void _handleAddRequest() {
    if (_handlingAdd) return;
    _handlingAdd = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(medicationAddRequestProvider.notifier).consume();
      if (mounted) await _add();
      _handlingAdd = false;
    });
  }

  Future<void> _add() async {
    final String? name = await const MedicationNameDialog().show(context);

    if (name == null) return;
    await ref.read(medicationsControllerProvider).add(name);
  }

  @override
  Widget build(BuildContext context) {
    // Handle requests that arrive while this tab is already alive.
    ref.listen(medicationAddRequestProvider, (_, next) {
      if (next) _handleAddRequest();
    });
    final l10n = context.l10n;
    final medications = ref.watch(filteredMedicationsProvider);
    final filters = ref.watch(medicationFiltersProvider);
    final filtersController = ref.read(medicationFiltersProvider.notifier);
    final searchQuery = ref.watch(medicationSearchProvider);
    // A safety count takes the top slot.
    final bool overusing =
        ref.watch(medicationOveruseProvider).risk != MedicationOveruseRisk.none;
    final int activeFilters = filters.activeCount;
    final PreferredSizeWidget strip = AppFilterStrip(
      child: _filterRow(context, filters, filtersController),
    );

    return SDScaffold(
      // While searching the title is the search field, behind a button that ends the search.
      header: _searching
          ? AppSlotHeader(
              leading: SDRoundButton(
                icon: SDGlyph.back,
                label: l10n.commonCancel,
                onTap: _stopSearch,
              ),
              title: SDSearchField(
                controller: _searchController,
                focusNode: _searchFocus,
                hint: l10n.medicationsSearchHint,
                clearLabel: l10n.medicationsSearchClear,
                onChanged: ref.read(medicationSearchProvider.notifier).setQuery,
              ),
              bottom: strip,
            )
          : AppHeader(
              title: l10n.medicationsTitle,
              // No floating add: it would sit over the tab bar. Every tab puts its main action up here.
              actions: <Widget>[
                SDRoundButton(
                  icon: AppIconConstant.search,
                  label: l10n.medicationsSearchTooltip,
                  onTap: _startSearch,
                  iconColor: AppColors.secondary,
                ),
                SDRoundButton(
                  icon: AppIconConstant.add,
                  label: l10n.logAddMedication,
                  onTap: _add,
                  iconColor: AppColors.secondary,
                ),
              ],
              bottom: strip,
            ),
      body: SDRefreshIndicator(
        onRefresh: () => AppRefresh.run(() {
          ref
            ..invalidate(medicationsStreamProvider)
            ..invalidate(medicationRemindersStreamProvider);
        }),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (overusing)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppPadding.horizontal,
                  0,
                  AppPadding.horizontal,
                  AppPadding.listItemGap,
                ),
                sliver: const SliverToBoxAdapter(
                  child: MedicationOveruseBanner(),
                ),
              ),
            // Above the first card: how much of the list is being hidden, and the one tap that gives it back.
            if (activeFilters > 0)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppPadding.horizontal,
                  0,
                  AppPadding.horizontal,
                  AppPadding.listItemGap,
                ),
                sliver: SliverToBoxAdapter(
                  child: ActiveFilterSummary(
                    count: activeFilters,
                    onClear: filtersController.reset,
                  ),
                ),
              ),
            if (medications.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: SDEmptyState(
                  icon: AppIconConstant.medication,
                  title: searchQuery.trim().isEmpty
                      ? l10n.medicationsEmpty
                      : l10n.medicationsSearchEmpty,
                  kind: SDEmptyKind.page,
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppPadding.horizontal,
                  0,
                  AppPadding.horizontal,
                  AppPadding.bottom(context, floatingNav: true),
                ),
                sliver: SliverList.separated(
                  itemCount: medications.length,
                  separatorBuilder: (_, _) {
                    return SizedBox(height: AppPadding.listItemGap);
                  },
                  itemBuilder: (context, index) {
                    final Medication medication = medications[index];

                    return _MedicationCard(
                      key: ValueKey<String>(medication.id),
                      medication: medication,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Opens every axis in one sheet, and applies what comes back.
  Future<void> _openAllFilters(MedicationFilters filters) async {
    final MedicationFilters? picked = await _MedicationFilterSheet(
      initial: filters,
    ).show(context);

    if (!mounted) return;
    if (picked != null && picked != ref.read(medicationFiltersProvider)) {
      ref.read(medicationFiltersProvider.notifier).apply(picked);
    }
  }

  /// The all-filters pill, then the row of independent filter chips (date / reminder / usage).
  Widget _filterRow(
    BuildContext context,
    MedicationFilters filters,
    MedicationFiltersController filtersController,
  ) {
    final l10n = context.l10n;
    return Row(
      children: [
        AllFiltersPill(
          count: filters.activeCount,
          onTap: () => _openAllFilters(filters),
        ),
        SizedBox(width: SDSpacingConstant.w8),
        AppFilterChip<MedicationDateFilter>(
          // 3 chips default to "all" and would all just read "All"; axis name leads until something is actually picked.
          label: filters.date == MedicationDateFilter.all
              ? l10n.medicationsFilterDateTitle
              : _FilterLabels.date(context, filters.date),
          selected: filters.date,
          options: MedicationDateFilter.values,
          optionLabelBuilder: (value) => _FilterLabels.date(context, value),
          onSelected: filtersController.setDate,
          sheetTitle: l10n.medicationsFilterDateTitle,
          // Highlighted while it is narrowing the list, so a filter left on is visible without reading every chip's label.
          active: filters.date != MedicationDateFilter.all,
        ),
        SizedBox(width: SDSpacingConstant.w8),
        AppFilterChip<MedicationReminderFilter>(
          label: filters.reminder == MedicationReminderFilter.all
              ? l10n.medicationsFilterReminderTitle
              : _FilterLabels.reminder(context, filters.reminder),
          selected: filters.reminder,
          options: MedicationReminderFilter.values,
          optionLabelBuilder: (value) => _FilterLabels.reminder(context, value),
          onSelected: filtersController.setReminder,
          sheetTitle: l10n.medicationsFilterReminderTitle,
          active: filters.reminder != MedicationReminderFilter.all,
        ),
        SizedBox(width: SDSpacingConstant.w8),
        AppFilterChip<MedicationUsageFilter>(
          label: filters.usage == MedicationUsageFilter.all
              ? l10n.medicationsFilterUsageTitle
              : _FilterLabels.usage(context, filters.usage),
          selected: filters.usage,
          options: MedicationUsageFilter.values,
          optionLabelBuilder: (value) => _FilterLabels.usage(context, value),
          onSelected: filtersController.setUsage,
          sheetTitle: l10n.medicationsFilterUsageTitle,
          active: filters.usage != MedicationUsageFilter.all,
        ),
      ],
    );
  }
}
