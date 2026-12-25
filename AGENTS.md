# Vevahar Book – Shagun & Chandlo Diary

A digital notebook for recording money and gifts given and received at weddings
and functions (vyavahar). Users are non-technical, often on low-end Android
phones with poor network. Languages: Gujarati, Hindi, English.

## Repo layout

- `mobile/` Flutter app (Dart), package `vevahar_book`. Android first.
- `backend/` Not started (still the untouched NestJS starter). Do NOT write any backend code. The choice between NestJS + PostgreSQL and Firebase is still open.

## Core rules

- Local-first: the app reads and writes a local Drift (SQLite) database.
  The UI never waits for the network. Sync is added later.
- Money is stored as integer rupees, never double.
- No net balances. The app records exchanges; it never tells the user who owes whom.
- IDs are UUIDs created on the device.
- Soft delete (deleted_at). Never hard-delete rows that will sync.
- Totals come from SUM queries, not stored counters.
- All database access goes through repository classes in lib/data/.
  Widgets never touch the database directly.
- No hard-coded UI text. Use localization (Gujarati, Hindi, English).
- Big buttons, few screens, readable Gujarati fonts.

## UI performance

- Use `ListView.builder` or `SliverList.builder` for lists (never eager `Column` loops for dynamic records).
- Use `const` widgets where possible.
- Never use `Opacity` or `ShaderMask` over large areas.
- Keep transitions to `200 ms` or less.
- Never run per-item database queries inside list builders.
- Use `InkRipple.splashFactory` in theme (not sparkle ink) and avoid always-running animations.

## Design

- Design system & screen references live in `docs/design/` (`docs/design/vevahar_book_design_system.md`, per-screen references in `docs/design/<screen>/`, and `docs/design/Screenshot 2026-12-21 184258.pdf`). `AGENTS.md` wins on performance, accessibility, glass rules, touch targets, and Gujarati/Hindi font fallback.
- Tokens live in `mobile/lib/core/theme/app_tokens.dart` and `AppSemanticColors` (`app_theme.dart`): **Dark** is the default (`#0E0E0E` canvas, `#161618` / `#1B1B1D` / `#232325` surfaces, `#323236` secondary container, `#2A2A2D` / `#38383C` borders, `#FFFFFF` primary text, `#9E9EA4` secondary text, `#4E7391` Slate-Blue primary / `#21303D` container / `#C8DFF2` text, `#7D98B0` secondary, semantic positive `#2E9E63` / `#163323` / `#7EE2A8`, warning `#E0961F` / `#36260E` / `#FFD082`, error `#F26B6B`), and the matching high-contrast **Light** palette also lives in `app_tokens.dart` (`>= 4.5:1` contrast). Light, Dark, and Automatic modes plus an in-app **Text size** setting (multiplies system text scale by `0.9`, `1.0` default, `1.15`, or `1.3`, clamped to `<= 2.0`) are selectable in Settings; radii `8` / `12` / `16` (buttons/inputs) / `20` (cards) / `28` (bars) / `9999` (pills); spacing `4 / 8 / 12 / 16 / 24 / 32`.
- Shared UI widgets live in `mobile/lib/core/ui/`: `AppBackground`, `GlassSurface`, `GlassBottomActionBar` (`glass_bottom_action_bar.dart`), `AppPageScaffold`, `AppCircleIconButton`, `GroupedInsetCard`, `SectionHeader`, `StatusPill`, `SegmentedTabBar`, `EmptyState`, `LanguageMenuButton`, `AppDropdownField`, `showAppDatePicker`, `showAppConfirmDialog` (`app_confirm_dialog.dart`), `showAppTopBanner` (`app_top_banner.dart`, floating bottom banner above bottom bars), and `TactilePressEffect` (`tactile_press.dart`).
- Background uses static `AppBackground` (`RepaintBoundary` + soft corner radial gradient blobs `<= 25%` opacity, no images or animations).
- `GlassSurface` (`lib/core/ui/glass_surface.dart`) uses a fixed blur sigma (`18.0`), dark frosted `#1E1E20` (`~78–86%`) or light frosted white (`~62–78%`) tint, 1 px gradient border, and soft shadow—and falls back to a solid surface of identical size when disabled. Glass (`GlassSurface` / `BackdropFilter`) is allowed ONLY on the floating bottom nav pill, the scrolled compact header, `GlassBottomActionBar`, and the transient `AppLoadingScreen` (one surface, disabled when the Glass setting is off) — max 2 per screen; never inside lists, cards, inputs, or dialogs such as `AppConfirmDialog`.
- All main/feature screens use `AppPageScaffold` (`CustomScrollView` slivers): scrolling 32 sp bold large title, compact glass header that fades in with `BackdropFilter` only after scrolling past `40 dp`, and bottom clearance so content never hides behind floating bars or FABs.
- Typography and touch targets: bundles `Figtree` (`400`, `600`, `700`) for English and tabular numbers with `fontFamilyFallback` `['NotoSans', 'NotoSansGujarati', 'NotoSansDevanagari']`; body text `>= 16 sp`; labels, pills, and navigation labels `>= 14 sp` semibold (`w600`); primary buttons `>= 56 dp` tall; other tappable items `>= 48 dp` (documented exception: 7-column calendar day cells in `app_date_picker.dart` are `>= 48 dp` tall and `>= 44 dp` wide as the 7-column grid allows); localized tooltips/semantic labels required on all icon-only buttons; layouts tested at large system font sizes.

## Tech

Flutter, Riverpod, go_router, Drift. Package APIs change between versions:
check the current pub.dev docs and do not assume older syntax.

## Security

- Never commit .env files, keystores, key.properties, or real user data.
- Never log names, phone numbers, or amounts.
- Validate all input. Backend uses parameterized queries only.
- Do not add a dependency without saying why.

## Working style

- Plan first, then build in small steps (one screen or endpoint at a time).
- Run `flutter analyze` and `flutter test` (mobile), or `npm run lint` and
  `npm test` (backend), before saying a task is done.
- Stay inside the scope of the task and summarize what changed.
- Environment: Windows, PowerShell.

## Reporting (saves tokens)

- Run flutter test with --reporter failures-only so only failures are printed.
- Never paste full command output. If something fails, show only the failing
  test names and the first relevant error lines.
- End every task with a short report, 15 lines maximum:
  1. flutter analyze: pass or fail (the issue count).
  2. flutter test: passed and failed counts.
  3. Files created or changed (paths only, one per line).
  4. Anything skipped, changed from the request, or uncertain.
