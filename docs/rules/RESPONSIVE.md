# Tablet and window sizes

iPad is a shipping target, and multitasking is on: Split View hands the app a phone-width window on an iPad.

**Every rule here does nothing on a phone.** `test/core/tablet_layout_test.dart` asserts both sides, so the phone build is not checked by hand.

## One scale, with a ceiling

| Fact | Detail |
|---|---|
| Who owns it | `SDScreenScale.maxScale`; `AppScreenUtil` is the only `ScreenUtilInit` |
| How | The design grows with the window, so no ratio passes the ceiling |
| Why all four ladders | `.r` takes the smaller of width and height. Without it a landscape iPad drew tap targets under Apple's minimum beside grown type |
| Why not higher | "The same app at arm's length": past that, an iPad is a phone screenshot blown up |

## The panel is joined, and the gutter is the only gap

Owner's rule. The nav panel meets the content with no gap, as in iPad Settings.

```mermaid
flowchart LR
  panel["SDNavPanel<br/>164 of 820 (a fifth)"] --- content["Content, 656<br/>gutter, card, gutter"]
```

| Screen | Width |
|---|---|
| A tab beside the open panel | What the panel leaves |
| A tab with the panel closed | The whole window |
| A screen pushed over the shell | The whole window: there is no panel beside it |
| A sheet, the paywall, onboarding | Capped and centred: they are panels, not pages |

No page adds a horizontal margin of its own.

## The shell

| | Phone | From `SDBreakpoint.medium` |
|---|---|---|
| Tabs | `AppBottomNavigation`: a floating glass bar | `SDNavPanel`: a flat column, glyph and label |
| Collapses | No | Yes, to nothing at all |
| Swipe between tabs | Yes | No: a sideways drag there is a chart being panned |
| Bottom inset of a tab screen | Clears the bar | `AppPadding.detailBottom` |

- **One list of destinations**, built in `AppShell`: the width picks the frame, never the contents.
- **The width of the panel is a share of the window**, never a `.w`.
- **Closed, the button that opens it is in the screen's header** (`SDNavPanelToggle` inside `AppHeader` and `AppSlotHeader`). A screen never places it: one that could would one day forget.
- **A back button outranks it**, and so does the medications search while it is open.
- **The panel is painted after the content.** A route's modal barrier hides from VoiceOver all that is painted before it; the rail before this one was unreachable for its whole life.
- **Reduce Motion** changes the width on the next frame.

## Measure the window, never the device

`MediaQuery.sizeOf(context)` through `context.breakpoint`, never `shortestSide` and never a platform check.

## Testing

`pumpApp(tester, surfaceSize: …)` sets the window; the default is the phone the app was drawn for.

## Open decisions

| Question | State |
|---|---|
| iPhone landscape | Allowed by `Info.plist`; the log flow and the paywall are unchecked there |
| Dashboard in two columns | Not built. `sections` is already a list, so it is a split |
| History as master and detail | Not built. The detail is a pushed route today |
| The panel at its narrowest window | Shipped, and tight for five labels |
| Remembering the closed panel | Not built on purpose: the panel names the five tabs for a new user |
| A third grid column | Not built. The phone's column counts still apply |
