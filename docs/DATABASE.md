# Database Specification — SpareTrack

## Source of truth

The SQL schema embedded in `PRD.md` is the current product baseline and must be treated as authoritative until the owner approves a revision. This document summarizes its intent; it does not replace the SQL.

## Main entities

- `auth.users`: Supabase-managed identity.
- `public.workshops`: one workshop owned by one auth user.
- `public.categories`: income/expense categories belonging to a workshop.
- `public.transactions`: workshop transactions referencing a category of the same workshop and type.

## Important constraints in the PRD SQL

- `workshops.owner_id` is unique and references `auth.users`.
- Categories and transactions include `workshop_id`.
- Category name uniqueness is scoped by workshop, type, and normalized name.
- Transaction amount is a positive integer within the PRD's maximum.
- Composite foreign key ensures category, workshop, and transaction type agree.
- Transactions use `deleted_at` for soft deletion.
- `private.my_workshop_id()` derives the current user's workshop.
- RLS policies restrict access to the current user's workshop.
- Report functions are `SECURITY INVOKER`.
- Receipt storage bucket is private and object paths begin with the workshop ID.

## Migration rules

1. The first migration must be derived from the SQL in `PRD.md`, not reconstructed from memory.
2. Preserve SQL comments that explain security-sensitive design decisions.
3. Every subsequent schema change must be a new migration; do not rewrite an already-applied migration.
4. Update PRD and this document when an approved schema change affects product behavior or data shape.
5. Test migrations against a disposable development/test project before shared or production environments.
6. Never run destructive migrations against production without explicit owner approval and a verified backup/rollback plan.

## Applied migrations (dev: `sparetrack` / `zyfaedunwiwrlszwezdg`)

| Order | Local migration file | Supabase version | Supabase name | Applied status |
|---|---|---|---|---|
| 1 | `supabase/migrations/20270101013000_initial_schema.sql` | `20261231191635` | `initial_schema` | **Applied & catalog-verified** (`T-203`) |
| 2 | `supabase/migrations/20270101014000_defer_workshop_creation_until_email_verified.sql` | `20261231191804` | `defer_workshop_creation_until_email_verified` | **Applied & catalog-verified** (`T-203`, D-018) |

See `docs/T203_MIGRATION_EXECUTION_REPORT.md` for initial catalog verification evidence. Runtime RLS/security verification (`T-205`, `supabase/tests/rls_test.sql`, `TC-01`–`TC-14` Option B) passed on `zyfaedunwiwrlszwezdg` (PostgreSQL 17.12) in an atomic `BEGIN; ... ROLLBACK;` transaction with 0 residual synthetic rows, and final `T-206` Security and Performance Advisors returned `0` security lints and `0` performance lints. Auth Dashboard setup is tracked in `docs/SUPABASE_SETUP.md`; live Auth OTP HTTP tests and Storage HTTP API tests (including receipt `DELETE` and signed URL expiry) remain tracked in Phase 3 (`T-304`/`T-306`/`T-308`) and Phase 5 (`T-505`/`T-507`).

## Required database verification

- Unverified auth user (`email_confirmed_at IS NULL`) does NOT get a workshop or default categories (D-018 / AP-08).
- Email verification (`email_confirmed_at` set to non-null, or pre-confirmed insert) creates exactly one workshop and 9 default categories idempotently (re-updating `email_confirmed_at` creates no duplicates).
- A user cannot select, insert, or update another workshop's rows.
- A transaction cannot reference another workshop's category.
- A transaction cannot mismatch category type.
- Soft-deleted transactions are excluded from summary, category totals, monthly totals, and exports.
- Report functions respect RLS and date boundaries.
- Storage read/write/delete policies enforce workshop ownership.
- Client roles cannot perform unrestricted DELETE or set another workshop ID.

## Known design caveats to test

- Verify signup trigger behavior when email confirmation is enabled and when signup is retried.
- Verify transaction insert/update permissions and the intended soft-delete/undo flow.
- Verify category deactivation is enforced in application validation and assess whether database enforcement is also needed.
- Verify storage path policy and transaction ID/path association.
- Verify report date ranges, month boundaries, and empty months.
- Verify that signed URLs expire as required.

Do not silently change these rules; raise an Open Decision or request approval.
