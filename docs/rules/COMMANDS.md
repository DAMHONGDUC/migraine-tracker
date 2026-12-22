# Commands, tooling and scripts

Read before running, building, seeding or deploying. `make help` lists the commands; `packages/script-tools/README.md` explains the shared set and the `env_assets/` layout. This file holds what is particular to this app.

- **The scripts live in the `packages/script-tools` submodule**, shared by every app. Never edit one from here, and never add a second copy: commit it on the submodule's `main`.
- **App facts live in the app**: `sd_ios_app(...)` in `ios/fastlane/Fastfile`, `script-tools.properties`, `env_assets/`.
- **The flavor is part of the name** (owner's rule): a prod release or deploy is typed, never a flag or a default.
- **`git clone --recurse-submodules` is not optional**: recover with `git submodule update --init --recursive`.
- **Melos 6 only bootstraps the packages**, for CI. `melos.yaml` says why not 7 or 8.

## Setting up and everyday work

| Command | What to know here |
|---|---|
| `make setup` | Always wipes first: the one answer to "it built yesterday and not today". It puts each submodule on its `main` and fast-forwards it, so commit a moved gitlink on purpose |
| `make setup-deep` | Also clears this project's DerivedData, at the cost of a cold build. For a failure the code cannot explain, mostly after a native dependency moved |
| `make setup-env`, `make check-env` | Create `env_assets/` with blank templates; name what is missing, never a value |
| `make env-<flavor>` | Installs that flavor's native files, `functions/.env` and fastlane's; `env.json` is read in place |
| `make run-<flavor>` | Debug, with that flavor's config |
| `make test TEST=<path>` | Only what changed (owner's rule). The whole suite is not how a change is checked |
| `make analyze` | Zero findings, exactly what CI runs. A release does not run it |
| `make gen` | After editing Drift tables or ARB files. Off the shared list, still runs. A release does not run it either |
| `make pull` | Every submodule, then the app, fast-forward only. It never commits |
| `make push` | **The owner's command: a session never runs it** |
| `cd functions && npm run build && npm test` | After touching Cloud Functions |

- **CI follows the submodules' `main`, not the pinned gitlinks**, so a laptop and a runner build the same kit. The price: no build is reproducible from its commit alone.
- **`make env-<flavor>` changes `ios/Runner/Info.plist`, which is tracked.** Its Google sign-in URL scheme belongs to one Firebase project, so it changes with `GoogleService-Info.plist`; if the two disagree the build is fine and the sign-in callback never arrives. CI rewrites that one scheme from the plist it wrote.
- **A changed `functions/.env` reaches the backend on the next deploy**, not before.
- **Config is read through `AppEnv` only** (`lib/core/env/app_env.dart`), the one place `String.fromEnvironment` appears.

## Building the IPA

`make release-ios-<flavor> ONLY=build`. **It builds and nothing else**: uploading is fastlane's job, and a release reaches it through the lane.

- **Both export `app-store`** — both are meant for TestFlight, and that is the
  only method App Store Connect accepts.
- **It wipes `build/ios/ipa` first.** Both environments write the same filename
  to the same folder, and they carry different Firebase and RevenueCat keys, so a
  leftover IPA is indistinguishable from the one just built.
- **Version and build number are edited in `pubspec.yaml`, never passed as a
  flag.** `--build-number` still passes through, but using it ships a build whose
  version exists nowhere in git. The script prints the version it is about to
  build, so the number is confirmed before the upload rather than after the
  rejection.
- **One bundle id (`app.dd.migraine.tracker`) serves both**, so dev and prod land
  in the SAME TestFlight app and the build number is all that tells them apart —
  and App Store Connect refuses one it has seen from either. Separating them
  means a real flavour setup: a second bundle id, its own App Store Connect
  record, its own Firebase iOS app, its own RevenueCat app. Not worth doing while
  both `env_assets/*/env.json` point at the same Firebase project.
- **Why the script exists**: Xcode's Product > Archive cannot pass
  `--dart-define-from-file`, so an archive made that way carries empty config and
  crashes with `[core/no-app]`, which names nothing to do with the missing flag.

## Releasing to TestFlight

### `make release-ios-dev` / `release-ios-prod`

| # | Step | What it is |
|---|---|---|
| 1 | `prepare_env.sh <flavor>` | The flavor's real config into the tree |
| 2 | `fastlane beta flavor:<flavor> bump:true` | Build, sign, upload |

- **The backend is its own command**: `make deploy-be-<flavor>` first, when rules, indexes or functions changed.
- **Nothing in the release pipeline names an app** (owner's rule) — not
  `release_ios.sh`, and not the shared Fastfile either — both live in
  script-tools. The flavour is an argument and every path is one any Flutter
  app already has. What the app *is* — its team, its
  targets, their bundle ids and entitlements — arrives through the single
  `sd_ios_app(...)` call in `ios/fastlane/Fastfile`, and that file holds nothing
  else.

- **The config goes in before the lane checks it.** `verify_flavor_config` compares `GoogleService-Info.plist` with the flavor.
- **`setup` is NOT inside the release** (owner's rule): a release builds the
  tree as it stands. The wipe-and-regenerate cost a cold build on every release,
  including the ones from a tree that was already good. Restoring a tree is its
  own decision — `make setup` first, then release. The consequence is
  yours to carry: a release from a half-generated tree now builds that tree.
- **One command per environment, like the deploys it wraps.** A prod release is
  typed, never a flag on a shared command.
- **It runs start to finish without asking.** The lane signs in with an App Store Connect API key, so there is no 2FA prompt. Typing `prod` is the whole guard.
- **Every guard stays**: the lane refuses a build number App Store Connect has seen, and `bundler` is checked up front.
- **`bump:true` rewrites `pubspec.yaml` but a local run does not commit it**
  (`if bump && is_ci`), so the script says so on the way out. Commit that number
  by hand after the upload.

### `make release-ios-<flavor> ONLY=upload`

The recovery path when the build succeeded and the upload did not — a dropped
network, an expired token, a rejected binary. It takes the IPA already in
`build/ios/ipa` and runs `fastlane upload`, which **builds nothing, bumps
nothing and signs nothing**: any of those would produce a different binary and
leave the one on disk still unuploaded.

- **The build number comes from `pubspec.yaml`**, which is what the binary
  carries — `beta` writes it there before the build. The lane refuses when
  TestFlight already has that number, because then the IPA either went up
  already or needs rebuilding.
- **The flavor is still checked against the tree** (`sd_verify_flavor_config`), so
  an upload cannot label a prod binary `dev` after a `make env-<flavor>` switch.

### The lane itself

`cd ios && bundle exec fastlane beta flavor:prod` — the same build, plus signing,
export and upload. **Fastlane never archives**: it shells out to
`build_ipa.sh`, because `gym` cannot pass `--dart-define-from-file` and an
archive without it is the crash above. Do not "simplify" the lane into
`build_app`.

- **Every build carries a "What to Test" note naming its flavour** — exactly
  `dev - 1.0.0 (2)` — because one bundle id serves both and TestFlight would
  otherwise list a dev build and a prod build with only the number between them.
  `notes:` (the workflow's optional *One line for testers*) adds a second line
  when it is given. Supplying a changelog makes pilot wait for the build to
  appear in App Store Connect — a couple of minutes, not the full processing —
  before it bails.
- **The release is a manually triggered workflow** (`release-ios.yml`,
  `workflow_dispatch`), runnable from any branch — but GitHub lists a
  `workflow_dispatch` entry only once its file is on the **default** branch. The
  bump commit goes back to the branch chosen, so a protected `main` rejects it
  and the job fails with the build already up.
- **CI bumps the build number by rewriting `pubspec.yaml`**, never with
  `--build-number`, and pushes that commit only **after** the upload succeeds.
  The rule protects that the number exists in git, not that a human typed it. It
  takes `max(pubspec, TestFlight) + 1`, because App Store Connect refuses a
  number it has seen from any branch. That commit also carries the design
  system's gitlink and names its commit in the message — a gitlink appears in
  neither `git log --oneline` nor a GitHub commit list, which is exactly where
  someone looks to ask what shipped. With `bump` off, nothing records the design
  system either.
- **Manual signing is applied on CI only**, in the throwaway checkout: a runner
  has no Apple ID in Xcode, while a developer's Mac keeps automatic signing and
  never sees the pbxproj edit. `match` runs `readonly: true` there; the
  certificate is minted once from a real Mac by `fastlane certificates`, because
  a runner allowed to create them burns Apple's limit of three one failed job at
  a time.
- **The flavor is checked against the config in the tree before anything else**
  (`verify_flavor_config`). `flavor:` selects `env_assets/<flavor>/env.json` and nothing
  more; which Firebase project the app talks to comes from the native files
  `make env-<flavor>` copied in, and nothing links the two — so `make env-dev`
  followed by `beta flavor:prod` uploads an app that runs perfectly and writes
  into the wrong Firestore. The lane compares `GoogleService-Info.plist`'s
  `PROJECT_ID` against the flavor's alias in `.firebaserc` (the same file
  `firebase deploy` reads, so there is no second list), its `BUNDLE_ID` against
  the app's, its `REVERSED_CLIENT_ID` against the scheme in `Info.plist`, and
  `FIREBASE_APP_ID_IOS` against `GOOGLE_APP_ID` when it is set. Nothing here
  opens `env_assets/` (hard rule 13). Run it alone with `fastlane preflight
  flavor:dev|prod`.
- **Entitlements are checked against the installed profiles before the build**
  (`sd_verify_profile_entitlements`). Xcode enforces the same rule but only once the
  target has compiled, so a profile minted before a capability existed costs
  three and a half minutes to say so. Key presence only, never values —
  `aps-environment` is `development` in the entitlements file and `production` in
  an App Store profile on purpose. A profile it cannot read is a warning and a
  skip: the guard exists to explain a build that was already going to fail, never
  to be the reason a good one does not go out.
- **`fastlane certificates` reuses an existing profile; `certificates force:true`
  regenerates it.** Adding a capability to an App ID does not touch a profile
  Apple already issued, and CI's `readonly: true` match can only install what the
  certificates repo holds — so a new capability reaches a build only through the
  `force` run. It regenerates profiles alone, so the limit of three is not in
  play.
- **The lane writes `ExportOptions.plist`, not Flutter.** `--export-method` makes
  Flutter generate one mapping the main bundle id only (multi-target is a TODO in
  its own source), so the widget extension gets no profile and `exportArchive`
  fails after the whole build. `build_ipa.sh` drops its own `--export-method`
  when a caller passes a plist; Flutter refuses both together.
- **dSYMs go to Crashlytics best effort**, after the upload — bitcode is gone so
  nothing else sends them, but by then the build has shipped, so every failure
  path warns rather than raises. Two fastlane defaults do not hold here: the
  `Pods/` binary path (Firebase is SPM) and `gsp_path` (the plist is gitignored).

### Rehearsing without building

`cd ios && CI=true bundle exec fastlane preflight` — the release lane's first
three minutes and none of the twenty-five after: API key, build number, `match`.
Add `flavor:dev` or `flavor:prod` to check the env config in the tree as well;
without one it is skipped rather than defaulted, so a rehearsal on a dev
machine does not fail over a question nobody asked.
Every credential failure this pipeline has hit surfaces here in seconds.

**`CI=true` is the point** — without it the lane skips `match`, the half most
likely to break. Reproduce the runner exactly by also clearing the variables
whose secrets do not exist: `CI=true MATCH_GIT_BEARER_AUTHORIZATION= bundle exec
fastlane preflight`. An empty variable is not an absent one, and that difference
was a whole afternoon.

### Keychains

- **`setup_ci` runs on a real runner only — `runner?`, never `is_ci`.** `is_ci`
  is true on any machine with `CI` set, including a Mac rehearsing with
  `CI=true`, and there `setup_ci` creates `~/Library/Keychains/fastlane_tmp_keychain-db`,
  adds it to the keychain **search list**, and never removes it — a runner is
  discarded whole, a laptop is not. `match` then imports the shared certificate
  into it, so the same certificate lives in two keychains and `security
  find-identity -v -p codesigning` reports **four** "Apple Distribution"
  identities where there is one certificate (an identity is a certificate/key
  pair, and either copy pairs with either). Each is one more key codesign can
  stop and ask about at `exportArchive`. `runner?` reads `GITHUB_ACTIONS`, so the
  rehearsal still runs match — readonly, into the login keychain — and leaves
  nothing behind.
- **Clean up a keychain an older run left**, if `security list-keychains` still
  names one:

  ```sh
  security list-keychains -d user -s ~/Library/Keychains/login.keychain-db
  security default-keychain -s ~/Library/Keychains/login.keychain-db
  security delete-keychain ~/Library/Keychains/fastlane_tmp_keychain-db
  ```

  **The middle line is not optional, and leaving it out is worse than not
  cleaning up at all.** `list-keychains -s` rewrites the user search list *and
  clears the default keychain*: `security default-keychain` then answers "A
  default keychain could not be found", Xcode logs `DVTDeveloperAccountManager:
  Failed to load credentials … DVTSecErrorDomain Code=-25307`, and automatic
  signing can no longer fetch a profile on a machine that worked ten minutes
  earlier. `login.keychain-db` must be named in the first line or nothing signs
  at all; `System.keychain` is in the system domain and is untouched.
- **A local `beta` that stops at a codesign keychain prompt has failed, not
  paused.** The dialog is raised by `exportArchive`, which runs *after* the
  archive is built, so the four minutes are already spent:
  `build/ios/archive/Runner.xcarchive` exists and `build/ios/ipa` stays empty.
  Denying it surfaces as `errSecInternalComponent`, which names the Security
  framework and not the key. Fix it once per machine with `security
  set-key-partition-list -S apple-tool:,apple:,codesign: -s -k <login password>
  ~/Library/Keychains/login.keychain-db` (`README.md` has the copy-pasteable
  form). **It comes back after every `fastlane certificates` run** — each import
  adds another copy of the certificate with a fresh ACL. CI is unaffected:
  `setup_ci` builds a throwaway keychain and `match` sets its partition list.
- **Fastlane's gems install into `ios/vendor/bundle`, never the system Ruby.**
  `cd ios && bundle config set --local path vendor/bundle` once per machine, then
  `bundle install`. Homebrew's Ruby keeps its gem files read-only, so a plain
  `bundle install` dies on `Permission denied @ rb_sysopen … rdoc_plugin.rb` — an
  error naming a file nobody asked for rather than the directory it could not
  write. **`ios/.bundle/` and `ios/vendor/` are gitignored**, so the config never
  reaches CI, which pins Ruby 3.3 through `ruby/setup-ruby` and resolves gems its
  own way.
- **Local `beta` differs from CI in two ways.** `match` and the manual-signing
  switch are both inside `if is_ci`, so a developer's Mac signs automatically and
  never touches the shared certificate; and `commit_build_number` is `if bump &&
  is_ci`, so `bump:true` rewrites `pubspec.yaml` locally but does not commit it.
  Commit that number by hand after the upload.

The pipeline as a diagram is `docs/release/PIPELINE.md`; every credential is
`docs/release/CREDENTIALS.md`; what is still missing is `PENDING_SETUP.md`.

## The app icon

`make icon` — one source PNG to every icon the app ships. Reads
`assets/images/app_icon.png` **and nothing else**: no generated intermediate
stands between the artwork and the output, because two files that can disagree
means the one pubspec reads is the one nobody looks at.

| Step | What it writes |
|---|---|
| `flutter_launcher_icons` | every iOS and Android launcher size, from `assets/images/app_icon.png` |
| `round_icon_corners.dart` ×3 | `LaunchImage.imageset` at 112/224/336px, corners baked into the alpha |
| `round_icon_corners.dart` ×5 | `drawable-<density>/launch_image.png` at 112/168/224/336/448px |

`make icon STRIP=1` — erases the image generator's watermark
from `assets/images/app_icon.png`, in place, via a temp file. **Its own command
on purpose**: the watermark belongs to the artwork, so it is stripped once when
a new image arrives, while the icons are regenerated many times after. Run it
first, check the corner at full size, then run `make icon`.

- **It is a command, not a script, because it is typed on its own** — a new
  icon is a thing a person decides to do, like `make env-<flavor>`. Nothing in a
  release reaches it.
- **Every step reads the same one file**, so there is no order to get wrong and
  nothing to keep in step by hand. The source is checked before any step runs,
  so a missing original fails at the start rather than halfway.
- **The launch icons are rounded here and nowhere else.** A storyboard image
  view cannot clip, so the mask has to be in the alpha —
  `docs/guides/APP_ICON.md` has the reasoning and the per-file commands.

## Firebase

`make deploy-be-dev` / `deploy-be-prod` — firestore rules and
indexes, then the functions, after running the functions' own tests. Takes an
optional `ONLY=rules` or `ONLY=functions` to do half of it:
`make deploy-be-dev ONLY=rules`.

- **The environment is a `.firebaserc` alias, not an `env_assets/*/env.json` file.** The
  alias resolves to a project id, and the project id is what picks the
  functions' config (`functions/.env.<project-id>`) and their secrets — so
  naming the environment is the whole of the switch. A missing alias fails with
  `firebase use --add` rather than with a CLI error naming neither.
- **One command per environment, never one command with a flag.** A prod deploy
  has to be *typed*, so it can never be inherited from whatever `firebase use`
  was last left pointing at. For the same reason the script passes `--project`
  on every deploy instead of running `firebase use` itself: switching the active
  project would silently redirect the next bare `firebase deploy` by hand.
- **Rules and indexes always deploy together** (`--only
  firestore:rules,firestore:indexes`): a missing composite index fails at
  runtime rather than at build, so shipping one without the other is a live
  breakage.
- **It prints the resolved project id and does NOT ask** (owner's rule). Typing
  the environment is the decision; a second question the same hand answers every
  time protects nothing and breaks every unattended run. `dev` and `prod` may
  still be the SAME project, so `make deploy-be-dev` can be a production deploy
  under another name — the script prints the id and warns when the two aliases
  match, which is what makes a wrong destination visible. Splitting the projects
  is `docs/guides/FIREBASE_PROJECT.md`; the warning disappears once the aliases
  differ.
- **Both `npm run build` and `npm test` are optional** (`has_npm_script` in
  `flutter/lib/common.sh`, which asks `npm pkg get`). These scripts are shared with
  backends that define neither, where `npm test` fails with "Missing script:
  test" — a message that reads as a broken checkout rather than as a check that
  does not apply. A skipped one says so on its own line; it never passes
  silently.
- **`firebase.json`'s functions predeploy calls `tsc` directly, never `npm run
  build`.** The standalone Firebase CLI is a pkg snapshot bundling its own Node
  and npm 8.19.4; that npm crashes inside `promiseSpawnUid` reading
  `process.stdin`, which a snapshot does not have. It looks like a broken build
  script — `tsc` even prints first — but the same command by hand succeeds. Don't
  put npm back.
- `firebase emulators:start` — test functions locally; never test cron against
  production. **Needs a JDK on PATH** (11+): the Firestore emulator is a Java
  program, and macOS ships `/usr/bin/java` as a stub whose only job is to say
  Java is missing, so it looks like a broken PATH — and it lands *after* the
  TypeScript tests pass, which reads as the tests having broken something. `sdk
  install java 21.0.12-tem` with SDKMAN. Only the emulator needs it.

## The dev seed

**It fills EVERY table, and health with it** (owner's rule). `DevSeedService`
covers attacks and their weather snapshots, medications, reminders, exports,
`DailyWeather` and `AppNotifications`. `SyncTombstones` is filled by *deleting* a
few of the rows it just wrote — the only way a tombstone is ever made.

- **Five rows, not a hundred** (owner's numbers): 5 attacks, 5 medications, 2
  reminders, 5 exports, in `DevSeedService.attackCount` and its siblings. A
  hundred answered "what does this look like full" and never "what does a real
  user's first month look like", and made every screenshot unreadable. The
  crowded-reminder medications went with it — at two reminders there is nothing
  to crowd.
- **Three shapes are forced rather than rolled**, because at five rows a
  per-row chance seeds nothing: exactly one attack is weatherless (the offline
  case the backfill queue exists for), exactly
  `DevSeedService.lockedAttackCount` (2) land more than 90 days back so History
  always reaches past three months, and the rows the
  tombstone step deletes are written on top of the counts above, so no list is
  left short. What the seed can no longer promise is a spread of every enum
  value — the tests assert what holds at any size, not the RNG.
  - **The locked two are a surplus like the tombstones', not a slice of the
    five**: `seededAttackCount` is 7 on the device and the readable list still
    holds the owner's five, which every other screen is sized against. They are
    also kept out of `_seedTombstones`, which deletes the tail of the list it is
    handed — a locked row deleted again is the one thing seeding it was for.
  - **Two, not one.** One blurred row reads as a glitch on that row; two read
    as a rule. They land on distinct days, `_lockedDaysPastWindow` (5) to 35
    days past the window, and none of them is the weatherless one — that shape
    belongs on a row a free user can actually read.
  - **`DailyPressure` now reaches the oldest attack** rather than stopping at
    the 2200h scatter window, so buying premium reveals an old attack with its
    weather behind it instead of a gap.
- **`DailyWeather` is what changes what you can see.** It is the correlation's
  denominator (hard rule `DailyPressure`), so without it the pressure card can only say "what share of my
  attacks fell during drops" and never "am I more likely to attack when it
  drops". Seeded days that ended in an attack are biased to drop, so
  `PressureBaseline` has two sides that differ.
- **Notification ids come from the real derivers**
  (`AppNotification.reminderOccurrenceId` / `.pressureAlertId`), never a UUID: a
  random id is a row no real writer could match, which is what hard rule 16's
  idempotence depends on.
- **Apple Health is NOT seeded** (owner's call). HealthKit is read-only and
  nothing it returns is persisted, so there is no table to fill — and the
  `DevSeededHealthRepository` that stood in for it is **gone**, with
  `devHealthSeedProvider` and `PrefsKeyConstant.devHealthSeed`. It generated
  nights and steps on the Simulator, where real reads come back empty, so a dev
  build could be showing invented sleep — harder to trust than an honest empty
  card. **Health is the one source the app does not own, so it is the one the
  seed does not invent**; check those cards on a device.
  `healthRepositoryProvider` therefore has no branch in it: it is
  `HealthKitRepository`, always.

## Writing a script

A new command is a script in script-tools plus one line in its `commands.conf`, committed there. `packages/script-tools/docs/` has the rules.
