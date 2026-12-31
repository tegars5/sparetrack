# Security Requirements — SpareTrack

## Security objectives

Protect workshop financial data, prevent cross-workshop access, protect receipt images, and prevent credentials from being exposed in the mobile application or Git history.

## Identity and sessions

- Use Supabase Auth as defined by the PRD.
- Require email verification before entering authenticated product areas.
- Keep error messages for failed login generic as specified by PRD.
- Clear user-specific in-memory state and cached data on logout.
- Do not log passwords, OTPs, access tokens, refresh tokens, or receipt contents.

## Authorization and database

- RLS must be enabled on all user-owned tables.
- Authorization must be enforced by the database, not only by Flutter UI checks.
- `workshop_id` ownership is derived from authenticated identity using the approved schema.
- Never trust a workshop ID supplied by the client.
- Test cross-tenant access with at least two independent users/workshops.
- Review every new table, view, RPC, trigger, and Storage policy for privilege and RLS implications.

## Secrets and configuration

- Never bundle Supabase service-role keys, database passwords, SMTP credentials, signing keys, or private API secrets in the mobile app.
- Only use the intended client-side publishable/anon key in the app, with RLS correctly configured.
- Keep local environment files out of Git.
- Rotate any credential accidentally committed or exposed; deleting the commit alone is insufficient.

## Receipt storage

- Bucket must remain private.
- Validate allowed MIME types and maximum file size.
- Use workshop-scoped object paths.
- Use short-lived signed URLs as required by PRD.
- Handle upload failure without losing the already-saved transaction.
- Avoid logging signed URLs or personal information.

## Input and output

- Validate transaction amount, date, category status/type, and note length.
- Sanitize CSV text values against formula injection.
- Render user-provided text as text, not executable markup.
- Do not expose database error details directly to end users.

## Security review gate

Before marking a feature complete, review:
- authentication state and route protection;
- RLS and ownership enforcement;
- input validation;
- secret handling;
- storage policy;
- error/log output;
- data deletion and recovery behavior.

A code review is not a substitute for actual RLS tests against a configured Supabase environment.
