import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vevahar_book/core/theme/app_theme.dart';
import 'package:vevahar_book/core/ui/glass_controller.dart';
import 'package:vevahar_book/core/ui/glass_surface.dart';

class _InMemoryGlassStore implements GlassPreferenceStore {
  _InMemoryGlassStore(this.saved);

  bool? saved;

  @override
  Future<bool?> readGlassEnabled() async => saved;

  @override
  Future<void> writeGlassEnabled(bool enabled) async {
    saved = enabled;
  }
}

class _FakeLowRamChecker implements LowRamDeviceChecker {
  const _FakeLowRamChecker(this.lowRam);

  final bool lowRam;

  @override
  Future<bool> isLowRamDevice() async => lowRam;
}

void main() {
  testWidgets('GlassSurface renders BackdropFilter when on and none when off with identical size',
      (WidgetTester tester) async {
    Future<Size> pumpWithGlass(bool enabled, ThemeData theme) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            glassEnabledProvider.overrideWithValue(enabled),
          ],
          child: MaterialApp(
            theme: theme,
            home: const Scaffold(
              body: Center(
                child: GlassSurface(
                  padding: EdgeInsets.all(16),
                  child: Text('Vevahar Book'),
                ),
              ),
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(GlassSurface));
    }

    final onSizeLight = await pumpWithGlass(true, AppTheme.light());
    expect(find.byType(BackdropFilter), findsOneWidget);

    final offSizeLight = await pumpWithGlass(false, AppTheme.light());
    expect(find.byType(BackdropFilter), findsNothing);
    expect(offSizeLight, onSizeLight);

    final onSizeDark = await pumpWithGlass(true, AppTheme.dark());
    expect(find.byType(BackdropFilter), findsOneWidget);

    final offSizeDark = await pumpWithGlass(false, AppTheme.dark());
    expect(find.byType(BackdropFilter), findsNothing);
    expect(offSizeDark, onSizeDark);
  });

  test('GlassController defaults OFF on low-RAM devices, ON otherwise, and persists toggles',
      () async {
    final lowRamContainer = ProviderContainer(
      overrides: [
        glassPreferenceStoreProvider.overrideWithValue(_InMemoryGlassStore(null)),
        lowRamDeviceCheckerProvider.overrideWithValue(const _FakeLowRamChecker(true)),
      ],
    );
    addTearDown(lowRamContainer.dispose);
    expect(await lowRamContainer.read(glassControllerProvider.future), isFalse);

    final store = _InMemoryGlassStore(null);
    final normalContainer = ProviderContainer(
      overrides: [
        glassPreferenceStoreProvider.overrideWithValue(store),
        lowRamDeviceCheckerProvider.overrideWithValue(const _FakeLowRamChecker(false)),
      ],
    );
    addTearDown(normalContainer.dispose);
    expect(await normalContainer.read(glassControllerProvider.future), isTrue);

    await normalContainer.read(glassControllerProvider.notifier).setEnabled(false);
    expect(store.saved, isFalse);
    expect(normalContainer.read(glassEnabledProvider), isFalse);
  });
}
