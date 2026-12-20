import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/home/home_shell_screen.dart';
import '../../features/home/tab_placeholders.dart';
import '../../features/settings/language_picker_screen.dart';
import '../../features/settings/settings_screen.dart';
import 'l10n/l10n.dart';
import 'l10n/locale_controller.dart';

/// Route paths for the application.
abstract final class AppRoutes {
  static const String loading = '/loading';
  static const String languagePicker = '/language-picker';
  static const String functions = '/functions';
  static const String people = '/people';
  static const String settings = '/settings';
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Provides the app-wide [GoRouter] configured with first-launch language
/// gating and a three-tab bottom navigation shell.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<AsyncValue<LocaleSelectionState>>(
    localeControllerProvider,
    (_, _) => refreshNotifier.refresh(),
  );
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.loading,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final localeAsync = ref.read(localeControllerProvider);
      final location = state.matchedLocation;

      if (localeAsync.isLoading) {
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
        builder: (context, state) => const _StartupLoadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.languagePicker,
        builder: (context, state) => const LanguagePickerScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.functions,
                builder: (context, state) => const FunctionsPlaceholderScreen(),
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
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

class _StartupLoadingScreen extends StatelessWidget {
  const _StartupLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                context.l10n.commonLoading,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
