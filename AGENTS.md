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
