import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:migraine_tracker/core/theme/app_padding.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:system_design/system_design.dart';

/// The app's one spacing rule: the gutter either side, nothing above (the header owns that air), and below, either
/// the home indicator or the floating bar.
void main() {
  /// Reads [read] on a 393×852 view, so screenutil scales 1:1, with [indicator] points of home indicator.
  /// [beside] puts it beside a tablet's panel.
  Future<T> readAt<T>(
    WidgetTester tester,
    T Function(BuildContext context) read, {
    double indicator = 34,
    bool beside = false,
    bool underABar = false,
  }) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = FakeViewPadding(top: 141, bottom: indicator * 3);
    tester.view.viewPadding = FakeViewPadding(top: 141, bottom: indicator * 3);
    addTearDown(tester.view.reset);

    late T value;
    final Widget reader = Builder(
      builder: (BuildContext context) {
        value = read(context);

        return const SizedBox();
      },
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (BuildContext _, Widget? _) {
          return MaterialApp(
            theme: AppTheme.dark,
            home: Scaffold(
              extendBody: true,
              bottomNavigationBar: underABar
                  ? const SizedBox(height: 56)
                  : null,
              body: beside
                  ? SDNavPanelScope(
                      isExpanded: true,
                      onExpand: () {},
                      expandLabel: 'Open',
                      child: reader,
                    )
                  : reader,
            ),
          );
        },
      ),
    );

    return value;
  }

  testWidgets('a detail screen rests on the home indicator', (tester) async {
    final EdgeInsets insets = await readAt(tester, AppPadding.screen);

    expect(insets, const EdgeInsets.fromLTRB(20, 0, 20, 34));
  });

  testWidgets('without a home indicator the last row keeps off the edge', (
    tester,
  ) async {
    expect(await readAt(tester, AppPadding.detailBottom, indicator: 0), 24);
  });

  testWidgets('a home indicator shallower than the floor is raised to it', (
    tester,
  ) async {
    // An iPad, or a phone on its side.
    expect(await readAt(tester, AppPadding.detailBottom, indicator: 8), 24);
  });

  testWidgets('a tab screen clears the floating bar as well', (tester) async {
    final double bottom = await readAt(
      tester,
      (BuildContext context) => AppPadding.bottom(context, floatingNav: true),
    );

    expect(bottom, 34 + SDDimension.navHeight + AppPadding.bottomGap);
  });

  testWidgets('beside a tablet panel there is no bar to clear', (tester) async {
    final double bottom = await readAt(
      tester,
      (BuildContext context) => AppPadding.bottom(context, floatingNav: true),
      beside: true,
    );

    expect(bottom, 34);
  });

  testWidgets('full-bleed keeps the vertical rule, drops the gutter', (
    tester,
  ) async {
    expect(
      await readAt(tester, AppPadding.fullBleed),
      const EdgeInsets.only(bottom: 34),
    );
  });

  testWidgets('the two floating bars take the same room, and a Scaffold with a '
      'bottom bar does not hide the home indicator from them', (tester) async {
    final (double, double) insets = await readAt(
      tester,
      (BuildContext context) => (
        AppPadding.bottom(context, floatingNav: true),
        AppPadding.stepBar(context),
      ),
      underABar: true,
    );

    expect(insets.$1, 34 + SDDimension.navHeight + AppPadding.bottomGap);
    expect(insets.$2, insets.$1);
  });
}
