import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vevahar_book/core/theme/app_theme.dart';
import 'package:vevahar_book/core/ui/app_page_scaffold.dart';
import 'package:vevahar_book/core/ui/glass_controller.dart';

void main() {
  Future<void> pumpScaffold(
    WidgetTester tester, {
    required bool glassEnabled,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          glassEnabledProvider.overrideWithValue(glassEnabled),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: AppPageScaffold(
            title: 'Functions',
            showLanguageAction: false,
            slivers: [
              SliverList.builder(
                itemCount: 30,
                itemBuilder: (context, index) => SizedBox(
                  height: 60,
                  child: Text('Item $index'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
      'AppPageScaffold has no BackdropFilter at offset 0 and shows one after scrolling when glass is on',
      (WidgetTester tester) async {
    await pumpScaffold(tester, glassEnabled: true);

    expect(find.byType(BackdropFilter), findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets(
      'AppPageScaffold shows no BackdropFilter after scrolling when glass is off',
      (WidgetTester tester) async {
    await pumpScaffold(tester, glassEnabled: false);

    expect(find.byType(BackdropFilter), findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsNothing);
  });
}
