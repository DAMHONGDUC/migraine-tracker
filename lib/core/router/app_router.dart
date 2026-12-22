import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/attacks/presentation/screens/attack_detail_screen/attack_detail_screen.dart';
import '../../features/attacks/presentation/screens/attack_now_screen/attack_now_screen.dart';
import '../../features/attacks/presentation/screens/log_screen/log_screen.dart';
import '../../features/auth/presentation/screens/account_screen/account_screen.dart';
import '../../features/auth/presentation/screens/login_screen/login_screen.dart';
import '../../features/auth/providers.dart';
import '../../features/daily_log/presentation/screens/check_in_reminder_screen/check_in_reminder_screen.dart';
import '../../features/daily_log/presentation/screens/daily_log_screen/daily_log_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen/dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/risk_forecast_screen/risk_forecast_screen.dart';
import '../../features/history/presentation/screens/history_screen/history_screen.dart';
import '../../features/insights/presentation/screens/insights_screen/insights_screen.dart';
import '../../features/insights/presentation/screens/midas_screen/midas_screen.dart';
import '../../features/medications/presentation/screens/medication_detail_screen/medication_detail_screen.dart';
import '../../features/medications/presentation/screens/medications_screen/medications_screen.dart';
import '../../features/notifications/presentation/screens/notification_detail_screen/notification_detail_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen/notifications_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen/onboarding_screen.dart';
import '../../features/premium/presentation/screens/paywall_screen/paywall_screen.dart';
import '../../features/premium/presentation/screens/subscription_screen/subscription_screen.dart';
import '../../features/settings/presentation/screens/about_screen/about_screen.dart';
import '../../features/settings/presentation/screens/contact_screen/contact_screen.dart';
import '../../features/settings/presentation/screens/export_preview_screen/export_preview_screen.dart';
import '../../features/settings/presentation/screens/export_screen/export_screen.dart';
import '../../features/settings/presentation/screens/settings_screen/settings_screen.dart';
import '../../features/splash/presentation/screens/splash_screen/splash_screen.dart';
import '../analytics/app_analytics.dart';
import '../constants/prefs_key_constant.dart';
import '../storage/secure_store.dart';
import '../widgets/weather/weather_card.dart';
import 'app_shell.dart';

/// One route's identity: go_router [name] and URL [path] defined together so they can never drift apart.
class AppRoute {
  const AppRoute({required this.name, required this.path});

  final String name;
  final String path;
}

final class AppRoutes {
  /// Where every launch lands. It leaves for the dashboard once `SplashController.run` is done — see `SplashScreen`.
  static const splash = AppRoute(name: 'splash', path: '/splash');
  static const onboarding = AppRoute(name: 'onboarding', path: '/onboarding');
  static const dashboard = AppRoute(name: 'dashboard', path: '/dashboard');
  static const log = AppRoute(name: 'log', path: '/log');
  static const history = AppRoute(name: 'history', path: '/history');
  static const insights = AppRoute(name: 'insights', path: '/insights');
  static const settings = AppRoute(name: 'settings', path: '/settings');
  static const medications = AppRoute(
    name: 'medications',
    path: '/medications',
  );

  /// The screen an attack that is happening now gets: a clock and two answers. Pushed from the dashboard card.
  static const attackNow = AppRoute(name: 'attackNow', path: '/attack-now');

  /// The MIDAS questionnaire, pushed from the export screen — the score rides in the doctor report that screen produces.
  static const midas = AppRoute(name: 'midas', path: '/midas');

  /// The 30-second daily check-in, pushed from the dashboard card. Today by default; `?day=yyyy-MM-dd` answers one the user missed — see [DailyLogScreen].
  static const dailyLog = AppRoute(name: 'dailyLog', path: '/check-in');

  /// The evening check-in nudge's own screen — its switch and its time, pushed from Settings.
  static const checkInReminder = AppRoute(
    name: 'checkInReminder',
    path: '/check-in-reminder',
  );

  /// The notification list, pushed from the dashboard's app bar.
  static const notifications = AppRoute(
    name: 'notifications',
    path: '/notifications',
  );

  /// One notification in full, pushed from the list. Path parameter: [notificationIdParam].
  static const notification = AppRoute(
    name: 'notificationDetail',
    path: '/notification/:id',
  );
  static const notificationIdParam = 'id';

  /// Detail of one logged attack, pushed from History. Path parameter: [attackIdParam].
  static const attack = AppRoute(name: 'attackDetail', path: '/attack/:id');
  static const attackIdParam = 'id';

  /// One medication and its reminders, pushed from the medications list and from the dashboard's next-reminder banner. Path parameter: [medicationIdParam].
  static const medication = AppRoute(
    name: 'medicationDetail',
    path: '/medication/:id',
  );
  static const medicationIdParam = 'id';

  /// Every weather reading named, and the ten-day rainfall forecast.
  static const weather = AppRoute(name: 'weatherDetail', path: '/weather');

  /// The working behind the dashboard's risk card: the week with its numbers and what moved today's score.
  static const riskForecast = AppRoute(
    name: 'riskForecast',
    path: '/risk-forecast',
  );

  static const paywall = AppRoute(name: 'paywall', path: '/paywall');

  /// Optional sign-in, pushed from Settings and from any premium gate. Pops `true` once an account exists (see [LoginScreen]).
  static const login = AppRoute(name: 'login', path: '/login');

  /// The signed-in user's own record, pushed from Settings. Guarded by the redirect below — there is no account to look at while signed out.
  static const account = AppRoute(name: 'account', path: '/account');

  /// Subscription detail, pushed from Settings. [paywall] is the purchase sheet; this is the status page that leads to it.
  static const premium = AppRoute(name: 'premium', path: '/premium');

  /// Export data and the history of past exports, pushed from Settings.
  static const export = AppRoute(name: 'export', path: '/export');

  /// What is inside one past export, pushed from the history's actions sheet. Path parameter: [exportIdParam].
  static const exportPreview = AppRoute(
    name: 'exportPreview',
    path: '/export/:id',
  );
  static const exportIdParam = 'id';

  /// Forecast, correlation and the alert controls together. Pushed from Insights' pressure card and from the Settings row.

  /// Support email, pushed from Settings' About section.
  static const contact = AppRoute(name: 'contact', path: '/contact');

  /// What the app is and everything it does, pushed from the same section.
  static const about = AppRoute(name: 'about', path: '/about');
}

/// The router's own navigator.
final rootNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (ref) => GlobalKey<NavigatorState>(debugLabel: 'root'),
);

/// Where a launch starts. Overridden by `pumpApp`: a widget test has no reason to sit through the splash, and `pumpAndSettle` would wait out its never-ending dots animation for the full timeout rather than settling.
final initialLocationProvider = Provider<String>(
  (ref) => AppRoutes.splash.path,
);

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: ref.watch(rootNavigatorKeyProvider),
    initialLocation: ref.watch(initialLocationProvider),
    // - `screen_view` for pushed routes (log, login, paywall, attack detail). - Empty outside a Firebase build — tabs are logged by hand in AppShell instead.
    observers: AppAnalytics.navigatorObservers,
    // First launch lands on onboarding until completed; afterwards /onboarding is never reachable again.
    redirect: (context, state) {
      // The splash is exempt from every rule below: without this, a wiped or first install is redirected off it on frame one — `onboarding_completed` is gone — and the session work it holds the screen for never runs. It goes to the dashboard itself, where every rule applies as usual.
      if (state.matchedLocation == AppRoutes.splash.path) return null;

      final done =
          ref
              .read(secureStoreProvider)
              .getBool(PrefsKeyConstant.onboardingCompleted) ??
          false;
      final onOnboarding = state.matchedLocation == AppRoutes.onboarding.path;
      if (!done && !onOnboarding) return AppRoutes.onboarding.path;
      if (done && onOnboarding) return AppRoutes.dashboard.path;
      // Signing out (or a deep link without an account) must not land on a screen with nothing to show.
      final needsAccount = state.matchedLocation == AppRoutes.account.path;
      if (needsAccount && !ref.read(isSignedInProvider)) {
        return AppRoutes.dashboard.path;
      }
      return null;
    },
    routes: [
      GoRoute(
        name: AppRoutes.splash.name,
        path: AppRoutes.splash.path,
        builder: (context, state) {
          return const SplashScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.onboarding.name,
        path: AppRoutes.onboarding.path,
        builder: (context, state) {
          return const OnboardingScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.attack.name,
        path: AppRoutes.attack.path,
        builder: (context, state) {
          return AttackDetailScreen(
            attackId: state.pathParameters[AppRoutes.attackIdParam]!,
          );
        },
      ),
      GoRoute(
        name: AppRoutes.weather.name,
        path: AppRoutes.weather.path,
        builder: (context, state) {
          return WeatherDetailScreen(args: state.extra! as WeatherDetailArgs);
        },
      ),
      GoRoute(
        name: AppRoutes.riskForecast.name,
        path: AppRoutes.riskForecast.path,
        builder: (context, state) {
          return const RiskForecastScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.medication.name,
        path: AppRoutes.medication.path,
        builder: (context, state) {
          return MedicationDetailScreen(
            medicationId: state.pathParameters[AppRoutes.medicationIdParam]!,
          );
        },
      ),
      GoRoute(
        name: AppRoutes.attackNow.name,
        path: AppRoutes.attackNow.path,
        builder: (context, state) {
          return const AttackNowScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.midas.name,
        path: AppRoutes.midas.path,
        builder: (context, state) {
          return const MidasScreen();
        },
      ),
      // Pushed from the dashboard card, so it covers the tab bar and returns to where it opened from.
      GoRoute(
        name: AppRoutes.dailyLog.name,
        path: AppRoutes.dailyLog.path,
        // The day rides in the query rather than the path: the ordinary case has no day at all, and a path segment would need a placeholder for "today".
        builder: (context, state) {
          return DailyLogScreen(
            dayKey: state.uri.queryParameters['day'],
            // The answer tapped on the dashboard card; anything but 1–5 is dropped rather than trusted.
            initialSleep: switch (int.tryParse(
              state.uri.queryParameters['sleep'] ?? '',
            )) {
              final int sleep when sleep >= 1 && sleep <= 5 => sleep,
              _ => null,
            },
          );
        },
      ),
      // - Full-screen pushed route (opened from the dashboard's log button), not a tab — no distractions, own step progress lives in the screen.
      GoRoute(
        name: AppRoutes.log.name,
        path: AppRoutes.log.path,
        builder: (context, state) {
          return const LogScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.login.name,
        path: AppRoutes.login.path,
        builder: (context, state) {
          return const LoginScreen();
        },
      ),
      // Both pushed from Settings, so they cover the tab bar and return to where they opened from.
      GoRoute(
        name: AppRoutes.account.name,
        path: AppRoutes.account.path,
        builder: (context, state) {
          return const AccountScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.premium.name,
        path: AppRoutes.premium.path,
        builder: (context, state) {
          return const SubscriptionScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.export.name,
        path: AppRoutes.export.path,
        builder: (context, state) {
          return const ExportScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.exportPreview.name,
        path: AppRoutes.exportPreview.path,
        builder: (context, state) {
          return ExportPreviewScreen(
            exportId: state.pathParameters[AppRoutes.exportIdParam]!,
          );
        },
      ),
      GoRoute(
        name: AppRoutes.checkInReminder.name,
        path: AppRoutes.checkInReminder.path,
        builder: (context, state) {
          return const CheckInReminderScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.notifications.name,
        path: AppRoutes.notifications.path,
        builder: (context, state) {
          return const NotificationsScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.notification.name,
        path: AppRoutes.notification.path,
        builder: (context, state) {
          return NotificationDetailScreen(
            notificationId:
                state.pathParameters[AppRoutes.notificationIdParam]!,
          );
        },
      ),
      GoRoute(
        name: AppRoutes.contact.name,
        path: AppRoutes.contact.path,
        builder: (context, state) {
          return const ContactScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.about.name,
        path: AppRoutes.about.path,
        builder: (context, state) {
          return const AboutScreen();
        },
      ),
      // - Presents as a modal bottom sheet: transparent route, dim barrier, content covers ~80% (see PaywallScreen). - Tap above the sheet dismisses.
      GoRoute(
        name: AppRoutes.paywall.name,
        path: AppRoutes.paywall.path,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          opaque: false,
          barrierColor: Colors.black54,
          barrierDismissible: true,
          barrierLabel: MaterialLocalizations.of(context)
              .modalBarrierDismissLabel,
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: animation.drive(
                Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeOutCubic)),
              ),
              child: child,
            );
          },
          child: const PaywallScreen(),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.dashboard.name,
                path: AppRoutes.dashboard.path,
                builder: (context, state) {
                  return const DashboardScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.history.name,
                path: AppRoutes.history.path,
                builder: (context, state) {
                  return const HistoryScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.medications.name,
                path: AppRoutes.medications.path,
                builder: (context, state) {
                  return const MedicationsScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.insights.name,
                path: AppRoutes.insights.path,
                builder: (context, state) {
                  return const InsightsScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: AppRoutes.settings.name,
                path: AppRoutes.settings.path,
                builder: (context, state) {
                  return const SettingsScreen();
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
