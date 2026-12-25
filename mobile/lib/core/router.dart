import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/entries/add_entry_screen.dart';
import '../../features/events/event_detail_screen.dart';
import '../../features/events/event_form_screen.dart';
import '../../features/events/functions_screen.dart';
import '../../features/home/home_shell_screen.dart';
import '../../features/people/people_screen.dart';
import '../../features/people/person_history_screen.dart';
import '../../features/settings/language_picker_screen.dart';
import '../../features/settings/settings_screen.dart';
import 'l10n/locale_controller.dart';
import 'theme/text_scale_controller.dart';
import 'theme/theme_controller.dart';
import 'ui/app_loading_indicator.dart';
import 'ui/glass_controller.dart';

/// Route paths for the application.
abstract final class AppRoutes {
  static const String loading = '/loading';
  static const String languagePicker = '/language-picker';
  static const String functions = '/functions';
  static const String people = '/people';
  static const String settings = '/settings';
  static const String eventCreate = '/events/new';

  static String eventDetail(String eventId) => '/events/$eventId';
  static String eventEdit(String eventId) => '/events/$eventId/edit';
  static String personDetail(String personId) => '/people/$personId';
  static String entryCreate(String eventId, {String? personId}) =>
      personId == null
          ? '/events/$eventId/entries/new'
          : '/events/$eventId/entries/new?personId=${Uri.encodeQueryComponent(personId)}';
  static String entryEdit(String eventId, String entryId) =>
      '/events/$eventId/entries/$entryId/edit';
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
    reverseTransitionDuration: const Duration(milliseconds: 160),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: curved.drive(
            Tween<Offset>(
              begin: const Offset(0.03, 0),
              end: Offset.zero,
            ),
          ),
          child: child,
        ),
      );
    },
  );
}

/// Provides the app-wide [GoRouter] routing directly to the first-launch
/// language picker or Home tabs once startup preferences finish loading.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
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
  ref.listen<AsyncValue<AppTextScalePreference>>(
    textScaleControllerProvider,
    (_, _) => refreshNotifier.refresh(),
  );
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.functions,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final localeAsync = ref.read(localeControllerProvider);
      final glassAsync = ref.read(glassControllerProvider);
      final themeAsync = ref.read(themeControllerProvider);
      final textScaleAsync = ref.read(textScaleControllerProvider);
      final location = state.matchedLocation;

      if (localeAsync.isLoading ||
          glassAsync.isLoading ||
          themeAsync.isLoading ||
          textScaleAsync.isLoading) {
        return location == AppRoutes.loading ? null : AppRoutes.loading;
      }

      final hasChosen = localeAsync.value?.hasChosenLanguage ?? false;
      if (!hasChosen) {
        return location == AppRoutes.languagePicker
            ? null
            : AppRoutes.languagePicker;
      }

      if (location == AppRoutes.loading ||
          location == AppRoutes.languagePicker ||
          location == '/') {
        return AppRoutes.functions;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.loading,
        pageBuilder: (context, state) => _fastFadePage(
          key: state.pageKey,
          child: const AppLoadingScreen(),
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
                builder: (context, state) => const PeopleScreen(),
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
      GoRoute(
        path: '/people/:personId',
        pageBuilder: (context, state) => _fastFadePage(
          key: state.pageKey,
          child: PersonHistoryScreen(
            personId: state.pathParameters['personId']!,
          ),
        ),
      ),
      GoRoute(
        path: '/events/:eventId/entries/new',
        pageBuilder: (context, state) => _fastFadePage(
          key: state.pageKey,
          child: AddEntryScreen(
            eventId: state.pathParameters['eventId']!,
            initialPersonId: state.uri.queryParameters['personId'],
          ),
        ),
      ),
      GoRoute(
        path: '/events/:eventId/entries/:entryId/edit',
        pageBuilder: (context, state) => _fastFadePage(
          key: state.pageKey,
          child: AddEntryScreen(
            eventId: state.pathParameters['eventId']!,
            entryId: state.pathParameters['entryId']!,
          ),
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
