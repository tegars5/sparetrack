# PRD Review Notes — SpareTrack

**Status:** Review findings; not approved product changes.
**Baseline:** Uploaded `PRD.md` version 1.0, preserved unchanged in this package.

This document identifies clarifications that may improve implementation precision. It does not override the PRD. The owner must approve any change before it is merged into `PRD.md`.

## What is already strong

- MVP scope and explicit exclusions are clear.
- Functional requirements have IDs and acceptance criteria.
- Transaction fields and Rupiah amount limits are specified.
- Dashboard/report calculation rule is explicit.
- PostgreSQL schema, constraints, RLS, grants, and Storage policies are included.
- Milestones and release checklist exist.

## Clarifications recommended before the related feature is implemented

| ID | Topic | Question / gap | Suggested handling |
|---|---|---|---|
| PRD-Q01 | OTP | What is the exact OTP length, expiry, resend cooldown, and maximum attempts? | Use Supabase-supported behavior only after checking current project configuration; document chosen values. |
| PRD-Q02 | Signup trigger | At what point should the workshop/default categories be created when email confirmation is enabled? | Test actual Supabase signup lifecycle and approve expected behavior. |
| PRD-Q03 | Transaction retry | PRD says check the list before retrying after uncertain network failure. Is a formal idempotency key required? | Decide after reviewing client/backend capabilities; do not promise exactly-once behavior without implementation evidence. |
| PRD-Q04 | Undo delete | How long does the Undo action remain available? Can the app restore after leaving the page or restarting? | Define the user-visible undo window and persistence behavior. |
| PRD-Q05 | Category deactivation | PRD states active-category validation is in the app, while database constraints do not enforce `is_active`. | Decide whether app-only enforcement is acceptable or database enforcement is required. |
| PRD-Q06 | Date/time | “Local device date” and reporting boundaries need explicit behavior when device timezone changes. | Define whether transaction date is a calendar date only and which timezone governs report periods. |
| PRD-Q07 | CSV | Define delimiter, UTF-8/BOM expectations, quoting/escaping, and negative number representation. | Add export examples and tests. |
| PRD-Q08 | PDF | Define page size, filename, locale/date format, long notes, and pagination behavior. | Approve a simple MVP template. |
| PRD-Q09 | Receipt lifecycle | Define behavior when replacing a receipt, deleting a transaction, undoing deletion, or deleting an account. | Verify object cleanup and orphan-file policy. |
| PRD-Q10 | Account deletion | PRD mentions Play Store account deletion in release checklist but does not define in-app deletion behavior or data retention. | Define deletion flow, confirmation, and effects on workshop/transactions/storage before release. |
| PRD-Q11 | Error behavior | Network timeout can leave save outcome uncertain. | Define exact copy and safe reconciliation behavior; never blindly retry an uncertain write. |
| PRD-Q12 | Report period | “This week” starts Monday, but locale and inclusive end-date behavior should be explicit. | Define start/end inclusivity and test week/year/month boundaries. |

## Security and database verification points

These are test requirements, not claims that the supplied SQL is incorrect:

1. Verify trigger behavior with Supabase email confirmation enabled.
2. Verify RLS for two users across all CRUD and RPC operations.
3. Verify whether the grants and policies support the exact client operations required.
4. Verify category active-state rules cannot be bypassed through direct API calls if they are security/business-critical.
5. Verify storage policies enforce the expected workshop/transaction/path relationship.
6. Verify signed URL lifetime is enforced by the application when generating URLs.
7. Verify account deletion and cascade behavior against storage objects, since database cascades do not automatically prove object cleanup.

## PRD change control

For each accepted clarification:
1. Record owner decision in `docs/DECISIONS.md`.
2. Update the relevant PRD section and version/date.
3. Update SQL only when the schema itself changes.
4. Add acceptance criteria and tests.
5. Keep the previous approved PRD in Git history.
