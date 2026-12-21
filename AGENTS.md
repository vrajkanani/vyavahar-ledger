# Vevahar Book – Shagun & Chandlo Diary

A digital notebook for recording money and gifts given and received at weddings
and functions (vyavahar). Users are non-technical, often on low-end Android
phones with poor network. Languages: Gujarati, Hindi, English.

## Repo layout

- `mobile/` Flutter app (Dart), package `vevahar_book`. Android first.
- `backend/` NestJS (TypeScript, Fastify) + PostgreSQL via Prisma. Added later.

## Core rules

- Local-first: the app reads and writes a local Drift (SQLite) database.
  The UI never waits for the network. Sync is added later.
- Money is stored as integer rupees, never double.
- IDs are UUIDs created on the device.
- Soft delete (deleted_at). Never hard-delete rows that will sync.
- Totals come from SUM queries, not stored counters.
- All database access goes through repository classes in lib/data/.
  Widgets never touch the database directly.
- No hard-coded UI text. Use localization (Gujarati, Hindi, English).
- Big buttons, few screens, readable Gujarati fonts.

## UI performance

- Use `ListView.builder` for lists.
- Use `const` widgets where possible.
- Never use `Opacity` or `ShaderMask` over large areas.
- Keep transitions to `200 ms` or less.
- Never run per-item database queries inside list builders.
- Use `InkRipple.splashFactory` in theme (not sparkle ink) and avoid always-running animations.

## Design

- Design system & screen references live in `docs/design/` (`docs/design/vevahar_book_design_system.md`, per-screen references in `docs/design/<screen>/`, and `docs/design/Screenshot 2026-12-21 184258.pdf`). `AGENTS.md` wins on performance, accessibility, glass rules, touch targets (`>= 56 dp`), and Gujarati/Hindi font fallback.
- Tokens live in `mobile/lib/core/theme/app_tokens.dart` and `AppSemanticColors` (`app_theme.dart`): **Dark** is default (`#0E0E0E` canvas, `#161618` / `#1B1B1D` / `#232325` surfaces, `#323236` secondary container, `#2A2A2D` / `#38383C` borders, `#FFFFFF` primary text, `#9E9EA4` secondary text, `#4E7391` Slate-Blue primary / `#21303D` container / `#C8DFF2` text, `#7D98B0` secondary, semantic positive `#2E9E63` / `#163323` / `#7EE2A8`, warning `#E0961F` / `#36260E` / `#FFD082`, error `#F26B6B`), with a matching high-contrast **Light** theme and **Automatic** selectable in Settings (`>= 4.5:1` contrast); radii `8` / `12` / `16` (buttons/inputs) / `20` (cards) / `28` (bars) / `9999` (pills); spacing `4 / 8 / 12 / 16 / 24 / 32`.
- Shared UI widgets live in `mobile/lib/core/ui/`: `AppBackground`, `GlassSurface`, `GlassBottomActionBar`, `AppPageScaffold`, `AppCircleIconButton`, `GroupedInsetCard`, `SectionHeader`, `StatusPill`, `SegmentedTabBar`, `EmptyState`, `LanguageMenuButton`, `AppDropdownField`, and `showAppDatePicker`.
- Background uses static `AppBackground` (`RepaintBoundary` + soft corner radial gradient blobs `<= 25%` opacity, no images or animations).
- `GlassSurface` (`lib/core/ui/glass_surface.dart`) uses a fixed blur sigma (`18.0`), dark frosted `#1E1E20` (`~78–86%`) or light frosted white (`~62–78%`) tint, 1 px gradient border, and soft shadow—and falls back to a solid surface of identical size when disabled. Glass is allowed only on the floating bottom nav pill, the scrolled compact header, and a bottom primary action bar (max 2 per screen; never inside lists, cards, or inputs).
- All main/feature screens use `AppPageScaffold` (`CustomScrollView` slivers): scrolling 32 sp bold large title, compact glass header that fades in with `BackdropFilter` only after scrolling past `40 dp`, and bottom clearance so content never hides behind floating bars or FABs.
- Typography bundles `Figtree` (`400`, `600`, `700`) for English and tabular numbers with `fontFamilyFallback` `['NotoSans', 'NotoSansGujarati', 'NotoSansDevanagari']`, body text `>= 16 sp` (regular body `16`/`18 sp`; `14 sp w600` labels strictly for pills/overlines), and layouts tested at large system font sizes.

## Splash and motion

- Cold-start opening animation lives in `mobile/lib/features/splash/` (`SplashScreen`, `BookSplashPainter`, `SplashController`).
- Draw all splash layers in code (`CustomPainter` + perspective `Matrix4`, precomputed/cached `Path`s and `Paint`s, `RepaintBoundary`, `repaint` listenable). No video, Lottie, Rive, `BackdropFilter`, large-area `Opacity`, or `setState` per frame.
- Runs once on cold start only (never on background resume): ~1400 ms on the first 3 launches, ~700 ms from launch 4 onward (`shared_preferences` counter), `<= 300 ms` static fade when `MediaQuery.disableAnimations` is true or Settings `"Opening animation"` is off.
- Startup never waits for the animation: DB, preferences, and providers initialize in parallel; tap anywhere skips immediately; if init is slower, hold final frame without looping.
- Native splash (`flutter_native_splash`) matches frame 0 (`#172029` navy + Android 12 safe-zone centered book icon).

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
