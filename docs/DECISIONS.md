# Architecture and Product Decision Log

This file separates approved decisions from proposals and unresolved questions. An AI agent must not promote a proposal to an approved decision without owner approval.

## Approved baseline

| ID | Decision | Basis | Approved date |
|---|---|---|---|
| D-001 | Android is the MVP platform | PRD | 2026-12-30 |
| D-002 | Flutter is the mobile framework | PRD and repository | 2026-12-30 |
| D-003 | Supabase Auth, PostgreSQL, and Supabase Storage are used | PRD | 2026-12-30 |
| D-004 | One owner account maps to one workshop in MVP | PRD | 2026-12-30 |
| D-005 | MVP requires an online connection | PRD | 2026-12-30 |
| D-006 | Currency is integer Rupiah with no decimal places | PRD | 2026-12-30 |
| D-007 | Database schema and RLS SQL in PRD are the baseline | PRD | 2026-12-30 |
| D-008 | Connect local workspace to `tegars5/sparetrack` on `main` (AP-01) | Owner approval | 2027-01-01 |
| D-009 | Approved dependency set in `pubspec.yaml`: `flutter_riverpod` (state management & DI, resolves OQ-01 & OQ-03), `go_router` (routing, resolves OQ-02), `supabase_flutter`, `fl_chart`, `intl`, `image_picker`, `csv`, `pdf`, `printing`, `file_picker` (AP-02) | Owner approval | 2027-01-01 |
| D-010 | Replace `Rules.md` reference in `PRD.md:6` with `CLAUDE.md` and `.claude/rules/` (AP-03) | Owner approval | 2027-01-01 |
| D-011 | Keep current feature-first folder structure; workshop profile lives in `features/auth`; skip `usecases` layer for MVP (AP-04, resolves OQ-04) | Owner approval | 2027-01-01 |
| D-012 | Supabase project `sparetrack` (`zyfaedunwiwrlszwezdg`, `ap-southeast-1`) is the `dev` environment only; production project will be created separately before release (AP-05) | Owner approval | 2027-01-01 |
| D-013 | Pass Supabase URL and publishable key via `--dart-define-from-file` with ignored local config files (AP-06) | Owner approval | 2027-01-01 |
| D-014 | Manage database migrations as SQL files under `supabase/migrations/` (AP-07) | Owner approval | 2027-01-01 |
| D-015 | Add Flutter SDK `flutter_localizations` for Indonesian Material widgets (AP-13) | Owner approval | 2027-01-01 |
| D-016 | No code generation (`build_runner`, `riverpod_generator`, `freezed`) in MVP (AP-19) | Owner approval | 2027-01-01 |
| D-017 | Local debug logger only in MVP; no third-party crash reporting provider yet (resolves OQ-07) | Owner approval | 2027-01-01 |
| D-018 | Defer workshop and 9 default categories creation until email is verified (`email_confirmed_at IS NOT NULL`) via idempotent `AFTER INSERT OR UPDATE OF email_confirmed_at` trigger on `auth.users` (AP-08 Option 2 / Pilihan A, resolves PRD-Q02) | Owner approval (`docs/AP08_SIGNUP_TRIGGER_REVIEW.md`) | 2027-01-01 |

## Open Decisions — owner approval required

| ID | Question | Why it matters | Status |
|---|---|---|---|
| OQ-05 | Minimum supported Android SDK/device baseline? (AP-25) | Compatibility and plugin selection | Open |
| OQ-06 | CI provider and required checks? (AP-18) | Automated quality gates | Open |
| OQ-08 | Production backup and recovery procedure? | Data resilience | Open |
| OQ-09 | Integration test environment strategy? (AP-17) | Safe repeatable backend tests | Open |
| OQ-10 | Release/distribution target (internal APK, Play testing, Play Store)? | Signing, privacy, release process | Open |
| OQ-11 | Custom SMTP provider for Supabase Auth (T-804; potentially paid)? | Reliable OTP email delivery in production | Open |

## Change process

For each proposed decision, provide:
1. Problem and context.
2. Options considered.
3. Recommendation and reasons.
4. Trade-offs and risks.
5. Impacted files/dependencies/data.
6. Migration/rollback approach.

Record owner approval, date, and decision outcome before implementation.
