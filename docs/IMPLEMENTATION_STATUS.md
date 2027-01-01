# Implementation Status

**Last reviewed:** 2027-01-02
**Source:** Local working tree audit (`docs/PROJECT_AUDIT_REPORT.md`), Git history (`main` tracking `origin/main` at `tegars5/sparetrack`), and read-only Supabase MCP inspection of dev project `sparetrack` (`zyfaedunwiwrlszwezdg`).

## Repository baseline

| Item | Observed status | Evidence |
|---|---|---|
| Git repository | Connected to `tegars5/sparetrack` (`main`) | Commits `769ce1b` (T-001), `995c3c4` (T-002), `ebfa75b` (T-003), `4308fca` (T-004), `2ad8e75` (GEMINI.md) |
| Flutter project skeleton | Present (Flutter 3.47.4 / Dart 3.13.3) | `flutter --version`, `.metadata` |
| `lib/main.dart` & `lib/app.dart` | SpareTrack bootstrap (`Supabase.initialize`, `ProviderScope`, `AppConfig`, locale `id_ID`, light theme) | `lib/main.dart`, `lib/app.dart` |
| Core foundation (`lib/core/`) | Config, theme, error mapper/logger, Rupiah/date/period formatters, shared async widgets, GoRouter + auth guard + 4-tab `MainShell` | `dart format` (exit 0), `flutter analyze --no-pub` (No issues found), `flutter test --no-pub` (+46 passed) |
| `pubspec.yaml` | Approved dependencies + `flutter_localizations` SDK, SpareTrack description | `pubspec.yaml`, `pubspec.lock`, `docs/DECISIONS.md` (D-009, D-015) |
| Android manifest (`main`) | `INTERNET` permission added | `android/app/src/main/AndroidManifest.xml` |
| Project README | Project-specific SpareTrack README with `--dart-define-from-file` instructions | `README.md`, `config/dev.example.json` |
| Supabase dev backend | Schema applied (`ACTIVE_HEALTHY`, 3 RLS tables, 6 functions, 4 triggers, private `receipts` bucket, 0 Security & 0 Performance Advisor lints) | `T-203` (`docs/T203_MIGRATION_EXECUTION_REPORT.md`), `T-206` (`get_advisors` security & performance = 0 lints) |
| Supabase Auth Dashboard (dev) | Owner-confirmed config (`Confirm email ON`, min password 8, `{{ .Token }}`, OTP 8 digit / 3600s, rate limits ON, non-MVP providers OFF); live OTP email test not yet run | `T-204` (`docs/SUPABASE_SETUP.md`) |
| Database migrations | 2 SQL migrations in `supabase/migrations/`, both applied to dev (`20261231191635`, `20261231191804`) | `list_migrations`, `docs/DATABASE.md` |
| RLS tests | **Verified (PG 17.12 runtime PASS, 14/14 TCs rolled back)**; Storage `DELETE` via HTTP API deferred to Phase 5 (Option B) | `T-205` (`supabase/tests/rls_test.sql`, `supabase/tests/README.md`, preflight/postflight = 0 synthetic rows) |
| Product MVP features | Placeholder screens registered on PRD §5 routes; feature logic not started | `lib/features/*/presentation/screens/*_placeholder_screen*.dart` |

## Product milestones

| Milestone | Status | Evidence required to mark complete |
|---|---|---|
| 0. Governance & project skeleton | **Verified** | Git active & pushed (`2ad8e75`), blocking decisions approved (`995c3c4`), `.gitignore` hardened (`ebfa75b`), status synced (`4308fca`) |
| 1. App foundation (`T-101`–`T-110`) | **Implemented (automated checks passed; manual emulator run not yet run)** | `dart format` exit 0, `flutter analyze` No issues found, `flutter test` +46/46 passed (`a4cbf9f`, pushed). Manual `flutter run` / `flutter build apk --release` not run in this environment |
| 2. Database and RLS | **Verified (`T-202`–`T-206` complete)** | Migrations applied & catalog-verified (`T-203`); Auth Dashboard config owner-confirmed (`T-204`); `rls_test.sql` (`TC-01`–`TC-14`, Option B) passed runtime on PG 17.12 with 0 leftover rows (`T-205`); final Security & Performance Advisors = 0 lints (`T-206`). Live Auth OTP HTTP tests and Storage HTTP API tests (`DELETE`, MIME, size, signed URL) are tracked in Phase 3 and Phase 5 |
| 3. Auth and workshop profile | Not started | Auth integration/acceptance tests |
| 4. Categories | Not started | CRUD/activation tests |
| 5. Transactions and receipts | Not started | Business, integration, upload/retry tests |
| 6. Reports and exports | Not started | Aggregate consistency and export content tests |
| 7. Dashboard | Not started | Period totals and empty-month tests |
| 8. Release preparation | Not started | Signing, privacy, backup, production config, NFR & device tests |

## Status vocabulary

- **Not started:** no implementation evidence.
- **In progress:** implementation exists but acceptance criteria are incomplete.
- **Blocked:** cannot proceed due to a documented dependency or decision.
- **Implemented, unverified:** code exists but required tests/evidence are missing.
- **Verified:** acceptance criteria and required checks have evidence.
- **Approved exception:** owner explicitly accepts a documented gap.

Never mark a milestone complete based only on generated code or a successful build.
