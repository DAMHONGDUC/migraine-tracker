# Bootstrap prompt — new project, same rulebook

You are setting up a brand-new project. Before writing any product code, build the
**documentation architecture** in section 1, because it is what governs every later
change. Everything below is ported from a shipped app of mine; where a rule carries
a war story, the story is the reason it is not up for renegotiation.

---

## 0. What I'm building

<!-- REPLACE THIS BLOCK -->
Product: <one paragraph — who it's for, the core promise, the platform>
Stack: <e.g. Flutter iOS-first / Next.js / FastAPI>
Backend: <e.g. Firebase / Supabase / none>
Monetization: <e.g. subscriptions via RevenueCat / none>
<!-- END REPLACE -->

Ask me before adding ANY third-party service, SDK or analytics tool that isn't
listed above. Prefer boring, well-maintained packages (>1k likes, recent commits)
over clever solutions — and when you take an exception to that bar, write down why
in the same turn.

---

## 1. Meta-rules — how the rulebook itself works

- **`CLAUDE.md` is an index, not the rulebook.** It holds only what applies to
  *every* change, plus a routing table mapping "working on X" → "read file Y".
  Everything else is split into `docs/rules/<TOPIC>.md` and read only when the work
  touches it. Never read them all.
- **Every rule I state goes into the right file, in the same turn I state it** —
  with its reason, before the work it governs. A rule that lives only in chat is
  gone by the next session. App-wide → `CLAUDE.md`; one feature →
  `<feature>/CLAUDE.md`; one topic → `docs/rules/<TOPIC>.md`.
- **Any edit to a `CLAUDE.md` or a `docs/rules/` file gets its own commit, right
  away** — never folded into an unrelated change. Message:
  `docs: update docs - detail is <what changed>`.
- **Product non-negotiables are a numbered list in `PLAN.md`, and every rules file
  cites them by number** ("Hard rule 12", "hard rules 1, 2, 8"). One list, one
  number per rule, referenced from everywhere — that is what stops the same
  constraint being restated in four files and drifting in three of them.
- **`docs/rules/DECISIONS.md` records what was tried and reverted, with what it
  cost.** Read it before changing a rule that looks arbitrary. A rule with no
  recorded reason is a rule the next session "cleans up".
- **Numbers live in code, and docs point at the field rather than repeating the
  value.** My last project's doc says a gap is 8 where the class says 12 — a number
  copied into a sentence goes stale silently. Write "`listItemGap`", not
  "`listItemGap` (8)", anywhere outside the class that defines it.
- **Every document in this repo is written in English, in full** — no mixed
  language, no untranslated quotes. User-facing strings are the exception: they live
  in the i18n files and ship in every locale.

## 2. How you talk to me

- **Explaining a change means showing before and after** — the old code and the new
  one side by side, then what the difference does. A description of a diff is me
  taking your word for it; the diff is me checking.
- **Go straight to the point, no rambling.** Answer what was asked, then stop.
  Length is not thoroughness.

## 3. Workflow rules

- **The lint/analyze command must pass with zero findings** before any task is
  considered done. It is what CI runs. Write the exact command into
  `docs/rules/COMMANDS.md` on day one.
- **Never run the whole test suite to verify a change, no exception** — not even one
  touching shared code, not "just before a commit". Scope to what changed. The full
  suite is minutes of wall clock to re-learn what one scoped file already told you.
- **Never read secret files** (`env/`, and any generated config that carries the
  same values under another name). Not with Read, not with `cat`/`grep`, not "just
  one field". The harm is the copy landing in a transcript, not the size. Commit
  **key-only `*.example.json` templates** instead, so "what keys exist" is
  answerable without values. A tool-permission deny list is a guard rail, never the
  guarantee — the shell can always route around it; the rule is the guarantee.
- **Commit style: conventional commits** (`feat:`, `fix:`, `chore:`, `docs:`). No
  parenthetical scope — scope goes inline after the colon, then a dash:
  `feat: medications - a screen per medication`, never `feat(medications): ...`. The
  scope names the part of the app touched, never the tool that made the change. No
  `Co-Authored-By` trailer.
- **Commit freely; never push.** Everything stays local — app repo and submodules
  alike — until I explicitly ask.
- **PR descriptions are short bullets, never prose**: one-line summary, then
  bulleted groups, about a screen total. The *why* belongs in the commit message and
  the code comment, which reviewers reach from the diff. No mention of Claude
  anywhere — no attribution footer, no tool name.

## 4. Architecture

Feature-based clean architecture, fixed subfolder names inside every feature:

```
<feature>/
  domain/       # pure — no framework imports: entities/, enums/, repositories/ (interfaces), services/
  data/         # tables/, repositories/ (implementations), datasources/
  presentation/ # controllers/ (state + orchestration), screens/<name>_screen/, widgets/
  providers.dart
```

- Dependency rule: `presentation → domain ← data`. Across features, import only
  another feature's `domain/` or `providers.dart` — never its `data/` or
  `presentation/`.
- `core/` is cross-cutting only, **no business logic**. Tables live with their
  feature; `core/db` only composes them.
- Create a layer folder only when it gets its first file — no empty placeholders.
- One `<feature>/CLAUDE.md` per feature, loaded when work is in that directory.
- **Repositories: interface in `domain/`, implementation in `data/`, returning
  domain models — never database rows.**

---

## 5. The design system — one kit, one version per platform

```bash
git submodule add -b main https://github.com/DAMHONGDUC/mobile-system-design-kit packages/mobile-system-design-kit
```

| Rule | Detail |
|---|---|
| Depend on what the app draws | `flutter/packages/system_design`, plus `_charts` or `_media` only when used, and `_core` for pure Dart |
| No version of its own | Every Flutter app uses the same components, all named `SD…`. A gap is filled in the kit, for every app |
| The app owns its look | Colours, text styles and theme live in `core/theme/`, handed over as an `SDTheme` on `ThemeData.extensions` |
| Material | `package:material_ui/material_ui.dart`, never `package:flutter/material.dart` |

## 6. What may go in the kit

`packages/mobile-system-design-kit/docs/rules/COMPONENTS.md` is the authority. In short: a component takes every word as a parameter and imports nothing from an app. One that cannot stays in the app and composes the kit's pieces.

## 7. Code rules

- **No business logic in views.** View state and orchestration (state machines,
  save/export/delete flows, filtering) live in a controller; views watch state and
  call controller methods. Dialogs and snackbars stay in the widget.
- **Every action logs, and it logs the DATA with it.** Every API call, every tap,
  every submit: a line going in with what was sent, a line coming out with what came
  back. `"Sync failed"` answers nothing; `"Sync failed — {collection: attacks,
  pushed: 12}"` does.
- **Every `catch` logs before returning its substitute** — wherever it sits, not
  just in controllers. A block that turns a failure into `null`/`false`/an enum
  holds the only copy of what went wrong. Log the **full error object and the
  response**, never a hand-written string: an exception's `code`/`details` and a
  call's body are exactly what is needed and exactly what a `toString()` throws away.
  - **Catch the broadest error type, not just the exception type.** In Dart,
    `on Exception` lets every `Error` subtype (`StateError`, `TypeError`, a failed
    cast) through untouched *and* unlogged — the unexpected ones, precisely.
  - **Successes are logged too**, so an empty console means nothing ran rather than
    everything worked.
  - **No closure-taking log wrapper** (`logger.guard(action)`): a combinator hides
    the flow. Plain inline try/catch, every time, even though it is more verbose.
  - Two narrow exemptions: a widget re-catching what its controller already logged
    (say so in a comment), and a user cancellation, which is not a failure.
  - **This rule exists because three features failed silently at once**: an API
    answered every call 401 and the app said "no data", a backend call was refused,
    and neither left a line anywhere. A caught error is invisible by construction.
- **Analytics goes through one typed class**, a method per event, so the full
  inventory of what we send is one file. Never call the SDK directly and never type
  an event name at a call site. Events sit next to the matching log line in a
  controller, never in a view's build. Sensitive data never becomes a parameter.
- **Crash reporting goes through one reporter class**, alongside the log line that
  serves the debug console. `domain/` stays pure — report from the layer that catches.
- **The entry point holds the entry point and nothing else.** Startup work lives in
  a `Bootstrap` class, so the entry point reads as a list of what happens rather
  than how.
- **`Bootstrap` guards each step separately, never the whole function.** Its
  concerns are independent, and one try around all of them lets the first failure
  skip everything after it — including the crash reporting that would have named it.
  **Crash reporting initialises first**, so it is up before anything else can fail.
  Anything here runs before the app starts, where an unhandled throw does not show
  an error screen — it stops the app from starting at all.
- **Extract specialised logic on its FIRST use, not its second** — date and duration
  math, parsing, formatting, axis arithmetic, filename building. A view's job is
  layout and a controller's is orchestration, so a calculation inside either is in
  the wrong place whether or not anything else needs it yet. Shared → `core/utils/`;
  real domain logic → the feature's `domain/services/`.
- **Anything shared gets extracted; the second copy is the trigger**, not a later
  cleanup. Duplicated UI becomes a widget, duplicated logic becomes a `*Utils`
  method. Same in tests: shared setup and navigation helpers live in `test/helpers/`,
  never re-declared per file.
- **A widget used by more than one feature moves to `core/widgets/` immediately** —
  and that is the only `widgets/` folder in `core/`. Otherwise the importer reaches
  into another feature's `presentation/` and breaks the dependency rule. A shared
  widget may import a feature's `domain/` or `providers.dart`; feature → feature
  `presentation/` is never allowed.
- **One subject, one utility class.** All date and time arithmetic in one place, not
  a second date-shaped class — two classes is how the same call site ends up
  computing midnight two different ways.
- **Constants live in their own `*Constant` class**, never bolted onto a model,
  entity, controller or view: a number a class does not itself use is not that
  class's business. Cross-cutting → `core/constants/` (free limits, every
  preferences key so a collision between two features is visible rather than
  silent, sync and export constants). The exceptions: a component's own intrinsic
  size, a canonical empty instance of a type, and a constant inside the algorithm
  that *is* the class.
- **Never use implicit types (`var`/`auto`).** Explicit types everywhere,
  `final`/`const` where possible — it keeps reviews clear and prevents silent
  inference bugs.
- **No standalone top-level functions** — every function lives on a class. The one
  sanctioned exception is a widget's own `.show()` extension and the low-level
  presenters it calls.
- **No `_buildX()` helper methods for UI.** A `Widget _buildHeader()` inside a
  `State` is a fake split — the framework cannot scope the rebuild. Extract a real
  widget class.
- **Small components, extract at ~80 lines.** Composition over config flags: two
  booleans selecting three looks should be one enum prop.
- **Split big presentation files** into siblings joined by the language's
  partial-file mechanism, named `<main_file>_<part>.<ext>`. One folder per screen.
- **Declarations first, blank line, then logic.** No declare-run-declare.
- **Comments: short and plain, max 3 lines**, saying *why* not what. A multi-point
  comment is a bullet list, one `-` line per point — never a run-on `does X, and
  also Y, but watch out for Z`. If it needs a 4th line, the longer rationale moves
  into the doc comment of the function it belongs to.
- **Shared navigation lives in one `NavigationUtils`.** A plain "push this route"
  belongs at its call site; a move with a *rule* attached — an order of screens, a
  condition deciding where the user lands — goes in `NavigationUtils`, so the second
  caller cannot reimplement it without the rule.
- **Every user-facing string goes through the i18n files**, all locales, every time.

---

## 8. Layout and UI primitives

- **One class owns every inset, `AppPadding`**: gutter, list gap, section gap, top and bottom of a screen. No widget and no screen adds its own.
- **A raw number is never typed**: `SDSpacingConstant` and `SDDimension` name it.
- **Bars, lists, search, sheets, messages, empty states and waiting are the kit's.** `docs/rules/DESIGN_SYSTEM.md` in migraine-tracker or reseller-studio shows how an app writes down what it adds on top.

## 14. Data and schemas

- **Never put two kinds of record in one table or collection.** Each entity gets its
  own, on both sides. No shared table with a `type` column standing in for three
  schemas. The one sanctioned exception is bookkeeping that is not a user record
  (tombstones), and it says so.
- **Never edit a schema version in place once any database has run it — bump
  instead.** A column renamed in an "unshipped" version left a dev device stuck at
  that version with the old column and no step that would ever fix it; every insert
  then died. **"Unshipped" means no database anywhere has run it, and your own
  simulator counts.** The undo migration *recreates* the table rather than renaming
  back, because nothing records what the intermediate version looked like.
- **Test every schema change with a migration test.**
- **The source of truth for user data is on-device; the cloud is a synced copy,
  never the only copy.**
- If records are scoped by an owner id: **every query must filter on it** (rules
  cannot be evaluated over a whole collection), and **one class builds every
  reference** to those collections, with no method that omits the filter.
- **Security rules: `read` gets its own rule; never fold it into `allow read,
  write`.** A query has no single document, so the backend proves it safe from the
  query's own filters — and that proof only works when the read condition is a plain
  constraint on a field. One combined rule needs a disjunction to cover creates,
  which leaves a branch constraining nothing: **every query is denied while writes
  still succeed**, and a permission error on a read looks identical to rules that
  were never deployed. Run the real rules against an emulator in CI.
- **Check both directions of ownership on a write**: the stored document *and* the
  incoming one. Without the second, a user can rewrite the owner id and plant a
  record in someone else's account.
- **Indexes and rules deploy together.** A missing composite index fails at runtime,
  not at build. A test can prove the files are right; it can never prove the project
  has them.
- **Local change tracking is a counter, not a timestamp.** Whole-second storage means
  an edit in the same second as the push before it looks unchanged and silently never
  syncs; a counter also survives the clock stepping backwards.
- **Mark synced only after the server confirms, and pull before pushing.** A kill
  mid-pass must cost a re-push, never a lost record. A payload that will not decode
  is counted and skipped, never retried forever — one bad record must not wedge every
  later one behind it. Each collection keeps its own cursor.
- **A payload codec refuses only versions NEWER than it knows, never merely
  different**, and ignores fields it does not recognise. Otherwise the first bump
  orphans every record already uploaded, and an added optional field stops two builds
  in the wild reading each other.

## 15. Backend

- **Fail open on anything that can lock the user out.** A force-update gate blocks
  only on an explicit flag against a strictly newer build; offline, a missing record,
  an unreadable field or a malformed link must all let the user in.
- **Compare versions segment by segment as numbers, never as strings** — `"1.10.0" <
  "1.9.0"` is true for a string.
- **Functions are idempotent, log structured JSON, and fail loud** on upstream
  errors (retry with backoff). Never silently skip a cohort.
- **Group before fanning out to a paid API** — one call per cell, never per user —
  and dedupe user-visible pushes with an explicit window.
- **One upstream provider per kind of data, backend included.** Two providers let the
  alert that wakes a user at 3am disagree with what the app shows them at breakfast.
- **A key that signs upstream requests never ships in a binary.** The app asks the
  backend; the backend asks the vendor. Everything in the app still depends on the
  repository interface, so the swap is a data source, not a rewrite.
- **A proxy concentrates quota**: what used to be per-device calls now all land on
  one key. Anything the app can reach must be rate-limited, or one caller burns the
  month. Ask for what you need in **one** request where the vendor bills per call
  rather than per dataset, and cache the two shapes under different keys so one can
  never be served the other's entry.
- **Every field below the top level is optional, on both sides of the wire.** A
  missing reading is an absent row, never a row reading "—".
- **An unknown enum code maps to null, never to a wrong neighbour.**

## 16. Privacy, secrets and destructive actions

- **Local-first, account optional.** Every feature that can work without an account
  does.
- **Never read secret files** — see section 3. Writing to them (a setup script
  creating them from templates) is the one thing that should touch them.
- **Analytics carries usage only**, never the sensitive fields the product exists to
  hold.
- **Two destructive actions, deliberately separate**: "delete all data" clears the
  records but **keeps the account** (someone clearing history usually wants to carry
  on, and losing the account would unbind their subscription), and "delete account"
  is the whole teardown. The auth user is deleted **last** — delete it first and
  every remaining step is unauthorised, leaving records nobody can reach.
- **Anything that persists a copy of user data inherits the wipe's obligation.**
  Past exports on disk, an app-group cache feeding a home screen widget — "delete
  everything" that leaves a copy behind is a lie about what it did.
- **A long destructive action shows progress, spinner and percentage both** — a row
  that only spins cannot tell slow from stuck. **Count fixed steps, never records**:
  counting rows means discovering more work mid-run, and a bar that jumps backwards
  reads as a bug even when the run is fine. A step added means moving the constant in
  the same change, with a test asserting the count is reported 0..steps with nothing
  skipped or repeated.
- **The privacy policy is a deliverable that moves with the code.** Adding a data
  flow means editing it **before the feature is called done** — a new synced
  collection, a new analytics parameter, a new third-party SDK. Nothing enforces
  this, which is why it is written down. Two claims must never soften: say exactly
  how far the encryption goes (if the server holds the key, it is not end-to-end and
  no wording may imply otherwise), and list the analytics and crash SDKs you actually
  ship — mine said "no third-party analytics" for months after they shipped.

## 17. Testing

- **Name the four things that must be tested, in priority order**, in
  `docs/rules/TESTING.md` — the pure-logic engine users pay for, migrations, the
  backend's edge cases, and the entitlement gating that proves a free user's tree
  holds no paid data. Everything else is negotiable; those are not.
- **Shared setup lives in `test/helpers/`**, never re-declared per file: one
  `pumpApp` that pins the view to the design size, passes the real theme, and pins
  the glass capability gate on — plus a fakes file per subsystem that would otherwise
  reach the network.
- **Override every provider that fires on app start.** Without the fakes, a widget
  test reaches for the network, a spinner renders, and every settle waits out its
  full 10-minute timeout — the suite went from 30 seconds to 10 minutes.
- **A finder matches widgets the user cannot see.** Where visibility is the thing
  under test, assert on the concrete widget that draws it.
- **If tests are ever suspended for a redesign, the suspension is written down with
  what it does NOT cover** (analysis still passes with zero findings; non-UI tests
  stay honest) **and with an end condition.** Don't let it quietly become permanent.

## 18. Commands, tooling and release

- **The scripts are shared, not written per app.** Add
  `https://github.com/DAMHONGDUC/script-tools` as a submodule at
  `packages/script-tools` and a root `Makefile` (`PLATFORM := flutter`,
  `SCRIPT_TOOLS := packages/script-tools`,
  `include $(SCRIPT_TOOLS)/common/commands.mk`); `make help` lists the commands.
  `docs/rules/COMMANDS.md` is the only place this app documents them.
- **A missing command is added to script-tools** (a `flutter/<verb>_<object>.sh`
  plus one line in `commands.conf`), never as a script in the app repo.
- **Exactly two setup entry points**: the normal one, and the one that also clears
  the native build cache (which costs a full cold build, hence separate). Setup
  **wipes first, unconditionally** — it is the one answer to "it built yesterday and
  not today". Don't add a third clean-shaped command.
- **Config comes from gitignored env files via build-time defines, read through ONE
  `AppEnv` class** — the only place the environment lookup may appear. Everything
  else, generated config included, reads `AppEnv.*`.
- **A dev seed fills EVERY table**, and anything that is not a table (a read-only OS
  data source) gets a generated fake behind a non-production guard, because that data
  does not exist on a simulator and an empty read is indistinguishable from a refusal.
  Derived ids come from the real derivers, never a fresh UUID: a random id is a row no
  real writer could ever match, which is what idempotence depends on.
- **Version and build number are edited in the version file, never passed as a
  flag** — a build whose version exists nowhere in git is one the repo cannot account
  for. CI bumps by **rewriting the file** and pushing that commit **after** the upload
  succeeds: a bump commit with no build is a gap in the numbering, a build with no
  commit is the failure the rule exists to prevent.
- **The archive step must carry the same build-time defines as a local run.** An IDE's
  own archive action cannot pass them, and the resulting crash names nothing to do
  with the missing flag — which is why the build goes through a script, and why CI
  shells out to that same script instead of the plugin's built-in build step.
- **Clear the output folder before building.** Two environments writing the same
  filename to the same folder makes a leftover artifact indistinguishable from the one
  just built — and they carry different keys.
- **Upload debug symbols after the store upload, best effort** — every failure there
  is a warning, not a raise: the build is already up, and missing symbols are
  something to fix rather than a reason to re-cut a release.
- **Keep a pipeline diagram** (`docs/release/PIPELINE.md`) and keep every credential
  out of the repo, listed in `docs/rules/PENDING_SETUP.md`.

---

## 19. Deliverable for this first session

1. `PLAN.md` — the product spec from section 0, expanded with me, ending in the
   numbered list of product non-negotiables everything else cites.
2. `CLAUDE.md` — index + routing table + the "always" rules, nothing more.
3. `docs/rules/` — `COMMANDS.md`, `CODE_STYLE.md`, `DESIGN_SYSTEM.md`, `TESTING.md`,
   `PRIVACY_AND_SECURITY.md`, `DECISIONS.md` (empty but present), plus whatever this
   stack needs (`TECH_STACK.md`, `BACKEND.md`, `DATA_AND_SYNC.md`, `PENDING_SETUP.md`).
4. `docs/rules/DESIGN_SYSTEM.md` — how this app consumes the package: the one import,
   the palette-stays-here rule, and a pointer to the kit's own rules.
5. `docs/rules/PENDING_SETUP.md` — everything unconfigured (keys, IDs, products), so
   "it doesn't work" has one place to look first.
6. Both submodules added, and the app analyzing with them.
7. Commit each doc file per section 1's rule, then stop and show me the routing table
   before writing product code.
