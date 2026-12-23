# Design system

Read before building any screen or widget, or touching `packages/mobile-system-design-kit/`.

## Where things live

| What | Where |
|---|---|
| Components, sizes, motion | `package:system_design/system_design.dart`, from the submodule. Every name starts with `SD` |
| Charts | `package:system_design_charts/system_design_charts.dart`, inside `AppChart` |
| Logger, ids | `package:system_design_core/common.dart`: pure Dart, so `domain/` may import it |
| Colours | `AppColors`, and `AppPalette` read as `context.palette` |
| Text | `AppTextStyle`, with `.secondary`, `.w600` |
| Gutter, gaps, insets | `AppPadding` |
| Glyphs by meaning | `AppIconConstant` |
| Widgets this app adds | `lib/core/widgets/` |
| Tablet and window sizes | `RESPONSIVE.md` |
| Rules of the kit itself | `packages/mobile-system-design-kit/docs/rules/COMPONENTS.md` |

- **Material comes from `package:material_ui/material_ui.dart`**, never `package:flutter/material.dart`.
- **One exception: `AppLegacyMaterial`**, around a package that still draws with Flutter's own (`table_calendar`, `printing`). Without it Android throws and iOS turns up light.
- **The kit first.** A look the kit has is never drawn again here; a gap in it is filled there.
- **The kit is shared.** A change lands in every app, so it is committed on the submodule's `main` and tested there.
- **The kit holds no words and no app state.** A widget that reads `context.l10n` or a provider stays in `lib/core/widgets/`.
- **A widget test pumps `theme: AppTheme.dark`**, which `pumpApp` does, at the design size.

## Code

| Rule | Detail |
|---|---|
| No `=>` for a widget | Pass the widget itself, or write a body with `return`: builders, `build`, getters |
| Check it | `packages/mobile-system-design-kit/flutter/tool/widget_bodies.sh lib test` |
| No raw number | No `16.w`, no typed colour, weight or duration: a token names it |
| Numbers live in the class | A doc names the field, never its value |
| A sheet or dialog opens itself | A public widget plus `<Widget>Ext.show(context)`, never a top-level `showX()` |

## Mockups are reference, not authority

`docs/plans/UI_SPEC.md` briefs a redesign. Where a mockup and this file disagree, this file wins, and the report says what was overridden.

| Take from a mockup | Never take |
|---|---|
| Hierarchy, rhythm, density, what a chart says | A colour, a size, a type metric |
| How a card is composed | A shifted `AppColors.intensity` band: they are measured for colour-blind separation |
| | A step added to the log flow |

## Colour

- **The app is dark only, and nothing is pure white.** Its readers are photophobic.
- **`AppColors.intensity` never changes**, and colour is never the only signal: a word, a number or a glyph says it too.
- **Cards, sheets and dialogs are one colour, `AppColors.surface`.** What must show on them goes up to `surfaceElevated` or `context.palette.segment`.
- **Glass is for what floats**: the tab bar, the log flow's step bar, a segmented control over content. A sheet and the tablet's panel are flat.
- **Depth is a hairline, never a shadow.**

## Type

- **No `fontFamily`, on purpose**: SF Pro on iOS, Roboto on Android. Shipping a font means checking the whole scale again.
- **`assets/fonts/noto_sans/` is for the PDF report only.** It is not registered and not unused.
- **Every `Text` states its `style:`**, from `AppTextStyle`; anything else through `copyWith`.

## Icons

- **Every icon is an `SDIcon` with a glyph from `AppIconConstant`**, named for what it means here (`pressure`, not `compress`).
- **One family, Material Symbols Rounded**, in the kit too. `SimpleIcons` is only for brand marks.
- **A selected glyph is the same one with `fill:`**, never a second constant.
- **The size is an `SDIconSize` step.** A glyph that names a row is a step above one that decorates it, such as a chevron (`DashboardChevron`).

## Bars

- **`AppHeader` is a screen's app bar; `AppSlotHeader` when its title is a widget** (the log flow, the search, an attack).
- **The body starts under the bar**, not behind it.
- **An action with an icon alone is `SDRoundButton`**, and it shows a count through `badge:`.
- **Filters sit in `AppFilterStrip`, the header's `bottom`.** They stay put while the list scrolls.
- **`AppBottomNavigation` is the phone's tab bar**: glyphs only, away on the way down, back on the way up, a sideways swipe moves one tab.

## Cards and rows

- **A card is an `SDCard`.** Its padding belongs to what it holds, the gap around it to whoever places it.
- **A row is inset alike on both sides**, from `AppTheme.dark`'s `listTileTheme`; `list_tile_inset_test.dart` holds it.
- **A `ListTile` in a sheet takes `EdgeInsets.zero`**: the sheet has the gutter.
- **A line is an `SDDivider`**, between items only and edge to edge (`InsightCardDivider` on Insights).
- **A switch over readings is outlined**: `SDCard(outline: context.palette.outline)`.
- **A state is an `SDStatusPill` or `SDTagPill`**, tinted from a ramp the app already owns: an alert's from `AppColors.intensity` at its threshold, grey when off.

## Spacing

| Gap | Field |
|---|---|
| Either side of a screen | `AppPadding.horizontal` |
| Between list items, and a filter and its list | `AppPadding.listItemGap` |
| Between cards or sections | `AppPadding.sectionGap` |
| Over a pinned button | `AppPadding.pinnedActionsGap` |
| Under a detail screen | `AppPadding.detailBottom` |
| Under a tab screen | `AppPadding.bottom(floatingNav: true)` |

- **Insets come from `AppPadding`, which reads the view.** A `Scaffold` strips them from `MediaQuery`, so a call site never reads `MediaQuery.paddingOf` for spacing and never adds an inset twice.
- **A scroll view carries the gutter inside it**, so its rows still scroll under the tab bar.

## Buttons and actions

- **Every labelled button is an `SDButton`, and the look is a prop.** Never a raw Material button.
- **"Continue with Apple" and Google are `SDSocialButton`**, stacked, so their marks share one column.
- **Content over a bottom action is `AppActionView`.** Pin the action when the content has no end, as a medication's reminders do.
- **The bottom holds what the screen is for, and nothing else** (owner's rule). "Delete account" is a red row, not a second button under the thumb.

## Sheets

- **A sheet is an `AppSheet`**: a title, a close button, a body that scrolls, up to `SDSheet.maxHeightFactor`.
- **A sheet that records something commits from `confirmLabel`** (owner's rule), held under the body.

| Label | When |
|---|---|
| `commonSave` | The first answer |
| `commonUpdate` | Overwriting one |
| `commonDone` | Nothing is recorded, such as a filter |
| none | A tap on a row is the answer |

- **A null `onConfirm` disables the button, never removes it**, or everything under the thumb moves.
- **`footer` is for an answer that neither commits nor leaves**, such as "clear".
- **A body that is itself dragged opens with `draggable: false`** (`LocationPickerSheet`).

## Messages, waiting, empty

- **A message is an `SDNotice`**, from the top; taps pass through it.
- **A wait whose shape is known is a skeleton** (`app_skeleton.dart`), so nothing jumps. A ring is for an action the user started.
- **Two waits stay blank**: Insights' tab card and a correlation's error. They settle in a frame or two, and a placeholder would flash.
- **An empty state is `SDEmptyState`, never text alone**, `SDEmptyKind.section` inside something that is not empty.
- **Empty, loading and switched off say different things.**

## Motion

- **Every duration is read through `SDMotion.of(context, …)`**, so Reduce Motion switches it off in one place.
- **Nothing flashes and nothing bounces.** Only a skeleton and a ring may loop.
