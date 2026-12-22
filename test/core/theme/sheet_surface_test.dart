import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:migraine_tracker/core/theme/app_colors.dart';
import 'package:migraine_tracker/features/attacks/data/repositories/drift_attack_repository.dart';
import 'package:migraine_tracker/features/attacks/domain/entities/attack.dart';
import 'package:migraine_tracker/features/attacks/domain/enums/head_region.dart';
import 'package:system_design/system_design.dart';

import '../../helpers/pump_app.dart';

/// Glass is for what floats over the content; a sheet is what the user reads.
void main() {
  testWidgets(
    'a bottom sheet is a flat panel in the card colour, never glass',
    (tester) async {
      final PumpedApp app = await pumpApp(tester);
      await DriftAttackRepository(app.db).insert(
        Attack(
          id: 'a1',
          startedAt: DateTime.now().toUtc(),
          intensity: 5,
          regions: const <HeadRegion>[HeadRegion.templeL],
        ),
      );

      await openHistory(tester);
      // The chip, not an app-bar button: the filter icon is the empty state's now and matches a dozen row glyphs besides, so tapping it is ambiguous. Tapping the axis chip is also what a user does.
      await tester.tap(find.text('Period'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final Finder sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget);
      expect(
        find.descendant(of: sheet, matching: find.byType(SDGlass)),
        findsNothing,
      );

      final Material surface = tester.widget<Material>(
        find.descendant(of: sheet, matching: find.byType(Material)).first,
      );
      expect(surface.color, AppColors.surface);

      await finishTest(tester);
    },
  );
}
