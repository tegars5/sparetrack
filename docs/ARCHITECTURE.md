# Architecture — SpareTrack

## 1. Product context

SpareTrack is an Android-first Flutter application for one owner account per workshop in MVP. Supabase provides managed authentication, PostgreSQL database, and private object storage.

## 2. Confirmed technology

| Layer | Confirmed by product baseline |
|---|---|
| Client | Flutter / Dart |
| Authentication | Supabase Auth |
| Data | PostgreSQL on Supabase |
| Object storage | Supabase Storage |
| Authorization | PostgreSQL Row Level Security |

## 3. Decisions not yet approved

The following must not be treated as selected until recorded in `DECISIONS.md`:
- State management package/pattern.
- Router package/pattern.
- Dependency injection approach.
- Repository/use-case layering depth.
- Logging and crash reporting provider.
- CI/CD provider and required workflows.
- Minimum supported Android version.

## 4. Proposed logical boundaries

These are conceptual boundaries, not a claim that folders/classes already exist:

- **Presentation:** screens, widgets, form state, navigation.
- **Application:** feature workflows and orchestration.
- **Domain:** business concepts and rules where useful.
- **Data:** repositories, Supabase queries, DTO/model mapping, file storage.
- **Shared/Core:** formatting, validation primitives, error mapping, configuration.

Feature areas follow the PRD:
- `auth`
- `profile`
- `categories`
- `transactions`
- `dashboard`
- `reports`

The exact directory structure must be agreed before a broad refactor.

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
