import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/events/event_detail_screen.dart';
import '../../features/events/event_form_screen.dart';
import '../../features/events/functions_screen.dart';
import '../../features/home/home_shell_screen.dart';
import '../../features/home/tab_placeholders.dart';
import '../../features/settings/language_picker_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/splash/splash_controller.dart';
import '../../features/splash/splash_screen.dart';
import 'l10n/locale_controller.dart';
import 'theme/theme_controller.dart';
import 'ui/glass_controller.dart';

/// Route paths for the application.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String languagePicker = '/language-picker';
  static const String functions = '/functions';
  static const String people = '/people';
  static const String settings = '/settings';
  static const String eventCreate = '/events/new';

  static String eventDetail(String eventId) => '/events/$eventId';
  static String eventEdit(String eventId) => '/events/$eventId/edit';
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

CustomTransitionPage<void> _fastFadePage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: const Duration(milliseconds: 150),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

/// Provides the app-wide [GoRouter] starting at the cold-start [SplashScreen]
/// and routing to the first-launch language picker or Home tabs once both the
/// splash animation and startup initialization complete.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<bool>(
    splashSessionProvider,
    (_, _) => refreshNotifier.refresh(),
  );
  ref.listen<AsyncValue<LocaleSelectionState>>(
    localeControllerProvider,
    (_, _) => refreshNotifier.refresh(),
  );
  ref.listen<AsyncValue<bool>>(
    glassControllerProvider,
    (_, _) => refreshNotifier.refresh(),
  );
  ref.listen<AsyncValue<AppThemePreference>>(
    themeControllerProvider,
    (_, _) => refreshNotifier.refresh(),
  );
  ref.listen<AsyncValue<bool>>(
    openingAnimationControllerProvider,
    (_, _) => refreshNotifier.refresh(),
  );
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final splashDone = ref.read(splashSessionProvider);
      final localeAsync = ref.read(localeControllerProvider);
      final glassAsync = ref.read(glassControllerProvider);
      final themeAsync = ref.read(themeControllerProvider);
      final openingAnimAsync = ref.read(openingAnimationControllerProvider);
      final location = state.matchedLocation;

      if (!splashDone ||
          localeAsync.isLoading ||
          glassAsync.isLoading ||
          themeAsync.isLoading ||
          openingAnimAsync.isLoading) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final hasChosen = localeAsync.value?.hasChosenLanguage ?? false;
      if (!hasChosen) {
        return location == AppRoutes.languagePicker
            ? null
            : AppRoutes.languagePicker;
      }

      if (location == AppRoutes.splash ||
          location == AppRoutes.languagePicker ||
          location == '/') {
        return AppRoutes.functions;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _fastFadePage(
          key: state.pageKey,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.languagePicker,
        pageBuilder: (context, state) => _fastFadePage(
          key: state.pageKey,
          child: const LanguagePickerScreen(),
        ),
      ),
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, navigationShell) => _fastFadePage(
          key: state.pageKey,
          child: HomeShellScreen(navigationShell: navigationShell),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.functions,
                builder: (context, state) => const FunctionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.people,
                builder: (context, state) => const PeoplePlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.eventCreate,
        pageBuilder: (context, state) => _fastFadePage(
          key: state.pageKey,
          child: const EventFormScreen(),
        ),
      ),
      GoRoute(
        path: '/events/:eventId',
        pageBuilder: (context, state) => _fastFadePage(
          key: state.pageKey,
          child: EventDetailScreen(
            eventId: state.pathParameters['eventId']!,
          ),
        ),
      ),
      GoRoute(
        path: '/events/:eventId/edit',
        pageBuilder: (context, state) => _fastFadePage(
          key: state.pageKey,
          child: EventFormScreen(
            eventId: state.pathParameters['eventId']!,
          ),
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
