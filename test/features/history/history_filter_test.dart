import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:migraine_tracker/core/theme/app_icon_constant.dart';
import 'package:migraine_tracker/core/widgets/app_sheet.dart';
import 'package:migraine_tracker/features/attacks/data/repositories/drift_attack_repository.dart';
import 'package:migraine_tracker/features/attacks/domain/entities/attack.dart';
import 'package:migraine_tracker/features/attacks/domain/enums/head_region.dart';
import 'package:migraine_tracker/features/history/presentation/widgets/attack_tile.dart';
import 'package:system_design/system_design.dart';

import '../../helpers/pump_app.dart';

Attack at(String id, DateTime local, {String? notes}) => Attack(
  id: id,
  startedAt: local.toUtc(),
  intensity: 5,
  regions: const <HeadRegion>[HeadRegion.templeL],
  notes: notes,
);

/// Opens the [axis] chip's sheet and picks [option].
///
/// A chip is labelled by its axis while it rests on "All", and the strip
/// scrolls sideways, so the chip is scrolled to first. The option is matched
/// inside the sheet's own rows — the same word can sit on a tile behind it.
Future<void> pickFilter(WidgetTester tester, String axis, String option) async {
  await tester.ensureVisible(find.text(axis));
  await tester.pump();
  await tester.tap(find.text(axis));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(
    find
        .descendant(of: find.byType(BottomSheet), matching: find.text(option))
        .last,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('the period chip narrows the list to the selected period', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    final repo = DriftAttackRepository(app.db);
    final now = DateTime.now();
    // One today, one ~10 days ago (out of "today"/"week", in "month"/"all").
    await repo.insert(at('today', DateTime(now.year, now.month, now.day, 9)));
    await repo.insert(at('old', now.subtract(const Duration(days: 10))));

    await openHistory(tester);

    // Nothing filtered → both listed, and the chip carries its axis name.
    expect(find.byType(AttackTile), findsNWidgets(2));
    expect(find.text('Period'), findsOneWidget);

    await pickFilter(tester, 'Period', 'Today');

    expect(find.byType(AttackTile), findsOneWidget);
    // The chip carries the picked value now, not the axis name.
    expect(find.text('Today'), findsOneWidget);

    await finishTest(tester);
  });

  testWidgets('a filter with no matches shows the filtered empty state', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    final repo = DriftAttackRepository(app.db);
    await repo.insert(
      at('old', DateTime.now().subtract(const Duration(days: 40))),
    );

    await openHistory(tester);
    await pickFilter(tester, 'Period', 'Today');

    expect(find.text('No attacks match these filters.'), findsOneWidget);

    await finishTest(tester);
  });

  testWidgets('an axis other than the period narrows the list too', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    final repo = DriftAttackRepository(app.db);
    final now = DateTime.now();
    await repo.insert(
      at('noted', now.subtract(const Duration(hours: 2)), notes: 'after wine'),
    );
    await repo.insert(at('bare', now.subtract(const Duration(hours: 3))));

    await openHistory(tester);
    await pickFilter(tester, 'Notes', 'Has notes');

    expect(find.byType(AttackTile), findsOneWidget);

    await finishTest(tester);
  });

  testWidgets('the all-filters sheet holds every axis and applies on Apply', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    final repo = DriftAttackRepository(app.db);
    final now = DateTime.now();
    await repo.insert(
      at('noted', now.subtract(const Duration(hours: 2)), notes: 'after wine'),
    );
    await repo.insert(at('bare', now.subtract(const Duration(hours: 3))));

    await openHistory(tester);
    await tester.tap(find.text('Filters'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Ten fixed axes, nine dividers between them (no free-text axis yet).
    expect(
      find.descendant(
        of: find.byType(AppSheet),
        matching: find.byType(SDDivider),
      ),
      findsNWidgets(9),
    );

    // Reset and Apply share one row: Reset outlined on the left, disabled while nothing is picked; Apply primary on the right.
    final Finder reset = find.widgetWithText(SDButton, 'Reset');
    final Finder apply = find.widgetWithText(SDButton, 'Apply');
    expect(tester.widget<SDButton>(reset).variant, SDButtonVariant.secondary);
    expect(tester.widget<SDButton>(reset).onPressed, isNull);
    expect(tester.widget<SDButton>(apply).variant, SDButtonVariant.primary);
    expect(tester.getCenter(reset).dy, tester.getCenter(apply).dy);
    expect(tester.getCenter(reset).dx, lessThan(tester.getCenter(apply).dx));

    // A pick only moves the highlight: the list behind is untouched.
    final Finder hasNotes = find.descendant(
      of: find.byType(AppSheet),
      matching: find.text('Has notes'),
    );
    await tester.ensureVisible(hasNotes);
    await tester.pump();
    await tester.tap(hasNotes);
    await tester.pump();
    expect(find.byType(AttackTile), findsNWidgets(2));

    await tester.tap(find.widgetWithText(SDButton, 'Apply'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AttackTile), findsOneWidget);
    expect(find.text('Filters (1)'), findsOneWidget);

    await finishTest(tester);
  });

  testWidgets('the app bar toggle switches between list and chart modes', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await DriftAttackRepository(app.db)
        .insert(at('a', DateTime.now().subtract(const Duration(hours: 2))));

    await openHistory(tester);
    expect(find.byType(AttackTile), findsOneWidget); // list mode default

    await tester.tap(find.byIcon(AppIconConstant.barChart));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Attacks per week'), findsOneWidget); // chart mode

    await tester.tap(find.byIcon(AppIconConstant.listView));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AttackTile), findsOneWidget);

    await finishTest(tester);
  });

  testWidgets('leaving the tab and coming back lands on the list', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    await DriftAttackRepository(app.db)
        .insert(at('a', DateTime.now().subtract(const Duration(hours: 2))));

    await openHistoryCharts(tester);
    expect(find.text('Attacks per week'), findsOneWidget);

    await openSettings(tester);
    await openHistory(tester);

    // The tab is an IndexedStack branch, so nothing here is rebuilt on the
    // switch — the reset has to come from the shell, and this is what says so.
    expect(find.byType(AttackTile), findsOneWidget);
    expect(find.text('Attacks per week'), findsNothing);

    await finishTest(tester);
  });
}
