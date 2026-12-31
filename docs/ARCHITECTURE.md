# Architecture — SpareTrack

## 1. Product context

SpareTrack is an Android-first Flutter application for one owner account per workshop in MVP. Supabase provides managed authentication, PostgreSQL database, and private object storage.

## 2. Confirmed technology

| Layer | Confirmed by product baseline / `docs/DECISIONS.md` |
|---|---|
| Client | Flutter / Dart |
| State management & DI | `flutter_riverpod` (D-009, no code-gen per D-016) |
| Routing | `go_router` (D-009) |
| Authentication | Supabase Auth via `supabase_flutter` (D-003, D-009) |
| Data | PostgreSQL on Supabase |
| Object storage | Supabase Storage |
| Authorization | PostgreSQL Row Level Security |
| Logging | Local debug logger only in MVP (D-017) |
| Configuration | `--dart-define-from-file` (D-013) |

## 3. Decisions not yet approved

The following must not be treated as selected until recorded in `DECISIONS.md`:
- CI/CD provider and required workflows (`OQ-06`).
- Minimum supported Android version (`OQ-05`).
- Integration test environment strategy (`OQ-09`).
- Release/distribution target (`OQ-10`) and custom SMTP provider (`OQ-11`).

## 4. Approved logical boundaries (D-011)

Feature-first layering (skipping `usecases` layer in MVP to avoid premature abstraction):

- **Presentation:** screens, widgets, form state, Riverpod providers/controllers, navigation.
- **Domain:** immutable entities and abstract repository contracts (for hand-written fakes in tests).
- **Data:** remote datasources (Supabase queries/RPCs/storage), models/DTOs, repository implementations.
- **Shared/Core:** configuration, theme, router, error mapping, formatters, validators, shared async widgets.

Feature areas follow the PRD:
- `auth` (includes workshop profile, `AUTH-6`)
- `categories`
- `transactions`
- `dashboard` (presentation layer reusing report & transaction repositories)
- `reports`

## 5. Data flow principles

1. UI collects and validates user input.
2. Application logic invokes a well-defined feature operation.
3. Data access is isolated from widget code.
4. Supabase enforces ownership through RLS; client-side filtering is not a security boundary.
5. Amounts are stored as integer Rupiah values, not floating-point currency.
6. Reports and dashboard use consistent date boundaries and soft-delete filtering.
7. Storage objects remain private and are accessed through short-lived signed URLs.

## 6. Architectural constraints

- Do not place Supabase service-role credentials in the mobile app.
- Do not trust client-supplied `workshop_id`.
- Do not bypass RLS for convenience.
- Do not introduce offline sync, employee roles, inventory, or multi-branch behavior into MVP.
- Keep business calculations testable without requiring a live Supabase connection where practical.

## 7. Current implementation status

The public repository inspection found a Flutter starter counter app in `lib/main.dart`, not the architecture described above. This document describes the target logical architecture; it is not proof of implementation.
