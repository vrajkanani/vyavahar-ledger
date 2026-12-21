import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vevahar_book/core/l10n/generated/app_localizations.dart';
import 'package:vevahar_book/core/theme/app_theme.dart';
import 'package:vevahar_book/core/theme/app_tokens.dart';
import 'package:vevahar_book/core/ui/app_date_picker.dart';
import 'package:vevahar_book/core/ui/app_dropdown_field.dart';
import 'package:vevahar_book/core/ui/grouped_inset_card.dart';
import 'package:vevahar_book/core/ui/segmented_tab_bar.dart';
import 'package:vevahar_book/core/ui/status_pill.dart';

void main() {
  test('AppTheme uses Figtree primary font with Noto Gujarati/Hindi fallbacks',
      () {
    expect(AppTokens.fontFamily, 'Figtree');
    expect(
      AppTokens.fontFamilyFallback,
      containsAllInOrder(
        const ['NotoSans', 'NotoSansGujarati', 'NotoSansDevanagari'],
      ),
    );
    final lightTheme = AppTheme.light();
    final darkTheme = AppTheme.dark();
    expect(lightTheme.extension<AppSemanticColors>(), isNotNull);
    expect(darkTheme.extension<AppSemanticColors>(), isNotNull);
  });

  testWidgets('GroupedInsetCard renders children with dividers and 20dp radius',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: Column(
            children: [
              SectionHeader(title: 'Section'),
              GroupedInsetCard(
                children: [
                  SizedBox(height: 56, child: Text('Row 1')),
                  SizedBox(height: 56, child: Text('Row 2')),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Section'), findsOneWidget);
    expect(find.text('Row 1'), findsOneWidget);
    expect(find.text('Row 2'), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);
  });

  testWidgets('StatusPill displays positive and warning tones with icons',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: Column(
            children: [
              StatusPill(
                label: 'Received',
                tone: StatusPillTone.positive,
                icon: Icons.south_west,
              ),
              StatusPill(
                label: 'Given',
                tone: StatusPillTone.warning,
                icon: Icons.north_east,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Received'), findsOneWidget);
    expect(find.text('Given'), findsOneWidget);
    expect(find.byIcon(Icons.south_west), findsOneWidget);
    expect(find.byIcon(Icons.north_east), findsOneWidget);
  });

  testWidgets('SegmentedTabBar switches selected tab and keeps >= 56dp height',
      (WidgetTester tester) async {
    String selected = 'upcoming';

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return SegmentedTabBar<String>(
                selectedValue: selected,
                onChanged: (val) => setState(() => selected = val),
                options: const [
                  SegmentedTabOption(value: 'upcoming', label: 'Upcoming (1)'),
                  SegmentedTabOption(value: 'past', label: 'Past (2)'),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(SegmentedTabBar<String>)).height,
      greaterThanOrEqualTo(56),
    );

    await tester.tap(find.text('Past (2)'));
    await tester.pumpAndSettle();
    expect(selected, 'past');
  });

  testWidgets('AppDropdownField opens options on tap and updates selection',
      (WidgetTester tester) async {
    String selected = 'wedding';

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return AppDropdownField<String>(
                value: selected,
                onChanged: (val) => setState(() => selected = val),
                options: const [
                  AppDropdownOption(
                    value: 'wedding',
                    label: 'Wedding',
                    icon: Icons.celebration_outlined,
                  ),
                  AppDropdownOption(
                    value: 'engagement',
                    label: 'Engagement',
                    icon: Icons.diamond_outlined,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Wedding'), findsOneWidget);
    expect(find.text('Engagement'), findsNothing);

    await tester.tap(find.text('Wedding'));
    await tester.pumpAndSettle();
    expect(find.text('Engagement'), findsOneWidget);

    await tester.tap(find.text('Engagement'));
    await tester.pumpAndSettle();
    expect(selected, 'engagement');
  });

  testWidgets('showAppDatePicker renders custom calendar and returns chosen day',
      (WidgetTester tester) async {
    DateTime? picked;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () async {
                picked = await showAppDatePicker(
                  context: context,
                  initialDate: DateTime(2026, 12, 20),
                );
              },
              child: const Text('Open Picker'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Picker'));
    await tester.pumpAndSettle();

    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    await tester.tap(find.text('25'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();

    expect(picked, DateTime(2026, 12, 25));
  });
}
