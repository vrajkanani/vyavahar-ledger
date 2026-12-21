import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/l10n/locale_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/ui/glass_controller.dart';
import 'book_splash_painter.dart';
import 'splash_controller.dart';

/// Cold-start splash screen rendering the procedural book-opening animation
/// while startup database and preference providers initialize in parallel.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  late final Animation<double> _titleFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(800 / 1400, 1200 / 1400, curve: Curves.easeOut),
  );

  late final Animation<double> _reducedFade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  final ValueNotifier<bool> _titleOverDark = ValueNotifier<bool>(false);

  bool _started = false;
  bool _reducedMode = false;
  bool _animationDone = false;
  bool _completedSent = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTick);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _animationDone = true;
        _tryFinish();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _maybeStartAnimation();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    _titleOverDark.dispose();
    super.dispose();
  }

  void _onTick() {
    // Only flips once at ~1180 ms in dark mode so Text never rebuilds per frame.
    if (_reducedMode) return;
    final crossed = _controller.value >= 1180 / 1400;
    if (crossed != _titleOverDark.value) {
      _titleOverDark.value = crossed;
    }
  }

  bool get _areProvidersReady {
    final locale = ref.read(localeControllerProvider);
    final glass = ref.read(glassControllerProvider);
    final theme = ref.read(themeControllerProvider);
    final openingAnim = ref.read(openingAnimationControllerProvider);
    final dbWarm = ref.read(appDatabaseWarmupProvider);
    return !locale.isLoading &&
        !glass.isLoading &&
        !theme.isLoading &&
        !openingAnim.isLoading &&
        !dbWarm.isLoading;
  }

  void _maybeStartAnimation() {
    if (_started) return;

    final openingAsync = ref.read(openingAnimationControllerProvider);
    final launchCountAsync = ref.read(splashLaunchCountProvider);
    if (openingAsync.isLoading || launchCountAsync.isLoading) {
      return;
    }

    _started = true;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final openingEnabled = openingAsync.value ?? true;
    final launchCount = launchCountAsync.value ?? 0;

    // Record this cold launch once without blocking the animation.
    ref.read(splashSessionProvider.notifier).recordColdLaunch();

    if (disableAnimations || !openingEnabled) {
      _reducedMode = true;
      _titleOverDark.value = true;
      _controller.duration = const Duration(milliseconds: 280);
    } else if (launchCount >= 3) {
      _reducedMode = false;
      _controller.duration = const Duration(milliseconds: 700);
    } else {
      _reducedMode = false;
      _controller.duration = const Duration(milliseconds: 1400);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_animationDone) {
        _controller.forward();
      }
    });
  }

  void _skip() {
    if (!mounted) return;
    _animationDone = true;
    if (!_controller.isCompleted) {
      _controller.value = 1.0;
    }
    _tryFinish();
  }

  void _tryFinish() {
    if (!_animationDone || _completedSent) return;
    if (!_areProvidersReady) {
      // Hold on final frame cleanly without looping until startup init finishes.
      return;
    }
    _completedSent = true;
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(splashSessionProvider.notifier).completeSplash();
        }
      });
    } else {
      ref.read(splashSessionProvider.notifier).completeSplash();
    }
  }

  void _onStartupProviderUpdated<T>(AsyncValue<T>? _, AsyncValue<T> next) {
    if (!_started) {
      _maybeStartAnimation();
    }
    if (_animationDone && !_completedSent && !next.isLoading) {
      _tryFinish();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch startup providers in parallel so this builds & finishes promptly.
    ref.watch(localeControllerProvider);
    ref.watch(glassControllerProvider);
    ref.watch(themeControllerProvider);
    ref.watch(openingAnimationControllerProvider);
    ref.watch(splashLaunchCountProvider);
    ref.watch(appDatabaseWarmupProvider);

    ref.listen<AsyncValue<LocaleSelectionState>>(
      localeControllerProvider,
      _onStartupProviderUpdated,
    );
    ref.listen<AsyncValue<bool>>(
      glassControllerProvider,
      _onStartupProviderUpdated,
    );
    ref.listen<AsyncValue<AppThemePreference>>(
      themeControllerProvider,
      _onStartupProviderUpdated,
    );
    ref.listen<AsyncValue<bool>>(
      openingAnimationControllerProvider,
      _onStartupProviderUpdated,
    );
    ref.listen<AsyncValue<int>>(
      splashLaunchCountProvider,
      _onStartupProviderUpdated,
    );
    ref.listen<AsyncValue<void>>(
      appDatabaseWarmupProvider,
      _onStartupProviderUpdated,
    );

    if (!_started) {
      _maybeStartAnimation();
    }
    if (_animationDone && !_completedSent) {
      _tryFinish();
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDarkTarget = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final screenSize = MediaQuery.sizeOf(context);

    final painterWidget = RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: BookSplashPainter(
          animation: _controller,
          targetSurfaceColor: colors.surface,
          isDarkTarget: isDarkTarget,
          reducedMotion: _reducedMode,
        ),
      ),
    );

    final titleOverlay = Positioned(
      left: AppTokens.space24,
      right: AppTokens.space24,
      top: _reducedMode ? screenSize.height * 0.68 : screenSize.height * 0.50,
      child: FadeTransition(
        opacity: _reducedMode ? _reducedFade : _titleFade,
        child: ValueListenableBuilder<bool>(
          valueListenable: _titleOverDark,
          builder: (context, overDark, _) {
            final useLightText = _reducedMode || (isDarkTarget && overDark);
            final titleColor =
                useLightText ? Colors.white : AppTokens.lightTextPrimary;
            final subColor = useLightText
                ? const Color(0xFFB7C5D3)
                : AppTokens.lightTextSecondary;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.splashAppName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                Text(
                  l10n.splashTagline,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: subColor,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _skip,
      child: Scaffold(
        backgroundColor: AppTokens.splashNavy,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (_reducedMode)
              Center(
                child: FadeTransition(
                  opacity: _reducedFade,
                  child: SizedBox(
                    width: screenSize.width,
                    height: screenSize.height * 0.55,
                    child: painterWidget,
                  ),
                ),
              )
            else
              painterWidget,
            titleOverlay,
          ],
        ),
      ),
    );
  }
}
