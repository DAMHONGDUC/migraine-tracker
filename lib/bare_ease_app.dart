import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'core/analytics/app_analytics.dart';
import 'core/bootstrap/startup_error_gate.dart';
import 'core/env/app_env.dart';
import 'core/l10n/locale_provider.dart';
import 'core/logging/crash_reporter.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_scroll_behavior.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/dismiss_keyboard_on_tap.dart';
import 'features/alerts/providers.dart';
import 'features/app_config/domain/entities/installed_app_version.dart';
import 'features/app_config/presentation/widgets/blocked_account_gate.dart';
import 'features/app_config/presentation/widgets/force_update_wrapper.dart';
import 'features/app_config/presentation/widgets/remote_error_gate.dart';
import 'features/app_config/providers.dart';
import 'features/attacks/domain/entities/attack.dart';
import 'features/attacks/providers.dart';
import 'features/auth/domain/entities/auth_user.dart';
import 'features/auth/providers.dart';
import 'features/daily_log/providers.dart';
import 'features/home_widget/presentation/widgets/home_widget_tap_listener.dart';
import 'features/home_widget/providers.dart';
import 'features/notifications/presentation/widgets/notification_tap_listener.dart';
import 'features/notifications/providers.dart';
import 'features/premium/providers.dart';
import 'features/splash/presentation/widgets/fresh_install_gate.dart';
import 'features/sync/data/services/sync_write_through_service.dart';
import 'features/sync/providers.dart';
import 'features/weather/providers.dart';
import 'l10n/gen/app_localizations.dart';

/// The build tag, the device check, and the app under both.
///
/// Split from [_BaroEaseAppView] rather than wrapped inside it because the
/// gate's whole promise is that nothing reads the old environment's data until
/// the wipe has finished — and the effects below fire a Firestore read, a sync
/// and a weather write on their widget's first frame. Kept in one widget they
/// would run against the session being signed out.
class BaroEaseApp extends ConsumerWidget {
  const BaroEaseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final InstalledAppVersion? version = switch (ref.watch(
      installedAppVersionProvider,
    )) {
      AsyncData(value: final InstalledAppVersion value) => value,
      _ => null,
    };

    return SDDevWrapper(
      envName: AppEnv.flavor,
      // Empty until the platform channel answers, and 0 is what the provider
      // reports for a build number it could not parse — the tag leaves out
      // what nobody can vouch for rather than drawing `(0)`.
      buildName: version?.buildName ?? '',
      buildNumber: version == null || version.buildNumber == 0
          ? ''
          : '${version.buildNumber}',
      // The flavour, never `kDebugMode`: a TestFlight build of the dev flavour
      // is a release binary and is the one nobody can otherwise identify.
      visible: !AppEnv.isProd,
      // Inside the tag, so a build that is held at the dots still says which
      // build it is.
      child: const FreshInstallGate(child: _BaroEaseAppView()),
    );
  }
}

class _BaroEaseAppView extends HookConsumerWidget {
  const _BaroEaseAppView();

  /// The size every screen in this app was drawn at — an iPhone 14/15/16.
  /// What a window wider than this does with the extra room is
  /// `SDScreenScale`'s answer, not a second design.
  static const Size _designSize = Size(393, 852);

  /// Today's pressure reading, then the home-screen widget that shows it.
  Future<void> _recordPressureThenRedraw(WidgetRef ref) async {
    await ref.read(dailyPressureRecorderProvider).recordToday();
    await _redrawHomeWidget(ref);
  }

  /// The home-screen widget, best-effort.
  Future<void> _redrawHomeWidget(WidgetRef ref) async {
    try {
      await ref.read(homeWidgetControllerProvider.notifier).refresh();
    } catch (_) {
      // Already logged where it happened.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeControllerProvider);

    // One backfill pass per app start: attacks logged offline get their weather snapshot once back online.
    useEffect(() {
      unawaited(ref.read(weatherAttachServiceProvider).backfillMissing());
      return null;
    }, const []);

    // One pressure reading per day, attack or not — the denominator the correlation compares against. Fetches at most once per local day.
    useEffect(() {
      unawaited(_recordPressureThenRedraw(ref));
      return null;
    }, const []);

    // The evening nudge holds ONE occurrence, so every launch re-arms it — a repeat would fire on a day already answered.
    useEffect(() {
      unawaited(
        ref.read(checkInReminderControllerProvider.notifier).reschedule(),
      );
      return null;
    }, const []);

    // - Reminder notifications are derived, not recorded as they fire, so this catches up the ones that came round while the app was closed.
    useEffect(() {
      unawaited(ref.read(notificationsControllerProvider).materialise());
      return null;
    }, const []);

    // The alert half of the same catch-up.
    useEffect(() {
      unawaited(ref.read(notificationsControllerProvider).reconcileLastAlert());
      return null;
    }, const []);

    // A pressure alert arriving while the app is open: record it now, so the list has it before the user looks.
    useEffect(() {
      final StreamSubscription<RemoteMessage> messages = FirebaseMessaging
          .onMessage
          .listen(
            (RemoteMessage message) => unawaited(
              ref
                  .read(notificationsControllerProvider)
                  .recordPush(message.data),
            ),
          );
      return messages.cancel;
    }, const []);

    // - Watches the synced tables for the whole life of the app: every local write goes up as it is made, sign-in onwards (hard rule 12). Signed out it costs nothing — the push returns without an account.
    useEffect(() {
      final SyncWriteThroughService writeThrough = ref.read(
        syncWriteThroughProvider,
      );

      writeThrough.start();
      return writeThrough.dispose;
    }, const []);

    // Coming back from the background counts as entering the app.
    useEffect(() {
      final AppLifecycleListener listener = AppLifecycleListener(
        onResume: () {
          unawaited(ref.read(syncControllerProvider.notifier).sync());
          unawaited(ref.read(notificationsControllerProvider).materialise());
          unawaited(
            ref.read(notificationsControllerProvider).reconcileLastAlert(),
          );
          // Covers the app left open across midnight.
          unawaited(_recordPressureThenRedraw(ref));
          // A location permission granted in the Settings app is answered while the app is not running, so only a re-read finds out.
          ref.invalidate(locationPermissionProvider);
        },
      );
      return listener.dispose;
    }, const []);

    // - The widget's week count comes from the attack list, so it redraws whenever that list moves — a fresh log, an edit, a sync pull.
    ref.listen<AsyncValue<List<Attack>>>(
      attacksStreamProvider,
      (previous, next) => unawaited(_redrawHomeWidget(ref)),
    );
    ref.listen<Locale?>(
      localeControllerProvider,
      (previous, next) => unawaited(_redrawHomeWidget(ref)),
    );

    // Keeps analytics/crash identity in step with the account — UID is opaque, null once signed out.
    ref.listen<AsyncValue<AuthUser?>>(authUserProvider, (previous, next) {
      final AuthUser? user = switch (next) {
        AsyncData(value: final AuthUser? value) => value,
        _ => null,
      };

      AppAnalytics.setUser(uid: user?.uid, signedIn: user?.isSignedIn ?? false);
      CrashReporter.setUserId(user?.uid);
      // Sign-in, and every launch of a signed-in session: keep the account doc in step with the provider.
      if (user != null) {
        unawaited(ref.read(accountControllerProvider).syncProfile(user));
      }
      // - Same moments for attack sync: sign-in, and each launch of a signed-in session.
      if (user?.isSignedIn == true) {
        unawaited(ref.read(syncControllerProvider.notifier).sync());
      } else {
        unawaited(ref.read(syncControllerProvider.notifier).onSignedOut());
      }
      // - Bind purchases to the account so an entitlement follows the person, not the install — survives a reinstall or a second device.
      unawaited(
        ref
            .read(purchaseIdentityProvider)
            .sync(user?.isSignedIn == true ? user!.uid : null),
      );
      // - Signing in is one of the two moments an account can start qualifying for alerts; the controller answers for the rest (see `autoEnableOnce`).
      unawaited(ref.read(alertsControllerProvider.notifier).autoEnableOnce());
    });
    ref.listen<bool>(hasPremiumProvider, (previous, next) {
      AppAnalytics.setPremium(next);
      CrashReporter.setCustomKey('is_premium', next);
      // - The other moment: the purchase landing on an account that was already signed in.
      unawaited(ref.read(alertsControllerProvider.notifier).autoEnableOnce());
    });

    return ScreenUtilInit(
      // iPhone 14/15/16-class logical size; .w/.h/.sp/.r scale from this — but only up to `SDScreenScale.maxScale`.
      // Handed the design straight, screenutil would scale an 820-wide iPad by 2.09 and a landscape one's gutters by 3.0.
      // `SDScreenScale.designSize` grows the design instead, so the ratio caps out on BOTH axes: every iPhone is below the cap and gets the same numbers it does today.
      // Read through `MediaQuery`, not the view, so a rotation or a Split View resize rebuilds this and re-measures.
      // `minTextAdapt` is inert here and kept as a fallback: `ScreenUtilInit`'s default `fontSizeResolver` is `FontSizeResolvers.width`, and that is what type actually scales by.
      designSize: SDScreenScale.designSize(
        MediaQuery.sizeOf(context),
        _designSize,
      ),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          // Fits-on-screen content must not scroll/bounce (calm UI).
          scrollBehavior: const AppScrollBehavior(),
          theme: AppTheme.dark,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          locale: locale,
          routerConfig: router,
          // - Outermost, so a tap on nothing puts the keyboard away everywhere.
          builder: (context, child) {
            return DismissKeyboardOnTap(
              // Above every listener and gate below it: they all read Firestore or
              // the session, which is exactly what is missing when this shows.
              child: StartupErrorGate(
                child: NotificationTapListener(
                  child: HomeWidgetTapListener(
                    child: ForceUpdateWrapper(
                      // Inside force update, so a user on an unsupported build is
                      // told to update first: one of these has to win, and the
                      // store link is the one that helps either way.
                      child: RemoteErrorGate(
                        // Outside the block, because the owner's notice is
                        // addressed to everybody and the block to one account —
                        // "the backend is down" is the more useful of the two
                        // sentences to show a blocked user.
                        child: BlockedAccountGate(
                          child: child ?? const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
          localizationsDelegates: const <LocalizationsDelegate<Object>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
